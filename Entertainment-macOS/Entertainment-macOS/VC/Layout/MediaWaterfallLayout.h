//
//  MediaWaterfallLayout.h
//  Entertainment-macOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/12.
//

#import <AppKit/AppKit.h>

/// 瀑布流布局协议：用于获取 Item 高度
@protocol MediaWaterfallLayoutDelegate <NSCollectionViewDelegate>
- (NSSize)collectionView:(NSCollectionView *)collectionView layout:(NSCollectionViewLayout *)layout sizeForItemAtIndexPath:(NSIndexPath *)indexPath;
@end

@interface MediaWaterfallLayout : NSCollectionViewLayout

@property (nonatomic, assign) NSInteger columnCount;
@property (nonatomic, assign) CGFloat itemSpacing;
@property (nonatomic, assign) NSEdgeInsets sectionInset;

/// 根据容器宽度计算单列宽度
- (CGFloat)calculateLockedItemWidth;

@end
