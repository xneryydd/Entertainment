//
//  MediaCell.h
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/6.
//

#import <Cocoa/Cocoa.h>
#import "../../MediaDefines/MediaDefines.h"

NS_ASSUME_NONNULL_BEGIN



@interface MediaCell : NSTableCellView

+ (instancetype)initWithFileName:(NSString *)fileName type:(MediaType)type;

@end



NS_ASSUME_NONNULL_END
