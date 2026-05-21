//
//  APIClient.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/25.
//

import Foundation
import Alamofire

/// 自定义 URLProtocol，用于拦截网络请求并返回静态 Mock 数据，常用于单元测试
class MockURLProtocol: URLProtocol {
	/// 存储待返回的模拟数据
	static var mockData: Data?

	override class func canInit(with request: URLRequest) -> Bool {
		return true
	}
	
	override class func canonicalRequest(for request: URLRequest) -> URLRequest {
		return request
	}
	
	/// 模拟网络加载过程并手动分发 Mock 数据及 HTTP 响应
	override func startLoading() {
		if let data = MockURLProtocol.mockData {
			self.client?.urlProtocol(self, didLoad: data)
			
			let response = HTTPURLResponse(url: request.url!,
										 statusCode: 200,
										 httpVersion: nil,
										 headerFields: nil)!
			self.client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
		}
		self.client?.urlProtocolDidFinishLoading(self)
	}

	override func stopLoading() {}
}

enum APIError: Error {
	case invalidResponse
	case decodingError
	case serverError(Int)
}

/// 负责网络通讯的核心客户端，基于 Alamofire 封装，支持 REST 请求、文件下载及上传
class APIClient {
	static let shared = APIClient()
	private let session: Session
	
	private init() {
		let configuration = URLSessionConfiguration.af.default
		configuration.timeoutIntervalForRequest = 15
		self.session = Session(configuration: configuration)
	}

	/// 配置并更新全局服务器主机地址，自动处理端口及协议头前缀
	func setupServer(host: String) {
		let formattedHost = host.contains(":") ? host : "\(host):8080"
		let urlString = host.hasPrefix("http") ? host : "http://\(formattedHost)"
		
		Endpoints.dynamicBaseURL = urlString
		print("🚀 [APIClient] 服务器地址更新为: \(Endpoints.dynamicBaseURL)")
	}

	/// 从远端获取媒体列表数据并自动转换为业务模型
	func fetchMediaList() async throws -> [MediaItem] {
		let dtos: [MediaItemDTO] = try await request(Endpoints.fetchList)
		return dtos.map { $0.toModel() }
	}
	
	/// 通用泛型请求方法，支持将 JSON 响应解析为符合 Decodable 协议的 DTO 模型
	func request<T: Decodable>(_ endpoint: URLRequestConvertible) async throws -> T {
		return try await session
			.request(endpoint)
			.validate()
			.serializingDecodable(T.self)
			.value
	}
	
	/// 将远端资源下载至本地沙盒 Document 目录
	func download(url: URL, fileName: String) async throws -> URL {
		let destination: DownloadRequest.Destination = { _, _ in
			let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
			let fileURL = documentsURL.appendingPathComponent(fileName)
			return (fileURL, [.removePreviousFile, .createIntermediateDirectories])
		}
		
		return try await session
			.download(url, to: destination)
			.validate()
			.serializingDownloadedFileURL()
			.value
	}
	
	/// 采用二进制流方式上传本地媒体文件，并通过 Header 传递 ID、文件名及类型元数据
	func upload(item: MediaItem) async throws -> String {
		var urlRequest = try Endpoints.uploadMedia.asURLRequest()
		
		urlRequest.setValue(item.id.uuidString, forHTTPHeaderField: "X-File-ID")
		urlRequest.setValue(item.title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed), forHTTPHeaderField: "X-File-Name")
		
		let typeString: String
		if case .video = item.type {
			typeString = "video"
		} else {
			typeString = "image"
		}
		urlRequest.setValue(typeString, forHTTPHeaderField: "X-File-Type")
		urlRequest.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
		
		let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
		let localURL = documentsURL.appendingPathComponent(item.localFileName)
		
		return try await session
			.upload(localURL, with: urlRequest)
			.validate()
			.serializingString()
			.value
	}
}

/// 媒体项目数据传输对象，用于映射服务端返回的 JSON 数据结构
struct MediaItemDTO: Codable {
	let id: UUID
	let title: String
	let url: String
	let type: String
	let size: Int64?
	let createdAt: Double?
	let width: Double?
	let height: Double?
	let duration: Double?
	let extensionName: String?

	enum CodingKeys: String, CodingKey {
		case id, title, url, type, size, createdAt, width, height, duration
		case extensionName = "extension"
	}

	/// 将传输对象还原为包含关联值的业务模型 MediaItem
	func toModel() -> MediaItem {
		let mediaType: MediaType
		if type == "video" {
			mediaType = .video(duration: duration ?? 0, width: width ?? 0, height: height ?? 0)
		} else {
			mediaType = .image(width: width ?? 0, height: height ?? 0)
		}
		
		return MediaItem(
			id: id,
			title: title,
			url: URL(string: url) ?? URL(string: "about:blank")!,
			type: mediaType,
			size: size ?? 0,
			createdAt: Date(timeIntervalSince1970: createdAt ?? Date().timeIntervalSince1970)
		)
	}
}
