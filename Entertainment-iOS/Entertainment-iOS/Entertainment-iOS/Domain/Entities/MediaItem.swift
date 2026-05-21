//
//  MediaItem.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/25.
//

import Foundation
import RealmSwift
// Model

struct MediaItem: Identifiable, Equatable {
	let id: UUID
	let title: String
	let url: URL
	let type: MediaType
	let size: Int64
	let createdAt: Date
	
	
	var fileExtension: String {
		let urlExt = url.pathExtension.lowercased()
		if !urlExt.isEmpty { return urlExt }
		
		switch type {
		case .video: return "mp4"
		case .image: return "jpg"
		}
	}

	/// 拼接本地存储的文件名
	var localFileName: String {
		return "\(id.uuidString).\(fileExtension)"
	}
}

enum MediaType: Equatable {
	case video(duration: TimeInterval, width: Double, height: Double)
	case image(width: Double, height: Double)
	
	var iconName: String {
		switch self {
		case .video: return "video.fill"
		case .image: return "photo.fill"
		}
	}
}



