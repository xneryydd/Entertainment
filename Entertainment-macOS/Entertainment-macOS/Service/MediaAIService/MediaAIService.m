//
//  MediaAIManager.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/6.
//

#import "MediaAIService.h"

@implementation MediaAIService

#pragma mark - Video Processing

/// 从视频指定时间点提取多帧图像，并通过 Vision 显著性分析选择质量最优的帧作为智能封面
+ (void)generateSmartThumbnailFromVideo:(NSURL *)videoURL
							 completion:(void(^)(NSImage * _Nullable))completion {
	
	AVAsset *asset = [AVAsset assetWithURL:videoURL];
	AVAssetImageGenerator *generator = [[AVAssetImageGenerator alloc] initWithAsset:asset];
	generator.appliesPreferredTrackTransform = YES;
	generator.requestedTimeToleranceBefore = kCMTimeZero;
	generator.requestedTimeToleranceAfter = kCMTimeZero;
	
	NSArray *sampleTimes = @[@1.0, @5.0, @10.0];
	NSMutableArray *times = [NSMutableArray array];
	for (NSNumber *num in sampleTimes) {
		[times addObject:[NSValue valueWithCMTime:CMTimeMakeWithSeconds(num.doubleValue, 600)]];
	}
	
	__block NSImage *bestImage = nil;
	__block CGFloat maxScore = -1.0;
	__block NSInteger processedCount = 0;
	
	[generator generateCGImagesAsynchronouslyForTimes:times
		completionHandler:^(CMTime requestedTime, CGImageRef _Nullable image, CMTime actualTime, AVAssetImageGeneratorResult result, NSError * _Nullable error) {
		
		if (result == AVAssetImageGeneratorSucceeded && image) {
			CGFloat currentScore = [self evaluateImageQuality:image];
			@synchronized (self) {
				if (currentScore > maxScore) {
					maxScore = currentScore;
					bestImage = [[NSImage alloc] initWithCGImage:image size:NSZeroSize];
				}
			}
		}
		
		processedCount++;
		if (processedCount == times.count) {
			dispatch_async(dispatch_get_main_queue(), ^{
				completion(bestImage);
			});
		}
	}];
}

#pragma mark - Image Processing

/// 利用 Vision 框架识别图像中的注意力重点（Saliency），并据此裁剪出以重心为中心的缩略图
+ (void)generateSmartThumbnailFromImage:(NSURL *)imageURL
							 completion:(void(^)(NSImage * _Nullable))completion {
	
	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
		NSImage *sourceImage = [[NSImage alloc] initWithContentsOfURL:imageURL];
		CGImageRef cgImage = [sourceImage CGImageForProposedRect:NULL context:NULL hints:NULL];
		
		if (!cgImage) {
			dispatch_async(dispatch_get_main_queue(), ^{ completion(nil); });
			return;
		}

		VNGenerateAttentionBasedSaliencyImageRequest *request = [[VNGenerateAttentionBasedSaliencyImageRequest alloc] init];
		VNImageRequestHandler *handler = [[VNImageRequestHandler alloc] initWithCGImage:cgImage options:@{}];
		
		[handler performRequests:@[request] error:nil];
		
		VNSaliencyImageObservation *observation = request.results.firstObject;
		NSImage *resultImage = sourceImage;

		if (observation && observation.salientObjects.count > 0) {
			CGRect box = observation.salientObjects.firstObject.boundingBox;
			resultImage = [self cropImage:sourceImage toNormalizedRect:box];
		}

		dispatch_async(dispatch_get_main_queue(), ^{
			completion(resultImage);
		});
	});
}

#pragma mark - Internal Utilities

/// 使用视觉注意力模型评估图像质量得分（置信度）
+ (CGFloat)evaluateImageQuality:(CGImageRef)image {
	VNGenerateAttentionBasedSaliencyImageRequest *request = [[VNGenerateAttentionBasedSaliencyImageRequest alloc] init];
	VNImageRequestHandler *handler = [[VNImageRequestHandler alloc] initWithCGImage:image options:@{}];
	[handler performRequests:@[request] error:nil];
	VNSaliencyImageObservation *observation = request.results.firstObject;
	return observation.salientObjects.firstObject.confidence ?: 0.0;
}

/// 执行物理裁剪操作，将归一化坐标系下的矩形区域转换为像素坐标并生成新图像
+ (NSImage *)cropImage:(NSImage *)image toNormalizedRect:(CGRect)normalizedRect {
	NSSize size = image.size;
	NSRect targetRect = NSMakeRect(normalizedRect.origin.x * size.width,
								   normalizedRect.origin.y * size.height,
								   normalizedRect.size.width * size.width,
								   normalizedRect.size.height * size.height);
	
	NSImage *result = [[NSImage alloc] initWithSize:targetRect.size];
	[result lockFocus];
	[image drawInRect:NSMakeRect(0, 0, targetRect.size.width, targetRect.size.height)
			 fromRect:targetRect
			operation:NSCompositingOperationCopy
			 fraction:1.0];
	[result unlockFocus];
	return result;
}

@end
