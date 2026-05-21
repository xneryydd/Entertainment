//
//  ViewController.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/1.
//

#import "ViewController.h"
#import "Layout/MediaWaterfallLayout.h"
#import "Views/FlippedCollectionView.h"
#import "../Service/MediaStorageService/MediaStorageService.h"
#import "../Service/MediaSizeCalculator/MediaSizeCalculator.h"
#import "Cell/MediaCell.h"
#import <Masonry/Masonry.h>
#import <QuartzCore/QuartzCore.h>

static NSString *const kMediaServerRefreshNotification = @"kMediaServerDidReceiveNewFileNotification";
static const CGFloat kFixedWindowHeight = 450.0;
static NSString *const kItemIdentifier = @"MediaItemIdentifier";

@interface ViewController () <NSCollectionViewDataSource, MediaWaterfallLayoutDelegate>
@property (nonatomic, strong) NSScrollView *scrollView;
@property (nonatomic, strong) NSCollectionView *collectionView;
@property (nonatomic, strong) NSButton *addButton;
@property (nonatomic, strong) NSArray *fileList;
@property (nonatomic, assign) BOOL isLargeMode;
@end

@implementation ViewController

#pragma mark - Window Size Calculation

- (CGFloat)getBaseItemWidth {
	CGFloat screenWidth = [[NSScreen mainScreen] visibleFrame].size.width;
	return (screenWidth - 60) / 3.0;
}

- (CGFloat)getTargetWindowWidth {
	CGFloat base = [self getBaseItemWidth];
	return self.isLargeMode ? (base * 3 + 60) : (base + 40);
}

#pragma mark - Life Cycle

- (void)loadView {
	self.isLargeMode = NO;
	NSRect frame = NSMakeRect(0, 0, [self getTargetWindowWidth], kFixedWindowHeight);
	self.view = [[NSView alloc] initWithFrame:frame];
}

- (void)viewDidLoad {
	[super viewDidLoad];
	[self setupUI];
	[self setupGestures];
	[self refreshUI];
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshUI) name:kMediaServerRefreshNotification object:nil];
}

- (void)viewDidAppear {
	[super viewDidAppear];
	[[NSNotificationCenter defaultCenter] removeObserver:self name:NSWindowDidResizeNotification object:nil];
	if (self.view.window) {
		[[NSNotificationCenter defaultCenter] addObserver:self
												 selector:@selector(handleViewDoubleClick:)
													 name:NSWindowDidResizeNotification
												   object:self.view.window];
	}
}

#pragma mark - UI Setup

- (void)setupUI {
	self.addButton = [NSButton buttonWithTitle:@"＋ 添加媒体文件到服务器" target:self action:@selector(selectFilesAction:)];
	self.addButton.bezelStyle = NSBezelStyleRounded;
	[self.view addSubview:self.addButton];
	
	MediaWaterfallLayout *layout = [[MediaWaterfallLayout alloc] init];
	layout.columnCount = self.isLargeMode ? 3 : 1;
	layout.itemSpacing = 10;
	layout.sectionInset = NSEdgeInsetsMake(10, 20, 20, 20);
	
	self.collectionView = [[FlippedCollectionView alloc] init];
	self.collectionView.collectionViewLayout = layout;
	self.collectionView.dataSource = self;
	self.collectionView.delegate = self;
	self.collectionView.backgroundColors = @[[NSColor clearColor]];
	[self.collectionView registerClass:[NSCollectionViewItem class] forItemWithIdentifier:kItemIdentifier];
	
	self.scrollView = [[NSScrollView alloc] init];
	self.scrollView.hasVerticalScroller = YES;
	self.scrollView.drawsBackground = NO;
	self.scrollView.documentView = self.collectionView;
	[self.view addSubview:self.scrollView];
	
	[self.addButton mas_makeConstraints:^(MASConstraintMaker *make) {
		make.top.left.equalTo(self.view).offset(20);
		make.width.mas_equalTo(200);
		make.height.mas_equalTo(32);
	}];
	
	[self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
		make.top.equalTo(self.addButton.mas_bottom).offset(15);
		make.left.right.bottom.equalTo(self.view);
	}];
}

- (void)setupGestures {
	NSClickGestureRecognizer *doubleClick = [[NSClickGestureRecognizer alloc] initWithTarget:self action:@selector(handleViewDoubleClick:)];
	doubleClick.numberOfClicksRequired = 2;
	[self.view addGestureRecognizer:doubleClick];
}

#pragma mark - Window Control Logic

