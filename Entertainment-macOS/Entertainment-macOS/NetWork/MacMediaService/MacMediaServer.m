//
//  MacMediaServer.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/1.
//

#import "MacMediaServer.h"

@interface MacMediaServer () <NSNetServiceDelegate>
@property (nonatomic, strong) NSNetService *netService;
@end

@implementation MacMediaServer

/// 获取 MacMediaServer 的单例实例
+ (instancetype)sharedServer {
	static MacMediaServer *instance = nil;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		instance = [[MacMediaServer alloc] init];
	});
	return instance;
}

/// 配置并发布 Bonjour 服务，使 Mac 端的 HTTP 服务在局域网内可被 iOS 端发现
- (void)start {
	self.netService = [[NSNetService alloc] initWithDomain:@"local."
													  type:@"_my-media-hub._tcp."
													  name:@""
													  port:8080];
	
	self.netService.delegate = self;
	[self.netService publish];
	
	NSLog(@"[Server] 开始在局域网发布 Bonjour 服务...");
}

/// 停止并销毁当前运行的 Bonjour 服务
- (void)stop {
	[self.netService stop];
	NSLog(@"[Server] 服务已停止");
}

#pragma mark - NSNetServiceDelegate

/// 当 Bonjour 服务成功广播到网络时触发的回调
- (void)netServiceDidPublish:(NSNetService *)sender {
	NSLog(@"[Server] Bonjour 发布成功: %@.%@:%ld", sender.name, sender.type, (long)sender.port);
}

/// 当 Bonjour 服务发布失败时的回调，记录错误字典以供排查
- (void)netService:(NSNetService *)sender didNotPublish:(NSDictionary<NSString *,NSNumber *> *)errorDict {
	NSLog(@"[Server] Bonjour 发布失败: %@", errorDict);
}

@end
