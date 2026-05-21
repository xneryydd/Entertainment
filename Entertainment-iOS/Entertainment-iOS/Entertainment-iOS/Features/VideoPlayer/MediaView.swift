//
//  MediaView.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/29.
//

import Foundation
import SwiftUI

struct MediaView: View {
	let item: MediaItem
	
	var body: some View {
		switch item.type {
		case .video:
			VideoView(videoViewModel: VideoViewModel(item: item))
		case .image:
			ImageView(viewModel: ImageViewModel(item: item))
		}
	}
}


extension MediaItem {
	var localFileURL: URL {
		let currentDocumentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
		
		
		let fileName = url.lastPathComponent
		
		
		return currentDocumentsPath.appendingPathComponent(fileName)
	}
}
