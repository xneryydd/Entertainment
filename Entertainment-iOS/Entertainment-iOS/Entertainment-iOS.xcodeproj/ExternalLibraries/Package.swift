// swift-tools-version: 5.9
import PackageDescription

let package = Package(
	name: "ExternalLibraries",
	platforms: [.iOS(.v13)],
	products: [
		// 关键点：在这里定义一个 Library，它会包含你所有的依赖
		.library(name: "ExternalLibraries", targets: ["ExternalLibraries"])
	],
	dependencies: [
		// 1. 这里负责“下载”
		.package(url: "https://github.com/Alamofire/Alamofire", from: "5.0.0"),
		.package(url: "https://github.com/onevcat/Kingfisher", from: "7.0.0"),
		.package(url: "https://github.com/SnapKit/SnapKit", from: "5.0.0"),
		.package(url: "https://github.com/airbnb/lottie-ios", from: "4.0.0"),
		.package(url: "https://github.com/realm/realm-swift", from: "10.0.0"),
		.package(url: "https://github.com/renzifeng/ZFPlayer", from: "4.0.0")
	],
	targets: [
		// 2. 这里负责“打包关联”
		.target(
			name: "ExternalLibraries",
			dependencies: [
				"Alamofire",
				"Kingfisher",
				"SnapKit",
				.product(name: "Lottie", package: "lottie-ios"),
				.product(name: "RealmSwift", package: "realm-swift"),
				"ZFPlayer"
			]
		)
	]
)
