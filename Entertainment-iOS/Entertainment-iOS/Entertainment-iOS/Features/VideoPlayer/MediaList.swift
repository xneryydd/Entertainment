//
//  ContentView.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/25.
//

import SwiftUI

struct MediaList: View {
	@StateObject var videoListViewModel: VideoListViewModel = VideoListViewModel()
	
	@State private var isMacListView = false
	
	var body: some View {
		NavigationStack {
			VStack {
				if videoListViewModel.isLoading {
					ProgressView("加载中...")
				} else {
					List(videoListViewModel.mediaItems) { mediaItem in
						// 使用 NavigationLink 实现点击跳转
						NavigationLink {
							MediaView(item: mediaItem)
						} label: {
							MediaListCell(mediaItem: mediaItem)
							
						}
					}
					.navigationTitle("视频列表")
					.toolbar {
						ToolbarItem(placement: .navigationBarTrailing) {
							Button {
								isMacListView = true
							} label: {
								Image(systemName: "plus")
							}
						}
					}
					.navigationDestination(isPresented: $isMacListView) {
						MacListView()
					}
		
					
				}
			}
			.navigationTitle("视频列表")
			.task {
				await videoListViewModel.loadMediaList()
			}
		}
	}
}


