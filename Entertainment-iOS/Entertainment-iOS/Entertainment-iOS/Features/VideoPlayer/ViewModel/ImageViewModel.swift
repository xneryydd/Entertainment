//
//  ImageViewModel.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/29.
//

import Foundation
import UIKit

@MainActor
class ImageViewModel: ObservableObject, MediaViewModelProtocol {
	@Published var item: MediaItem
	@Published var displayImage: UIImage? = nil
	
	let repository: MediaRepositoryImpl
	
	init(item: MediaItem, repository: MediaRepositoryImpl = .init()) {
		self.item = item
		self.repository = repository
		loadLocalImage()
	}
	
	/// 检查本地存储状态并刷新资源
	func loadLocalResource() async {
		_ = repository.checkLocalStorage(item)
		refreshItem()
		loadLocalImage()
	}
	
	/// 从本地文件路径加载图片数据并更新显示
	func loadLocalImage() {
		let url = item.localFileURL
		if let data = try? Data(contentsOf: url),
		   let uiImage = UIImage(data: data) {
			self.displayImage = uiImage
		}
	}
	
	/// 验证物理文件与模型的一致性，根据文件是否存在更新显示状态
	func checkLocalFileConsistency() {
		let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
		let localURL = documentsURL.appendingPathComponent(item.localFileName)
		
		let fileExists = FileManager.default.fileExists(atPath: localURL.path)
		
		if fileExists {
			if displayImage == nil {
				loadLocalImage()
			}
		} else {
			self.displayImage = nil
		}
		
		refreshItem()
	}
}
