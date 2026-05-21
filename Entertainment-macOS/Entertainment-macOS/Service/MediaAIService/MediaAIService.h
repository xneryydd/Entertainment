//
//  MediaAIManager.h
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/6.
//

#import <Foundation/Foundation.h>
#import <Vision/Vision.h>
#import <AppKit/AppKit.h>
#import "AVFoundation/AVFoundation.h"

NS_ASSUME_NONNULL_BEGIN

@interface MediaAIService : NSObject

+ (void)generateSmartThumbnailFromImage:(NSURL *)imageURL
							 completion:(void(^)(NSImage * _Nullable))completion;

+ (void)generateSmartThumbnailFromVideo:(NSURL *)videoURL
							 completion:(void(^)(NSImage * _Nullable bestImage))completion;

@end

NS_ASSUME_NONNULL_END
