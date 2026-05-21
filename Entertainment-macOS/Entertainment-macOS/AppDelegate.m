//
//  AppDelegate.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/1.
//

#import "AppDelegate.h"
#import "ViewController.h"
#import "MediaServerManager.h"

@interface AppDelegate ()
@property (strong) NSWindow *window;
@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
	// 1. 创建 600x450 的纯代码窗口
	NSRect frame = NSMakeRect(0, 0, 600, 450);
	NSUInteger style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
					   NSWindowStyleMaskResizable | NSWindowStyleMaskMiniaturizable;
	
	self.window = [[NSWindow alloc] initWithContentRect:frame
											  styleMask:style
												backing:NSBackingStoreBuffered
												  defer:NO];
	
	[self.window setBackgroundColor:[NSColor windowBackgroundColor]];
	self.window.title = @"Mac Media Hub (Server Running)";
	
	// 2. 关联 ViewController
	ViewController *vc = [[ViewController alloc] init];
	self.window.contentViewController = vc;
	
	[self.window center];
	[self.window makeKeyAndOrderFront:nil];
	[NSApp activateIgnoringOtherApps:YES];
	
	// 3. 核心：启动 GCDWebServer 和 Bonjour 广播
	// 此时局域网内的 iOS 端通过 BonjourScanner 就能发现这台 Mac
	[[MediaServerManager sharedManager] startServer];
	
	NSLog(@"[DEBUG] Server & Bonjour have been initialized.");
}

- (void)applicationWillTerminate:(NSNotification *)aNotification {
	// 优雅退出：停止服务器并注销 Bonjour 节点
	[[MediaServerManager sharedManager] stopServer];
}

// 点击 Dock 图标重新打开界面
- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)flag {
	if (!flag) {
		[self.window makeKeyAndOrderFront:nil];
	}
	return YES;
}

@end
