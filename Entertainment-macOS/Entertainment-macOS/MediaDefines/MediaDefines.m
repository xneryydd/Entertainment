//
//  MediaModel.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/7.
//

#import "MediaDefines.h"

@implementation MediaDefines

+ (instancetype)modelWithFileName:(NSString *)name type:(MediaType)type {
	MediaDefines *model = [[MediaDefines alloc] init];
	model.fileName = name;
	model.type = type;
	return model;
}

@end
