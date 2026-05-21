//
//  MediaCell.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/6.
//

#import "MediaCell.h"
#import "ImageCell/ImageCell.h"
#import "VideoCell/VideoCell.h"

@implementation MediaCell


+ (instancetype)initWithFileName:(NSString *)fileName type:(MediaType)type {
	NSString *subDir = (type == video) ? @"video" : @"image";
	
	NSString *fullPath = [[kBaseDirPath stringByAppendingPathComponent:subDir]
										stringByAppendingPathComponent:fileName];

	NSURL *url = [NSURL fileURLWithPath:fullPath];
	
	// 根据类型返回对应的实例
	if (type == video) {
		return (MediaCell *)[VideoCell initWithURL:url];
	} else {
		return (MediaCell *)[ImageCell initWithURL:url];
	}
}

- (void)drawRect:(NSRect)dirtyRect {
    [super drawRect:dirtyRect];
    
	
	
}

@end
