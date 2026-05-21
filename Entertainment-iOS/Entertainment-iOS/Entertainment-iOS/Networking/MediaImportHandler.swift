//
//  MediaImportHandler.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/29.
//

import Foundation
import AVFoundation
import CryptoKit

class MediaImportHandler {
	private let repository: MediaRepositoryImpl
	
	init(repository: MediaRepositoryImpl = MediaRepositoryImpl()) {
		self.repository = repository
	}
	
	/// 处理外部传入的 URL 资源，包含安全权限获取、物理拷贝、元数据（宽高/时长）提取及持久化
	func handleIncomingURL(_ url: URL) async {
		guard url.startAccessingSecurityScopedResource() else {
			print("DEBUG: 无法获取安全访问权限")
			return
		}
		
		defer { url.stopAccessingSecurityScopedResource() }
		
		do {
			let originalFileName = url.lastPathComponent
			let fileExtension = url.pathExtension.lowercased().trimmingCharacters(in: .whitespaces)
			
			// 使用文件名生成固定 UUID 以确保跨端一致性
			let newId = UUID.from(fileName: originalFileName)
			let safeExtension = fileExtension.isEmpty ? "data" : fileExtension
			let localSaveName = "\(newId.uuidString).\(safeExtension)"
			
			let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
			let destinationURL = documentsURL.appendingPathComponent(localSaveName)
			
			if FileManager.default.fileExists(atPath: destinationURL.path) {
				try FileManager.default.removeItem(at: destinationURL)
			}
			try FileManager.default.copyItem(at: url, to: destinationURL)
			
			let mediaType: MediaType
			let videoExtensions: Set<String> = ["mp4", "mov", "m4v", "3gp", "avi"]
			
			var width: Double = 0
			var height: Double = 0

			if videoExtensions.contains(fileExtension) {
				let asset = AVURLAsset(url: destinationURL)
				let duration = try? await asset.load(.duration)
				let durationSeconds = duration != nil ? CMTimeGetSeconds(duration!) : 0
				
				if let track = try? await asset.loadTracks(withMediaType: .video).first {
					let size = try? await track.load(.naturalSize)
					width = Double(size?.width ?? 0)
					height = Double(size?.height ?? 0)
				}
				mediaType = .video(duration: durationSeconds, width: width, height: height)
			} else {
				if let imageSource = CGImageSourceCreateWithURL(destinationURL as CFURL, nil) {
					if let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any] {
						width = properties[kCGImagePropertyPixelWidth] as? Double ?? 0
						height = properties[kCGImagePropertyPixelHeight] as? Double ?? 0
					}
				}
				mediaType = .image(width: width, height: height)
			}
			
			let newItem = MediaItem(
				id: newId,
				title: url.lastPathComponent,
				url: destinationURL,
				type: mediaType,
				size: Int64((try? destinationURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0),
				createdAt: Date()
			)
			
			try await repository.upsert(newItem)
			
		} catch {
			print("DEBUG: 处理失败: \(error.localizedDescription)")
		}
	}
}

extension UUID {
	/// 基于文件名字符串通过 SHA256 哈希计算生成确定的 UUID，用于多端资源匹配
	static func from(fileName: String) -> UUID {
		let inputData = Data(fileName.utf8)
		let hashed = SHA256.hash(data: inputData)
		let bytes = Array(hashed.prefix(16))
		
		let uuidString = String(format: "%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x",
								bytes[0], bytes[1], bytes[2], bytes[3],
								bytes[4], bytes[5],
								bytes[6], bytes[7],
								bytes[8], bytes[9],
								bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15])
		
		return UUID(uuidString: uuidString) ?? UUID()
	}
}
