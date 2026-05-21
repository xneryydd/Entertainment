// swift-tools-version: 5.9
import PackageDescription

let package = Package(
	name: "ExternalLibraries",
	platforms: [.iOS(.v13)],
	products: [
		.library(name: "ExternalLibraries", targets: ["ExternalLibraries"])
	],
	dependencies: [
		.package(url: "https://github.com/Alamofire/Alamofire", from: "5.0.0"),
		.package(url: "https://github.com/onevcat/Kingfisher", from: "7.0.0"),
		.package(url: "https://github.com/SnapKit/SnapKit", from: "5.0.0"),
		.package(url: "https://github.com/airbnb/lottie-ios.git", from: "4.4.0"),
		.package(url: "https://github.com/realm/realm-swift", from: "10.0.0"),
		// .package(url: "https://github.com/renzifeng/ZFPlayer", branch: "master") // 暂时注释
	],
	targets: [
		.target(
			name: "ExternalLibraries",
			dependencies: [
				"Alamofire",
				"Kingfisher",
				"SnapKit",
				.product(name: "Lottie", package: "lottie-ios"),
				.product(name: "RealmSwift", package: "realm-swift"),
			],
			path: "./"  // 强制指向当前包根目录，寻找任何 .swift 文件
		)
	]
)
