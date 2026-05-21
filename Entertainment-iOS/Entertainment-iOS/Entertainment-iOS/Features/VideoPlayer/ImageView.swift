//
//  ImageView.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/29.
//

import Foundation
import SwiftUI

struct ImageView: View {
	@StateObject var viewModel: ImageViewModel
	@Environment(\.dismiss) private var dismiss
	
	var body: some View {
		VStack(spacing: 20) {
			imageDisplaySection
			
			VStack(alignment: .leading, spacing: 8) {
				Text(viewModel.item.title)
					.font(.title2).bold()
				
				if case let .image(w, h) = viewModel.item.type {
					Text("分辨率: \(Int(w)) x \(Int(h))")
						.font(.subheadline)
						.foregroundColor(.secondary)
				}
				
				Text("文件大小: \(ByteCountFormatter.string(fromByteCount: viewModel.item.size, countStyle: .file))")
					.font(.subheadline)
					.foregroundColor(.secondary)
			}
			.frame(maxWidth: .infinity, alignment: .leading).padding()
			
			Spacer()
			
			actionButtons
		}
		.navigationTitle("图片详情")
		.navigationBarTitleDisplayMode(.inline)
		.onAppear { viewModel.checkLocalFileConsistency() }
	}
	
	@ViewBuilder
	private var imageDisplaySection: some View {
		if let uiImage = viewModel.displayImage {
			Image(uiImage: uiImage)
				.resizable()
				.scaledToFit()
				.cornerRadius(12)
				.padding()
		} else {
			ZStack {
				RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.1))
				VStack {
					Image(systemName: "photo")
						.font(.largeTitle)
				}
			}
			.frame(height: 300).padding()
		}
	}
	
	private var actionButtons: some View {
		VStack(spacing: 12) {
			
			Button(action: {
				Task { await viewModel.deleteMedia(); dismiss() }
			}) {
				Label("删除图片", systemImage: "trash")
					.frame(maxWidth: .infinity).padding()
					.foregroundColor(.red).background(Color.red.opacity(0.1)).cornerRadius(10)
			}
		}.padding()
	}
}


