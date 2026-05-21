//
//  MediaViewModelProtocol.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/29.
//

import Foundation
import SwiftUI

@MainActor
protocol MediaViewModelProtocol: ObservableObject {
	var item: MediaItem { get set }
	var repository: MediaRepositoryImpl { get }
	
	func loadLocalResource() async
	func deleteMedia() async
	func refreshItem()
	func checkLocalFileConsistency()
}

// 通过协议扩展提供通用逻辑的默认实现
extension MediaViewModelProtocol {
	func refreshItem() {
		if let updatedItem = repository.fetchItem(by: item.id) {
			self.item = updatedItem
		}
	}
	
	func deleteMedia() async {
		do {
			try await repository.delete(item)
		} catch {
			print("删除失败: \(error)")
		}
	}
}
