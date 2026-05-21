//
//  MacViewModel.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/1.
//

import Foundation

@MainActor
class MacViewModel: ObservableObject {
	// 引用 BonjourScanner iOS、Mac连接类
	@Published var scanner = BonjourScanner()
	@Published var isScanning = false
	
	
	func startDiscovery() {
		isScanning = true
		scanner.startScanning()
		
		DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
			self.isScanning = false
		}
	}
}
