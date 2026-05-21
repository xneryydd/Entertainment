//
//  VideoAddView.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/28.
//

import Foundation
import SwiftUI

struct MacListView: View {
	@StateObject private var viewModel = MacViewModel()
	
	var body: some View {
		NavigationStack {
			VStack {
				if viewModel.scanner.availableDevices.isEmpty {
					VStack(spacing: 20) {
						ProgressView()
						Text("正在寻找局域网内的服务器...")
							.foregroundColor(.secondary)
					}
					.frame(maxHeight: .infinity)
				} else {
					List(viewModel.scanner.availableDevices) { device in
						// 点击设备可以进行连接或进入文件列表
						NavigationLink {
							MacMediaView()
						} label: {
							MacListCell(device: device)
						}
					}
					.listStyle(InsetGroupedListStyle())
				}
			}
			.navigationTitle("选择 Mac 服务器")
			.toolbar {
				ToolbarItem(placement: .navigationBarTrailing) {
					if viewModel.isScanning {
						ProgressView()
					} else {
						Button {
							viewModel.startDiscovery()
						} label: {
							Image(systemName: "arrow.clockwise")
						}
					}
				}
			}
			.onAppear {
				// 页面打开时自动开始扫描
				viewModel.startDiscovery()
			}
		}
	}
}
