//
//  MediaServerManager.h
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/2.
//

#import <Foundation/Foundation.h>

extern NSString * const kMediaServerDidReceiveNewFileNotification;

@interface MediaServerManager : NSObject



+ (instancetype)sharedManager;
- (void)startServer;
- (void)stopServer;
@end
