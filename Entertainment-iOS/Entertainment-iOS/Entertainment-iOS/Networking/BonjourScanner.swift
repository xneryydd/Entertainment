//
//  BonjourScanner.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/25.
//

import Foundation

/// 负责通过 Bonjour 协议在局域网内扫描并解析特定 Mac 服务的类
class BonjourScanner: NSObject, ObservableObject, NetServiceBrowserDelegate, NetServiceDelegate {
	private var browser = NetServiceBrowser()
	
	/// 存储已发现的服务对象以保持强引用，防止解析中途被释放
	private var discoveredServices = Set<NetService>()
	
	/// 供 SwiftUI 视图层展示的已发现设备列表
	@Published var availableDevices: [DeviceModel] = []
	
	/// 当前选中的服务器基础 URL
	@Published var selectedBaseURL: String?

	/// 设备信息的 UI 模型
	struct DeviceModel: Identifiable {
		let id: String
		let name: String
		let hostName: String
	}

	/// 初始化浏览器并开始在局域网内搜索指定的 TCP 服务
	func startScanning() {
		availableDevices.removeAll()
		browser.delegate = self
		browser.searchForServices(ofType: "_my-media-hub._tcp.", inDomain: "local.")
	}
	
	/// 当浏览器发现新服务时，将其加入集合并启动地址解析过程
	func netServiceBrowser(_ browser: NetServiceBrowser, didFind service: NetService, moreComing: Bool) {
		service.delegate = self
		discoveredServices.insert(service)
		service.resolve(withTimeout: 10.0)
	}
	
	/// 当服务地址解析成功时触发。优先提取 IPv4 地址，若失败则回退至主机名，并同步更新全局 APIClient 配置
	func netServiceDidResolveAddress(_ sender: NetService) {
		let ipAddress = sender.addresses?.compactMap { data -> String? in
			let address = data.withUnsafeBytes { $0.load(as: sockaddr_in.self) }
			if address.sin_family == AF_INET {
				return String(cString: inet_ntoa(address.sin_addr))
			}
			return nil
		}.first

		let finalHost = ipAddress ?? sender.hostName?.trimmingCharacters(in: ["."]) ?? ""
		
		if !finalHost.isEmpty {
			DispatchQueue.main.async {
				APIClient.shared.setupServer(host: finalHost)
				
				let newDevice = DeviceModel(id: sender.name, name: sender.name, hostName: finalHost)
				if !self.availableDevices.contains(where: { $0.id == sender.name }) {
					self.availableDevices.append(newDevice)
				}
			}
		}
	}

	/// 当服务从局域网断开或停止发布时，从可用列表中移除该设备并释放引用
	func netServiceBrowser(_ browser: NetServiceBrowser, didRemove service: NetService, moreComing: Bool) {
		DispatchQueue.main.async {
			self.availableDevices.removeAll { $0.id == service.name }
			self.discoveredServices.remove(service)
		}
	}
}
