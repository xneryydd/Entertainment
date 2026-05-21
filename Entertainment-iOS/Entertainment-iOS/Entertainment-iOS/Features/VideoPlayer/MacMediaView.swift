//
//  MacMediaList.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/2.
//

import SwiftUI

struct MacMediaView: View {
	@StateObject private var viewModel = MacMediaViewModel()
	
	var body: some View {
		NavigationStack {
			VStack(spacing: 0) {
				// 1. 顶部看板：直接读取 VM 算好的统计值
				syncSummaryHeader
				
				// 2. 媒体列表：遍历包装后的 visualItems
				List {
					ForEach(viewModel.visualItems) { visual in
						MediaRow(visual: visual)
					}
				}
				.listStyle(.inset)
				
				// 3. 底部控制
				controlFooter
			}
			.navigationTitle("媒体资源中心")
			.task {
				await viewModel.syncWithRemote()
			}
		}
	}
	
	private var syncSummaryHeader: some View {
		HStack(spacing: 20) {
			statusBadge(title: "待下载", count: viewModel.toDownloadCount, color: .orange)
			statusBadge(title: "待备份", count: viewModel.toUploadCount, color: .blue)
			statusBadge(title: "已同步", count: viewModel.syncedCount, color: .green)
			Spacer()
		}
		.padding()
		.background(.ultraThinMaterial)
	}

	private var controlFooter: some View {
		HStack(spacing: 15) {
			Button(action: { Task { await viewModel.syncFromMac() } }) {
				Label("同步到手机", systemImage: "arrow.down.circle.fill").frame(maxWidth: .infinity)
			}
			.buttonStyle(.borderedProminent).tint(.orange)
			
			Button(action: { Task { await viewModel.syncToMac() } }) {
				Label("备份到 Mac", systemImage: "arrow.up.circle.fill").frame(maxWidth: .infinity)
			}
			.buttonStyle(.borderedProminent).tint(.blue)
		}
		.padding().background(.ultraThinMaterial)
	}
	
	private func statusBadge(title: String, count: Int, color: Color) -> some View {
		VStack(alignment: .leading) {
			Text(title).font(.caption).foregroundColor(.secondary)
			Text("\(count)").font(.title2).bold().foregroundColor(color)
		}
	}
}

