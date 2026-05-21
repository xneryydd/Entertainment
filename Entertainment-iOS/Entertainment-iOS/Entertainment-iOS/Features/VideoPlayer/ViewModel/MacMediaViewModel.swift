//
//  MacMediaViewModel.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/2.
//

import Foundation
import Combine

/// 媒体同步状态
enum MediaSyncState {
	case toDownload  // Mac 有，本地无
	case toUpload    // 本地有，Mac 无
	case synced      // 两端已同步
}

/// 将媒体数据与同步状态绑定的 UI 包装模型
struct VisualMediaItem: Identifiable {
	let id: UUID
	let item: MediaItem
	let state: MediaSyncState
}

@MainActor
class MacMediaViewModel: ObservableObject {
	/// 供视图直接使用的媒体列表数组
	@Published var visualItems: [VisualMediaItem] = []
	
	/// 待下载项统计
	@Published var toDownloadCount: Int = 0
	/// 待上传项统计
	@Published var toUploadCount: Int = 0
	/// 已同步项统计
	@Published var syncedCount: Int = 0
	
	/// 列表是否正在刷新
	@Published var isRefreshing: Bool = false
	
	let repository: MediaRepositoryImpl
	
	init(repository: MediaRepositoryImpl = MediaRepositoryImpl()) {
		self.repository = repository
		Task { await refreshList() }
	}
	
	/// 比对本地文件与远端列表，重新生成同步状态数组并更新统计信息
	func refreshList() async {
		self.isRefreshing = true
		
		let localUUIDs = repository.getLocalDownloadedUUIDs()
		
		guard let remoteItems = try? await repository.syncRemoteList() else {
			self.isRefreshing = false
			return
		}
		
		let remoteUUIDSet = Set(remoteItems.map { $0.id })
		var tempResults: [VisualMediaItem] = []
		
		// 处理 Mac 端已知的项
		for item in remoteItems {
			let isPresentLocally = localUUIDs.contains(item.id)
			let state: MediaSyncState = isPresentLocally ? .synced : .toDownload
			tempResults.append(VisualMediaItem(id: item.id, item: item, state: state))
		}
		
		// 处理仅存在于本地的项
		let onlyInLocal = localUUIDs.subtracting(remoteUUIDSet)
		for uuid in onlyInLocal {
			if let localDetail = repository.fetchItem(by: uuid) {
				tempResults.append(VisualMediaItem(id: uuid, item: localDetail, state: .toUpload))
			} else {
				let fallbackItem = MediaItem(id: uuid, title: "未同步项目", url: URL(string: "file://local")!, type: .image(width:0,height:0), size: 0, createdAt: Date())
				tempResults.append(VisualMediaItem(id: uuid, item: fallbackItem, state: .toUpload))
			}
		}
		
		self.visualItems = tempResults
		self.updateCounts()
		self.isRefreshing = false
	}
	
	/// 内部方法：更新各状态项的数量统计
	private func updateCounts() {
		self.toDownloadCount = visualItems.filter { $0.state == .toDownload }.count
		self.toUploadCount = visualItems.filter { $0.state == .toUpload }.count
		self.syncedCount = visualItems.filter { $0.state == .synced }.count
	}
	
	/// 手动触发远端列表同步
	func syncWithRemote() async {
		self.isRefreshing = true
		defer { self.isRefreshing = false }
		try? await repository.syncRemoteList()
		await refreshList()
	}
	
	/// 批量执行下载任务（Mac -> 本地）
	func syncFromMac() async {
		let targets = visualItems.filter { $0.state == .toDownload }
		for vItem in targets {
			try? await repository.performDownload(vItem.item)
		}
		await refreshList()
	}
	
	/// 批量执行上传任务（本地 -> Mac）
	func syncToMac() async {
		let targets = visualItems.filter { $0.state == .toUpload }
		for vItem in targets {
			try? await repository.upload(vItem.item)
		}
		await refreshList()
	}
}
