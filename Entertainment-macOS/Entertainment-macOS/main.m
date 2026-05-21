//
//  main.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/1.
//

#import <Cocoa/Cocoa.h>
#import "AppDelegate.h"

int main(int argc, const char * argv[]) {
	@autoreleasepool {
		NSApplication *app = [NSApplication sharedApplication];
		AppDelegate *delegate = [[AppDelegate alloc] init];
		[app setDelegate:delegate];
		// 不要用 NSApplicationMain，改用 run
		[app run];
	}
	return 0;
}
