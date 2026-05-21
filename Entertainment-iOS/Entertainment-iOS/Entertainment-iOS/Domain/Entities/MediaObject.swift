//
//  MediaObject.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/26.
//

import Foundation
import RealmSwift

class MediaObject: Object {
	@Persisted(primaryKey: true) var id: UUID
	@Persisted var title: String
	@Persisted var urlString: String
	@Persisted var size: Int64
	@Persisted var createdAt: Date
	
	@Persisted var typeCategory: String
	@Persisted var width: Double
	@Persisted var height: Double
	@Persisted var videoDuration: Double
	
	@Persisted var syncStatusCategory: String
	@Persisted var syncProgress: Double
	
	/// 根据 MediaItem 业务模型初始化 Realm 持久化对象，并完成枚举类型的打平转换
	convenience init(from item: MediaItem) {
		self.init()
		self.id = item.id
		self.title = item.title
		self.urlString = item.url.absoluteString
		self.size = item.size
		self.createdAt = item.createdAt
		
		switch item.type {
		case .video(let duration, let w, let h):
			self.typeCategory = "video"
			self.videoDuration = duration
			self.width = w
			self.height = h
		case .image(let w, let h):
			self.typeCategory = "image"
			self.videoDuration = 0
			self.width = w
			self.height = h
		}
	}
	
	/// 将 Realm 持久化对象还原为具备业务逻辑的 MediaItem 结构体
	func toModel() -> MediaItem {
		let type: MediaType
		if typeCategory == "video" {
			type = .video(duration: videoDuration, width: width, height: height)
		} else {
			type = .image(width: width, height: height)
		}
		
		return MediaItem(
			id: id,
			title: title,
			url: URL(string: urlString) ?? URL(fileURLWithPath: ""),
			type: type,
			size: size,
			createdAt: createdAt
		)
	}
}
