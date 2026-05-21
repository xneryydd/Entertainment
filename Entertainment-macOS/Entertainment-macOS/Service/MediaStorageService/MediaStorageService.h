//
//  MediaStorageService.h
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/6.
//

#import <Foundation/Foundation.h>
#import "../../MediaDefines/MediaDefines.h"

NS_ASSUME_NONNULL_BEGIN

@interface MediaStorageService : NSObject

+ (instancetype)sharedService;

- (NSArray<MediaDefines *> *)fetchManagedMediaModels;

- (void)importFilesFromURLs:(NSArray<NSURL *> *)urls completion:(void(^)(void))completion;

@end

NS_ASSUME_NONNULL_END
