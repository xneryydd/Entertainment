//
//  MediaStorageService.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/6.
//

#import "MediaStorageService.h"

@implementation MediaStorageService

/// 获取媒体存储服务的单例实例
+ (instancetype)sharedService {
	static MediaStorageService *instance = nil;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		instance = [[MediaStorageService alloc] init];
	});
	return instance;
}

/// 扫描预设的视频和图片目录，并将物理文件映射为业务模型数组。会自动过滤隐藏文件。
- (NSArray<MediaDefines *> *)fetchManagedMediaModels {
	NSString *videoPath = [kBaseDirPath stringByAppendingPathComponent:@"video"];
	NSString *imagePath = [kBaseDirPath stringByAppendingPathComponent:@"image"];
	NSFileManager *fm = [NSFileManager defaultManager];
	
	NSMutableArray<MediaDefines *> *modelList = [NSMutableArray array];
	
	void (^scanDirectory)(NSString *, MediaType) = ^(NSString *path, MediaType type) {
		NSArray *files = [fm contentsOfDirectoryAtPath:path error:nil];
		for (NSString *fileName in files) {
			if ([fileName hasPrefix:@"."]) continue;
			
			MediaDefines *model = [[MediaDefines alloc] init];
			model.fileName = fileName;
			model.type = type;
			
			[modelList addObject:model];
		}
	};

	scanDirectory(videoPath, video);
	scanDirectory(imagePath, image);

	return [modelList copy];
}

/// 异步执行文件导入操作。根据文件后缀名自动分类存储至相应的物理文件夹，并在完成后回调通知。
- (void)importFilesFromURLs:(NSArray<NSURL *> *)urls completion:(void(^)(void))completion {
	NSFileManager *fm = [NSFileManager defaultManager];
	
	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
		for (NSURL *url in urls) {
			NSString *ext = url.pathExtension.lowercaseString;
			BOOL isVideo = [@[@"mp4", @"mkv", @"mov"] containsObject:ext];
			NSString *folder = isVideo ? @"video" : @"image";
			NSString *destPath = [NSString stringWithFormat:@"%@/%@/%@", kBaseDirPath, folder, url.lastPathComponent];
			
			if (![fm fileExistsAtPath:destPath]) {
				[fm copyItemAtPath:url.path toPath:destPath error:nil];
			}
		}
		
		dispatch_async(dispatch_get_main_queue(), ^{
			if (completion) completion();
		});
	});
}

@end
