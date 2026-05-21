//
//  MediaRepositoryProtocol.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/25.
//

import Foundation

// 仓库继承协议/接口
protocol MediaRepositoryProtocol {

	func fetchMediaList() async throws -> [MediaItem]
	
	func checkLocalStorage(_ item: MediaItem) -> URL?
	
	func delete(_ item: MediaItem) async throws

}
