//
//  VideoListCell.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/26.
//

import Foundation
import SwiftUI

struct MediaListCell: View {
	let mediaItem: MediaItem
	
	var body: some View {
		VStack(alignment: .leading, spacing: 4) {
			Text(mediaItem.title)
				.font(.headline)
			
			Group {
				switch mediaItem.type {
				case .image:
					Text("图片")
				case .video:
					Text("视频")
				}
				
				
			}
			.font(.subheadline)
			.foregroundColor(.secondary)
		}
	}
}
