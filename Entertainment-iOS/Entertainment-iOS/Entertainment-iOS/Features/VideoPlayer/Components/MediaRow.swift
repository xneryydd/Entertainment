//
//  MediaRow.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/6.
//

import Foundation
import SwiftUI

// MARK: - 单行组件
struct MediaRow: View {
	let visual: VisualMediaItem
	
	var body: some View {
		HStack {
			Image(systemName: visual.item.type.iconName)
				.foregroundColor(.secondary)
				.frame(width: 30)
			
			VStack(alignment: .leading) {
				Text(visual.item.title).lineLimit(1)
				Text("\(ByteCountFormatter.string(fromByteCount: visual.item.size, countStyle: .file))")
					.font(.caption2).foregroundColor(.secondary)
			}
			
			Spacer()
			
			
			syncStatusIcon
		}
		.padding(.vertical, 4)
	}
	
	/// 包装同步信息
	@ViewBuilder
	private var syncStatusIcon: some View {
		switch visual.state {
		case .toDownload:
			Image(systemName: "icloud.and.arrow.down").foregroundColor(.orange)
		case .toUpload:
			Image(systemName: "arrow.up.circle").foregroundColor(.blue)
		case .synced:
			Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
		}
	}
}
