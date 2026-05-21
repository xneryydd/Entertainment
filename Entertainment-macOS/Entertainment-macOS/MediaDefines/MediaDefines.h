//
//  MediaType.h
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/7.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

static NSString *const kBaseDirPath = @"/Users/Shared/MyMediaHub";

typedef NS_ENUM(NSInteger, MediaType) {
	video,
	image
};

@interface MediaDefines : NSObject

@property (nonatomic, copy) NSString *fileName;
@property (nonatomic, assign) MediaType type;

+ (instancetype)modelWithFileName:(NSString *)name type:(MediaType)type;

@end


NS_ASSUME_NONNULL_END
