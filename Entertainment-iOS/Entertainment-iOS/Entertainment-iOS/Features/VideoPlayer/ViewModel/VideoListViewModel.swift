//
//  VideoViewModel.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/25.
//

import Foundation
import Combine
import RealmSwift

@MainActor
class VideoListViewModel: ObservableObject {
	/// 供视图监听的媒体项目数组
	@Published var mediaItems: [MediaItem] = []
	
	/// 加载状态标识
	@Published var isLoading: Bool = false
	
	/// 错误信息提示，加载失败时非空
	@Published var errorMessage: String? = nil
	
	private var notificationToken: NotificationToken?
	private let mediaRepositoryImpl: MediaRepositoryImpl
	
	init(repository: MediaRepositoryImpl = MediaRepositoryImpl(apiClient: .shared)) {
		self.mediaRepositoryImpl = repository
	}
	
	/// 从远端仓库异步加载媒体列表，并更新加载状态与错误处理
	func loadMediaList() async {
		isLoading = true
		errorMessage = nil
		
		do {
			let items = try await mediaRepositoryImpl.fetchMediaList()
			self.mediaItems = items
		} catch {
			self.errorMessage = "无法连接到 Mac 资源中心"
			print("Fetch Error: \(error)")
		}
		
		isLoading = false
	}
	
	/// 建立 Realm 数据库观察者，当本地 MediaObject 集合发生变动时自动刷新视图模型
	private func observeDatabase() {
		let realm = try! Realm()
		let results = realm.objects(MediaObject.self).sorted(byKeyPath: "createdAt", ascending: false)

		notificationToken = results.observe { [weak self] (changes: RealmCollectionChange) in
			guard let self = self else { return }
			
			switch changes {
			case .initial(let collection), .update(let collection, _, _, _):
				self.mediaItems = collection.map { $0.toModel() }
				
			case .error(let error):
				print("读取数据库失败: \(error)")
			}
		}
	}

	deinit {
		notificationToken?.invalidate()
	}
}
