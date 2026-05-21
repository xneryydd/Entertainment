//
//  VideoView.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/26.
//

import SwiftUI
import AVKit

struct VideoView: View {
	@StateObject var videoViewModel: VideoViewModel
	// 用于删除后返回列表
	@Environment(\.dismiss) private var dismiss
	
	var body: some View {
		VStack(spacing: 20) {
			// 1. 视频预览/播放区域
			videoPlayerSection
			
			// 2. 媒体详情信息
			VStack(alignment: .leading, spacing: 8) {
				Text(videoViewModel.item.title)
					.font(.title2)
					.bold()
				
				Text("文件大小: \(ByteCountFormatter.string(fromByteCount: videoViewModel.item.size, countStyle: .file))")
					.font(.subheadline)
					.foregroundColor(.secondary)
			}
			.frame(maxWidth: .infinity, alignment: .leading)
			.padding()
			
			Spacer()
			
			// 3. 操作按钮区域
			actionButtons
		}
		.navigationTitle("视频详情")
		.navigationBarTitleDisplayMode(.inline)
		// 4. 进入界面时执行物理文件一致性检查
		.onAppear {
			videoViewModel.checkLocalFileConsistency()
		}
	}
	
	// MARK: - 视频播放逻辑
	@ViewBuilder
	private var videoPlayerSection: some View {

		VideoPlayer(player: AVPlayer(url: videoViewModel.item.localFileURL))
			.frame(height: 250)
			.cornerRadius(12)
			.padding()

	}
	
	// MARK: - 底部操作按钮
	private var actionButtons: some View {
		VStack(spacing: 12) {
			
			// 如果找到则显示
			if videoViewModel.downloadURL != nil {
				HStack {
					Image(systemName: "checkmark.circle.fill")
					Text("已就绪")
				}
				.foregroundColor(.secondary)
				.padding(.vertical, 8)
			}

			// 删除按钮
			Button(action: {
				Task {
					await videoViewModel.deleteMedia()
					await videoViewModel.loadLocalResource()
					dismiss()
				}
			}) {
				HStack {
					Image(systemName: "trash")
					Text("删除资源")
				}
				.frame(maxWidth: .infinity)
				.padding()
				.foregroundColor(.red)
				.background(Color.red.opacity(0.1))
				.cornerRadius(10)
			}
		}
		.padding()
	}
}
