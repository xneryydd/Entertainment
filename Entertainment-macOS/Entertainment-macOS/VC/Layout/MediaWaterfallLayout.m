//
//  MediaWaterfallLayout.m
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/12.
//

#import "MediaWaterfallLayout.h"

@interface MediaWaterfallLayout ()
@property (nonatomic, strong) NSMutableDictionary<NSIndexPath *, NSCollectionViewLayoutAttributes *> *attributesMap;
@property (nonatomic, assign) CGFloat contentHeight;
@end

@implementation MediaWaterfallLayout

- (CGFloat)calculateLockedItemWidth {
	CGFloat totalWidth = self.collectionView.bounds.size.width;
	if (totalWidth <= 0) return 200.0;
	CGFloat availableWidth = totalWidth - self.sectionInset.left - self.sectionInset.right;
	return floor((availableWidth - (self.columnCount - 1) * self.itemSpacing) / (CGFloat)self.columnCount);
}

- (void)prepareLayout {
	[super prepareLayout];
	self.attributesMap = [NSMutableDictionary dictionary];
	self.contentHeight = 0;
	NSInteger itemCount = [self.collectionView numberOfItemsInSection:0];
	if (itemCount == 0) return;

	CGFloat itemWidth = [self calculateLockedItemWidth];
	

	NSInteger count = self.columnCount;
	CGFloat columnY[count];
	for (int i = 0; i < count; i++) {
		columnY[i] = self.sectionInset.top;
	}

	for (NSInteger i = 0; i < itemCount; i++) {
		NSIndexPath *indexPath = [NSIndexPath indexPathForItem:i inSection:0];
		
		NSInteger shortestColumn = 0;
		for (int j = 1; j < count; j++) {
			// 现在这里的 columnY[j] 是安全的了
			if (columnY[j] < columnY[shortestColumn]) {
				shortestColumn = j;
			}
		}

		id<MediaWaterfallLayoutDelegate> delegate = (id)self.collectionView.delegate;
		NSSize itemSize = [delegate collectionView:self.collectionView layout:self sizeForItemAtIndexPath:indexPath];
		
		CGFloat x = self.sectionInset.left + shortestColumn * (itemWidth + self.itemSpacing);
		CGFloat y = columnY[shortestColumn];
		
		NSCollectionViewLayoutAttributes *attr = [NSCollectionViewLayoutAttributes layoutAttributesForItemWithIndexPath:indexPath];
		attr.frame = NSMakeRect(x, y, itemWidth, itemSize.height);
		self.attributesMap[indexPath] = attr;
		
		// 现在这里的累加也是安全的
		columnY[shortestColumn] += itemSize.height + self.itemSpacing;
	}

	for (int i = 0; i < count; i++) {
		self.contentHeight = MAX(self.contentHeight, columnY[i]);
	}
	self.contentHeight += self.sectionInset.bottom;
}

- (NSSize)collectionViewContentSize {
	return NSMakeSize(self.collectionView.bounds.size.width, self.contentHeight);
}

- (NSArray<NSCollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(NSRect)rect {
	NSMutableArray *result = [NSMutableArray array];
	[self.attributesMap enumerateKeysAndObjectsUsingBlock:^(NSIndexPath *index, NSCollectionViewLayoutAttributes *attr, BOOL *stop) {
		if (NSIntersectsRect(rect, attr.frame)) [result addObject:attr];
	}];
	return result;
}

- (NSCollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(NSIndexPath *)indexPath {
	return self.attributesMap[indexPath];
}

- (BOOL)shouldInvalidateLayoutForBoundsChange:(NSRect)newBounds { return YES; }

@end
