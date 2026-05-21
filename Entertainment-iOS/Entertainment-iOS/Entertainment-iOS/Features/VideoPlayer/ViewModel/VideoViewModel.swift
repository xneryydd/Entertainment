//
//  VideoViewModel.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/26.
//

import Foundation

@MainActor
class VideoViewModel: ObservableObject, MediaViewModelProtocol {
	/// 当前关联的媒体模型数据
	@Published var item: MediaItem
	
	/// 本地资源的下载或存储 URL
	@Published var downloadURL: URL? = nil
	
	internal let repository: MediaRepositoryImpl
	
	init(item: MediaItem, repository: MediaRepositoryImpl = .init()) {
		self.item = item
		self.repository = repository
	}
	
	/// 加载本地资源路径并刷新当前项目状态
	func loadLocalResource() async {
		let localURL = repository.checkLocalStorage(item)
		self.downloadURL = localURL
		refreshItem()
	}
	
	/// 从数据库重新读取最新的项目数据以保持状态同步
	func refreshItem() {
		if let updatedItem = repository.fetchItem(by: item.id) {
			self.item = updatedItem
		}
	}
	
	/// 执行媒体资源的删除操作
	func deleteMedia() async {
		do {
			try await repository.delete(item)
		} catch {
			print("删除失败")
		}
	}
	
	/// 检查物理文件是否存在，并触发视图状态刷新
	func checkLocalFileConsistency() {
		let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
		let localURL = documentsURL.appendingPathComponent(item.localFileName)
		
		let fileExists = FileManager.default.fileExists(atPath: localURL.path)
		
		if fileExists {
			print("✅ 物理文件就绪: \(item.id)")
		} else {
			print("ℹ️ 物理文件缺失: \(item.id)")
		}
		
		refreshItem()
	}
}