- (void)handleViewDoubleClick:(id)sender {
	NSWindow *window = self.view.window;
	if (!window) return;

	if ([sender isKindOfClass:[NSClickGestureRecognizer class]]) {
		self.isLargeMode = !self.isLargeMode;
	} else if ([sender isKindOfClass:[NSNotification class]]) {
		CGFloat threshold = [self getBaseItemWidth] * 1.5;
		self.isLargeMode = (window.frame.size.width > threshold);
	}

	MediaWaterfallLayout *layout = (MediaWaterfallLayout *)self.collectionView.collectionViewLayout;
	NSInteger targetColumns = self.isLargeMode ? 3 : 1;
	
	if (layout.columnCount == targetColumns && [sender isKindOfClass:[NSNotification class]]) return;
	
	layout.columnCount = targetColumns;
	BOOL isFullScreen = (window.styleMask & NSWindowStyleMaskFullScreen);
	
	if (isFullScreen || [sender isKindOfClass:[NSNotification class]]) {
		[layout invalidateLayout];
		[self.collectionView reloadData];
	} else {
		NSRect currentFrame = window.frame;
		NSRect newContentRect = NSMakeRect(0, 0, [self getTargetWindowWidth], kFixedWindowHeight);
		NSRect newWindowFrame = [window frameRectForContentRect:newContentRect];
		CGFloat newY = NSMaxY(currentFrame) - newWindowFrame.size.height;
		NSRect finalFrame = NSMakeRect(currentFrame.origin.x, newY, newWindowFrame.size.width, newWindowFrame.size.height);

		[NSAnimationContext runAnimationGroup:^(NSAnimationContext * _Nonnull context) {
			context.duration = 0.25;
			context.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
			[[window animator] setFrame:finalFrame display:YES];
		} completionHandler:^{
			[layout invalidateLayout];
			[self.collectionView reloadData];
		}];
	}
}

#pragma mark - NSCollectionViewDataSource

- (NSInteger)collectionView:(NSCollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
	return self.fileList.count;
}

- (NSCollectionViewItem *)collectionView:(NSCollectionView *)collectionView itemForRepresentedObjectAtIndexPath:(NSIndexPath *)indexPath {
	NSCollectionViewItem *item = [collectionView makeItemWithIdentifier:kItemIdentifier forIndexPath:indexPath];
	MediaDefines *model = self.fileList[indexPath.item];
	
	[item.view.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
	item.view.wantsLayer = YES;
	item.view.layer.backgroundColor = [NSColor controlBackgroundColor].CGColor;
	item.view.layer.cornerRadius = 8.0;
	
	MediaCell *cellContent = [MediaCell initWithFileName:model.fileName type:model.type];
	[item.view addSubview:cellContent];
	[cellContent mas_makeConstraints:^(MASConstraintMaker *make) {
		make.edges.equalTo(item.view).insets(NSEdgeInsetsMake(4, 4, 4, 4));
	}];
	return item;
}

#pragma mark - MediaWaterfallLayoutDelegate

- (NSSize)collectionView:(NSCollectionView *)collectionView layout:(NSCollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
	MediaWaterfallLayout *layout = (MediaWaterfallLayout *)collectionViewLayout;
	CGFloat lockedWidth = [layout calculateLockedItemWidth];
	
	if (lockedWidth < 50) {
		NSInteger cols = self.isLargeMode ? 3 : 1;
		lockedWidth = floor(([self getTargetWindowWidth] - 40 - (cols - 1) * 10) / cols);
	}

	MediaDefines *model = self.fileList[indexPath.item];
	MediaSizeCalculator *calculator = [[MediaSizeCalculator alloc] init];
	NSArray *heights = [calculator calculateHeightsForModels:@[model] withWidth:lockedWidth];
	return NSMakeSize(lockedWidth, heights.count > 0 ? [heights.firstObject doubleValue] : 150.0);
}

#pragma mark - Private Actions

- (void)refreshUI {
	self.fileList = [[MediaStorageService sharedService] fetchManagedMediaModels];
	[self.collectionView reloadData];
}

- (void)selectFilesAction:(id)sender {
	NSOpenPanel *panel = [NSOpenPanel openPanel];
	panel.allowsMultipleSelection = YES;
	[panel beginSheetModalForWindow:self.view.window completionHandler:^(NSModalResponse result) {
		if (result == NSModalResponseOK) {
			[[MediaStorageService sharedService] importFilesFromURLs:panel.URLs completion:^{
				[self refreshUI];
			}];
		}
	}];
}

- (void)dealloc {
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
