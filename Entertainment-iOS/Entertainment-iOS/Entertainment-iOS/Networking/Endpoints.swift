import Foundation
import Alamofire

/// 定义与远端服务器交互的 API 路由及其转换逻辑
enum Endpoints: URLRequestConvertible {
	case fetchList
	case getDetail(id: String)
	case uploadMedia
	case updateStatus(id: String)

	/// 全局动态基础 URL，通常由 Bonjour 扫描器自动解析并填充（例如 http://192.168.1.5:8080）
	static var dynamicBaseURL: String = "http://localhost:8080"

	/// 各端点的 HTTP 请求方法映射
	private var method: HTTPMethod {
		switch self {
		case .fetchList, .getDetail: return .get
		case .uploadMedia, .updateStatus: return .post
		}
	}

	/// 各端点对应的 URL 路径，需与服务端定义的 Handler 路径严格一致
	private var path: String {
		switch self {
		case .fetchList: return "/v1/media/list"
		case .getDetail(let id): return "/v1/media/\(id)"
		case .uploadMedia: return "/v1/media/upload"
		case .updateStatus: return "/v1/media/sync"
		}
	}

	/// 将路由 case 转换为符合 Alamofire 要求的 URLRequest，并根据请求类型配置差异化的超时时间
	func asURLRequest() throws -> URLRequest {
		guard let baseURL = URL(string: Endpoints.dynamicBaseURL) else {
			throw AFError.invalidURL(url: Endpoints.dynamicBaseURL)
		}
		
		let url = baseURL.appendingPathComponent(path)
		var request = URLRequest(url: url)
		request.method = method
		request.timeoutInterval = (method == .post) ? 60 : 30
		
		return request
	}
}
