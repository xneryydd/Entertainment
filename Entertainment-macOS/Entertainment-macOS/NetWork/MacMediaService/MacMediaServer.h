//
//  MacMediaServer.h
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/1.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN


@interface MacMediaServer : NSObject <NSNetServiceDelegate>

// 单例，方便调用
+ (instancetype)sharedServer;

- (void)start;
- (void)stop;

@end

NS_ASSUME_NONNULL_END
