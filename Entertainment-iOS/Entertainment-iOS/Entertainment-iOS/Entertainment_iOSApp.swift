//
//  Entertainment_iOSApp.swift
//  Entertainment-iOS
//
//  Created by 赢赢淡淡小奈尔 on 2026/4/25.
//

import SwiftUI

@main
struct Entertainment_iOSApp: App {
	let importHandler = MediaImportHandler()
	
    var body: some Scene {
        WindowGroup {
			MediaList()
			
			.onOpenURL { url in
				Task {
					// 调用 handler，它内部已经持有了 repository
					await importHandler.handleIncomingURL(url)
				}
			}
        }
    }
}
