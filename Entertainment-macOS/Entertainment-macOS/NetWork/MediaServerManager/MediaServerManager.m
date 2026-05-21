//
//  MediaServerManager.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/2.
//
#import "MediaServerManager.h"
#import "MacMediaServer.h"
@import GCDWebServer;
#import <ifaddrs.h>
#import <arpa/inet.h>
#import <CommonCrypto/CommonDigest.h>

NSString * const kMediaServerDidReceiveNewFileNotification = @"kMediaServerDidReceiveNewFileNotification";

@interface MediaServerManager ()
@property (nonatomic, strong) GCDWebServer *webServer;
@property (nonatomic, copy) NSString *basePath;
@end

@implementation MediaServerManager

/// 获取服务器管理器的单例实例
+ (instancetype)sharedManager {
	static MediaServerManager *shared = nil;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{ shared = [[self alloc] init]; });
	return shared;
}

- (instancetype)init {
	self = [super init];
	if (self) {
		_basePath = @"/Users/Shared/MyMediaHub";
	}
	return self;
}

#pragma mark - Server Control

/// 初始化并配置 HTTP 服务器，注册各功能路由并启动 Bonjour 服务
- (void)startServer {
	self.webServer = [[GCDWebServer alloc] init];
	
	[self prepareDirectories];
	[self setupStaticRoutes];
	[self setupListApi];
	[self setupUploadApi];
	[self setupSyncApi];

	[self.webServer startWithPort:8080 bonjourName:nil];
	[[MacMediaServer sharedServer] start];
	NSLog(@"[Server] 启动成功: %@", self.webServer.serverURL);
}

/// 停止 HTTP 服务器及对应的 Bonjour 广播
- (void)stopServer {
	[self.webServer stop];
	[[MacMediaServer sharedServer] stop];
}

#pragma mark - Route Modules

/// 确保媒体存放所需的物理目录结构已创建
- (void)prepareDirectories {
	NSFileManager *fm = [NSFileManager defaultManager];
	[fm createDirectoryAtPath:[self.basePath stringByAppendingPathComponent:@"video"] withIntermediateDirectories:YES attributes:nil error:nil];
	[fm createDirectoryAtPath:[self.basePath stringByAppendingPathComponent:@"image"] withIntermediateDirectories:YES attributes:nil error:nil];
}

/// 配置视频和图片的静态资源访问路径，支持 Range Requests 以优化流媒体播放
- (void)setupStaticRoutes {
	NSString *videoDir = [self.basePath stringByAppendingPathComponent:@"video"];
	NSString *imageDir = [self.basePath stringByAppendingPathComponent:@"image"];
	
	[self.webServer addGETHandlerForBasePath:@"/video/" directoryPath:videoDir indexFilename:nil cacheAge:3600 allowRangeRequests:YES];
	[self.webServer addGETHandlerForBasePath:@"/image/" directoryPath:imageDir indexFilename:nil cacheAge:3600 allowRangeRequests:YES];
}

/// 遍历物理目录并生成包含媒体元数据的 JSON 列表接口
- (void)setupListApi {
	__weak typeof(self) weakSelf = self;
	[self.webServer addHandlerForMethod:@"GET" path:@"/v1/media/list" requestClass:[GCDWebServerRequest class] processBlock:^GCDWebServerResponse *(GCDWebServerRequest* request) {
		
		NSMutableArray *jsonArray = [NSMutableArray array];
		NSFileManager *fm = [NSFileManager defaultManager];
		NSArray *types = @[@"video", @"image"];
		
		for (NSString *type in types) {
			NSString *dirPath = [weakSelf.basePath stringByAppendingPathComponent:type];
			for (NSString *name in [fm contentsOfDirectoryAtPath:dirPath error:nil]) {
				if ([name hasPrefix:@"."]) continue;
				[jsonArray addObject:[weakSelf mapFileToDTO:name path:dirPath type:type]];
			}
		}
		
		return [GCDWebServerDataResponse responseWithData:[NSJSONSerialization dataWithJSONObject:jsonArray options:NSJSONWritingPrettyPrinted error:nil] contentType:@"application/json"];
	}];
}

