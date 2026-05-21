//
//  MacListCell.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/1.
//

import Foundation
import SwiftUI

struct MacListCell: View {
	let device: BonjourScanner.DeviceModel
	
	var body: some View {
		HStack {
			Image(systemName: "desktopcomputer")
				.font(.title2)
				.foregroundColor(.accentColor)
			
			VStack(alignment: .leading, spacing: 4) {
				Text(device.name)
					.font(.headline)
				Text(device.hostName + ".local")
					.font(.caption)
					.foregroundColor(.secondary)
			}
			
			Spacer()
			
			Image(systemName: "chevron.right")
				.font(.caption)
				.foregroundColor(.gray)
		}
		.padding(.vertical, 4)
	}
}
