import Foundation
import RealmSwift

class MediaRepositoryImpl: MediaRepositoryProtocol {
	let apiClient: APIClient
	
	private var realm: Realm? {
		try? Realm()
	}
	
	init(apiClient: APIClient = .shared) {
		self.apiClient = apiClient
	}
	
	/// 根据 UUID 从本地数据库获取指定的媒体项目
	func fetchItem(by id: UUID) -> MediaItem? {
		return realm?.object(ofType: MediaObject.self, forPrimaryKey: id)?.toModel()
	}
	
	/// 获取按创建时间倒序排列的本地媒体列表
	func fetchMediaList() async throws -> [MediaItem] {
		guard let realm = realm else { return [] }
		let results = realm.objects(MediaObject.self).sorted(byKeyPath: "createdAt", ascending: false)
		return results.map { $0.toModel() }
	}
	
	/// 从本地数据库中物理删除指定的媒体记录
	func delete(_ item: MediaItem) async throws {
		try await MainActor.run {
			guard let realm = self.realm,
				  let object = realm.object(ofType: MediaObject.self, forPrimaryKey: item.id) else {
				return
			}
			try realm.write {
				realm.delete(object)
			}
		}
	}
	
	/// 更新或插入媒体模型到本地数据库
	func upsert(_ item: MediaItem) async throws {
		try await MainActor.run {
			guard let realm = self.realm else { return }
			try realm.write {
				realm.add(MediaObject(from: item), update: .modified)
			}
		}
	}

	/// 校验本地沙盒是否存在对应的物理文件，若存在则返回其本地 URL
	func checkLocalStorage(_ item: MediaItem) -> URL? {
		let fileExtension = item.url.pathExtension
		let fileName = "\(item.id.uuidString).\(fileExtension.isEmpty ? "mp4" : fileExtension)"
		let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
		let expectedLocalURL = documentsURL.appendingPathComponent(fileName)

		return FileManager.default.fileExists(atPath: expectedLocalURL.path) ? expectedLocalURL : nil
	}
	
	/// 从远端服务器拉取最新的媒体资源清单
	func syncRemoteList() async throws -> [MediaItem] {
		return try await apiClient.fetchMediaList()
	}

	/// 将本地文件同步上传至远端服务器
	func upload(_ item: MediaItem) async throws {
		guard let localURL = checkLocalStorage(item) else {
			throw NSError(domain: "SyncError", code: 404, userInfo: [NSLocalizedDescriptionKey: "本地文件不存在"])
		}
		
		try await apiClient.upload(item: item)
	}

	/// 执行物理下载任务，并在完成后将资源路径本地化并更新数据库记录
	func performDownload(_ item: MediaItem) async throws {
		let fileExtension = item.fileExtension
		let fileName = "\(item.id.uuidString).\(fileExtension)"
		let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
		let destinationURL = documentsURL.appendingPathComponent(fileName)
		
		do {
			_ = try await apiClient.download(url: item.url, fileName: fileName)
			
			let localizedItem = MediaItem(
				id: item.id,
				title: item.title,
				url: destinationURL,
				type: item.type,
				size: item.size,
				createdAt: item.createdAt
			)
			
			try await upsert(localizedItem)
		} catch {
			throw error
		}
	}
	
	/// 获取当前本地数据库中存储的所有媒体 UUID 集合
	func getLocalDownloadedUUIDs() -> Set<UUID> {
		guard let realm = self.realm else { return [] }
		let allLocalItems = realm.objects(MediaObject.self)
		return Set(allLocalItems.map { $0.id })
	}
}