/// 处理来自 iOS 客户端的文件上传请求，支持从 Header 提取元数据并将数据流写入指定目录
- (void)setupUploadApi {
	__weak typeof(self) weakSelf = self;
	[self.webServer addHandlerForMethod:@"POST" path:@"/v1/media/upload" requestClass:[GCDWebServerDataRequest class] processBlock:^GCDWebServerResponse *(GCDWebServerRequest* request) {
		
		GCDWebServerDataRequest *dataRequest = (GCDWebServerDataRequest *)request;
		NSString *fileName = [request.headers[@"X-File-Name"] stringByRemovingPercentEncoding];
		NSString *fileType = request.headers[@"X-File-Type"];
		
		if (!fileName || !dataRequest.data || dataRequest.data.length == 0) {
			return [GCDWebServerDataResponse responseWithJSONObject:@{@"status": @"Empty Data"}];
		}

		NSString *targetDir = [weakSelf.basePath stringByAppendingPathComponent:fileType ?: @"video"];
		[[NSFileManager defaultManager] createDirectoryAtPath:targetDir withIntermediateDirectories:YES attributes:nil error:nil];
		
		NSString *savePath = [targetDir stringByAppendingPathComponent:fileName];
		NSError *error = nil;
		
		if ([dataRequest.data writeToFile:savePath options:NSDataWritingAtomic error:&error]) {
			dispatch_async(dispatch_get_main_queue(), ^{
				[[NSNotificationCenter defaultCenter] postNotificationName:kMediaServerDidReceiveNewFileNotification object:nil];
			});
			return [GCDWebServerDataResponse responseWithJSONObject:@{@"status": @"success"}];
		} else {
			return [GCDWebServerDataResponse responseWithJSONObject:@{@"error": error.localizedDescription}];
		}
	}];
}

/// 接收客户端的同步状态更新通知
- (void)setupSyncApi {
	[self.webServer addHandlerForMethod:@"POST" path:@"/v1/media/sync" requestClass:[GCDWebServerDataRequest class] processBlock:^GCDWebServerResponse *(GCDWebServerRequest* request) {
		GCDWebServerDataResponse *response = [GCDWebServerDataResponse responseWithJSONObject:@{@"error": @"Save YES"}];
		response.statusCode = 200;
		return response;
	}];
}

#pragma mark - Helper Methods

/// 将物理文件映射为传输模型 DTO，使用 SHA256 算法将文件名转换为与 iOS 端一致的 UUID
- (NSDictionary *)mapFileToDTO:(NSString *)fileName path:(NSString *)path type:(NSString *)type {
	const char *cStr = [fileName UTF8String];
	unsigned char digest[CC_SHA256_DIGEST_LENGTH];
	CC_SHA256(cStr, (CC_LONG)strlen(cStr), digest);

	NSString *fileId = [NSString stringWithFormat:@"%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x",
						digest[0], digest[1], digest[2], digest[3], digest[4], digest[5], digest[6], digest[7],
						digest[8], digest[9], digest[10], digest[11], digest[12], digest[13], digest[14], digest[15]];

	NSDictionary *attrs = [[NSFileManager defaultManager] attributesOfItemAtPath:[path stringByAppendingPathComponent:fileName] error:nil];
	
	return @{
		@"id": fileId,
		@"title": fileName,
		@"url": [NSString stringWithFormat:@"http://%@:8080/%@/%@", [self getLocalIP], type, [fileName stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]]],
		@"type": type,
		@"size": @([attrs fileSize]),
		@"createdAt": @([[attrs fileCreationDate] timeIntervalSince1970]),
		@"extension": [fileName pathExtension]
	};
}

/// 获取当前 Mac 在局域网中的 IPv4 地址
- (NSString *)getLocalIP {
	NSString *address = @"localhost";
	struct ifaddrs *interfaces = NULL;
	if (getifaddrs(&interfaces) == 0) {
		struct ifaddrs *temp_addr = interfaces;
		while (temp_addr != NULL) {
			if (temp_addr->ifa_addr->sa_family == AF_INET) {
				NSString *name = [NSString stringWithUTF8String:temp_addr->ifa_name];
				if ([name isEqualToString:@"en0"] || [name isEqualToString:@"en1"]) {
					address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)temp_addr->ifa_addr)->sin_addr)];
					if (![address isEqualToString:@"127.0.0.1"]) break;
				}
			}
			temp_addr = temp_addr->ifa_next;
		}
	}
	freeifaddrs(interfaces);
	return address;
}

@end
