//
//  MediaSizeCalculator.h
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/7.
//

#import <Foundation/Foundation.h>
#import "../../MediaDefines/MediaDefines.h"

NS_ASSUME_NONNULL_BEGIN

@interface MediaSizeCalculator: NSObject

- (NSArray<NSNumber *> *)calculateHeightsForModels:(NSArray<MediaDefines *> *)models
										 withWidth:(CGFloat)targetWidth;

@end

NS_ASSUME_NONNULL_END
