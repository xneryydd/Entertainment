//
//  MediaSizeCalculator.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/7.
//

#import "MediaSizeCalculator.h"
#import <ImageIO/ImageIO.h>
#import <AVFoundation/AVFoundation.h>

@implementation MediaSizeCalculator

/// 根据传入的媒体模型数组和目标宽度，动态计算每个单元格（Cell）的总高度。
/// 包含图片按比例缩放后的高度以及固定的文本和间距开销。
- (NSArray<NSNumber *> *)calculateHeightsForModels:(NSArray<MediaDefines *> *)models
										 withWidth:(CGFloat)targetWidth {
	NSMutableArray<NSNumber *> *heights = [NSMutableArray arrayWithCapacity:models.count];
	
	CGFloat verticalFixedPadding = 10 + 5 + 20 + 10;
	CGFloat effectiveImageWidth = targetWidth - 20;

	for (MediaDefines *model in models) {
		NSString *subDir = (model.type == video) ? @"video" : @"image";
		NSString *path = [[kBaseDirPath stringByAppendingPathComponent:subDir]
									 stringByAppendingPathComponent:model.fileName];
		
		CGFloat physicsRatio = [self getAspectRatioFromFilePath:path type:model.type];
		
		CGFloat imageRenderHeight = (physicsRatio > 0) ? (effectiveImageWidth / physicsRatio) : effectiveImageWidth;
		CGFloat totalCellHeight = imageRenderHeight + verticalFixedPadding;
		
		[heights addObject:@(totalCellHeight)];
	}
	
	return [heights copy];
}

#pragma mark - 宽高比计算

/// 解析物理文件的元数据以获取原始宽高比。
/// 支持视频（考虑 Transform 变换后的实际尺寸）和图片（通过 ImageIO 解析）。
- (CGFloat)getAspectRatioFromFilePath:(NSString *)filePath type:(MediaType)type {
	if (!filePath || ![[NSFileManager defaultManager] fileExistsAtPath:filePath]) {
		return 1.0;
	}
	
	NSURL *fileURL = [NSURL fileURLWithPath:filePath];
	CGFloat ratio = 1.0;
	
	if (type == video) {
		AVURLAsset *asset = [AVURLAsset assetWithURL:fileURL];
		AVAssetTrack *videoTrack = [[asset tracksWithMediaType:AVMediaTypeVideo] firstObject];
		
		if (videoTrack) {
			CGSize naturalSize = videoTrack.naturalSize;
			CGAffineTransform transform = videoTrack.preferredTransform;
			CGSize realSize = CGSizeApplyAffineTransform(naturalSize, transform);
			
			CGFloat width = fabs(realSize.width);
			CGFloat height = fabs(realSize.height);
			
			if (height > 0) {
				ratio = width / height;
			}
		}
	} else {
		CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)fileURL, NULL);
		if (source) {
			NSDictionary *options = @{(id)kCGImageSourceShouldCache: @NO};
			CFDictionaryRef properties = CGImageSourceCopyPropertiesAtIndex(source, 0, (__bridge CFDictionaryRef)options);
			
			if (properties) {
				NSNumber *width = CFDictionaryGetValue(properties, kCGImagePropertyPixelWidth);
				NSNumber *height = CFDictionaryGetValue(properties, kCGImagePropertyPixelHeight);
				
				if (height.doubleValue > 0) {
					ratio = width.doubleValue / height.doubleValue;
				}
				CFRelease(properties);
			}
			CFRelease(source);
		}
	}
	
	return ratio;
}

@end
