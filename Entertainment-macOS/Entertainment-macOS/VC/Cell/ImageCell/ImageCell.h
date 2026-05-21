//
//  ImageCell.h
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/6.
//

#import <Cocoa/Cocoa.h>
#import "../MediaCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface ImageCell: MediaCell

+ (instancetype)initWithURL:(NSURL *)url;

@end

NS_ASSUME_NONNULL_END
