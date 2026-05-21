//
//  WindowController.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/7.
//

#import "MediaMainWindow.h"
#import <AppKit/AppKit.h>


@implementation MediaMainWindow

- (void)zoom:(id)sender {
	// 定义 2 列和 4 列对应的容器宽度（300*N + 间距补偿）
	const CGFloat kSmallWidth = 640.0;
	const CGFloat kLargeWidth = 1240.0;
	
	NSRect currentFrame = self.frame;
	NSRect newFrame = currentFrame;
	
	if (ABS(currentFrame.size.width - kSmallWidth) < ABS(currentFrame.size.width - kLargeWidth)) {
		newFrame.size.width = kLargeWidth;
	} else {
		newFrame.size.width = kSmallWidth;
	}
	
	// 保持左上角位置
	newFrame.origin.y = currentFrame.origin.y + (currentFrame.size.height - newFrame.size.height);
	
	[self setFrame:newFrame display:YES animate:YES];
}

@end
