//
//  ImageCell.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/6.
//

#import "ImageCell.h"
#import <Masonry/Masonry.h>
#import "../../../Service/MediaAIService/MediaAIService.h"

@interface ImageCell ()
@property (nonatomic, strong) NSImageView *thumbnailView;
@end

@implementation ImageCell

+ (instancetype)initWithURL:(nonnull NSURL *)url {
	ImageCell *cell = [[self alloc] initWithFrame:NSMakeRect(0, 0, 300, 0)];
	
	cell.textField.stringValue = url.lastPathComponent ?: @"";
	
	[MediaAIService generateSmartThumbnailFromImage:url completion:^(NSImage * _Nullable image) {
		if (image) {
			dispatch_async(dispatch_get_main_queue(), ^{
				NSLog(@"heightOfImage = %f", image.size.height/image.size.width);
				cell.thumbnailView.image = image;
			});
		}
	}];
	
	return cell;
}

- (instancetype)initWithFrame:(NSRect)frameRect {
	self = [super initWithFrame:frameRect];
	if (self) {
		[self setupUI];
	}
	return self;
}

- (void)setupUI {
	self.thumbnailView = [[NSImageView alloc] init];
	self.thumbnailView.imageScaling = NSImageScaleProportionallyUpOrDown;
	[self addSubview:self.thumbnailView];
	
	if (!self.textField) {
		NSTextField *label = [NSTextField labelWithString:@""];
		label.alignment = NSTextAlignmentCenter;
		label.font = [NSFont systemFontOfSize:12];
		label.textColor = [NSColor secondaryLabelColor];
		[self addSubview:label];
		self.textField = label;
	}
	
	[self.thumbnailView mas_makeConstraints:^(MASConstraintMaker *make) {
		make.top.left.right.equalTo(self).inset(10);
		make.bottom.equalTo(self.textField.mas_top).offset(-5);
	}];
	
	[self.textField mas_makeConstraints:^(MASConstraintMaker *make) {
		make.left.right.equalTo(self).inset(10);
		make.bottom.equalTo(self).offset(-10);
		make.height.mas_equalTo(20);
	}];
}

- (void)drawRect:(NSRect)dirtyRect {
	[super drawRect:dirtyRect];
}

@end
