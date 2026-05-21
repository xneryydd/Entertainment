# Entertainment - 全能影音娱乐系统

这是一个跨平台的影音娱乐解决方案，包含移动端和桌面管理端。

## 项目模块划分

* **Entertainment-iOS**: 移动客户端。主要负责手机端的媒体内容消费、视频播放与用户交互。
* **Entertainment-macOS**: 桌面管理端。主要负责后台资源管理、媒体数据处理（如视频帧分析、封面自动化提取等）。

## 核心功能特性
### iOS 移动端
* **现代响应式界面**：基于 SwiftUI 全新构建，支持丝滑的影音流媒体播放交互。
* **本地高性能缓存**：集成 RealmSwift 数据库，实现媒体元数据与播放历史的快速持久化。
* **安全传输加密**：结合 CryptoKit 确保用户凭证与敏感数据的安全。

### macOS 管理端
* **智能媒体分析**：基于苹果原生 Vision 框架进行显着性分析（Saliency Analysis），自动识别视频焦点并高效提取智能缩略图。
* **本地局域网服务**：内置 GCDWebServer，轻松将 Mac 打造成家庭局域网内的流媒体服务器。
* **经典敏捷布局**：采用 Objective-C + Masonry 编写的经典全屏管理后台，功能内聚稳定。

## 🛠 开发环境与依赖

### iOS 端
* **开发环境**: Xcode 15+ / iOS 15+
* **核心依赖**: SwiftUI, RealmSwift, Alamofire, AVFoundation, CryptoKit
* **依赖管理**: 项目通过自定义的 `ExternalLibraries` 本地包/文件夹形式集合集成了 Swift Package Manager (SPM) 依赖，无需配置 CocoaPods。
* **运行指引**: 
  1. 进入 `Entertainment-iOS` 目录。
  2. 直接双击打开 `Entertainment-iOS.xcodeproj`（或你的 `.xcworkspace`，如果最外层有包装）。
  3. 等待 Xcode 自动解析并下载 SPM 依赖包完成后，即可直接编译运行。

### macOS 端
* **开发环境**: Xcode 15+ / macOS 14+
* **核心组件**: Masonry, QuartzCore, AVFoundation, ImageIO, Vision, GCDWebServer, ifaddrs, inet, CommonDigest
* **运行指引**:
  1. 确保本地已安装 CocoaPods。
  2. 进入 `Entertainment-macOS` 目录，在终端执行 `pod install`。
  3. 执行完成后，**务必使用 Xcode 打开 `Entertainment-macOS.xcworkspace`**（而不是 .xcodeproj），然后编译运行。

## 🗺️ 跨平台联动架构

本系统两端通过网络协议进行高效解耦与协同：
1. **数据提供层**：macOS 端通过 `GCDWebServer` 监听本地网络端口，并利用 `ifaddrs`/`inet` 自动解析分配当前局域网 IP。
2. **数据消费层**：iOS 端利用 `Alamofire` 发起网络请求，解析 macOS 端提供的媒体资源 JSON，并通过 `AVFoundation` 实现无缝点播。

## 📂 目录树

```text
.
├── README.md                           # 项目整体说明文档
├── Entertainment-iOS/                  # iOS 移动客户端主目录
│   ├── Entertainment-iOS.xcworkspace   # iOS 团队开发工作空间
│   └── Entertainment-iOS/              # iOS 核心工程与源码
│       ├── Entertainment-iOS/          # iOS SwiftUI 业务源码文件夹
│       ├── Entertainment-iOS.xcodeproj # Xcode 工程文件
│       ├── ExternalLibraries/          # 集合第三方库的 SPM 本地依赖包
│       ├── refresh.sh                  # 依赖同步/刷新脚本
│       └── Entertainment-iOSTests/     # 单元测试与 UI 测试目录
│
└── Entertainment-macOS/                # macOS 桌面管理端主目录
    ├── Entertainment-macOS/            # macOS 核心业务源码 (Objective-C)
    │   ├── VC/                         # 视图控制器 (View Controllers)
    │   ├── Service/                    # 服务层 (如媒体分析、自动化缩略图提取)
    │   ├── NetWork/                    # 网络请求模块
    │   ├── MediaDefines/               # 媒体宏定义与常量配置
    │   └── Assets.xcassets             # 桌面端图片与资源素材
    ├── Entertainment-macOS.xcodeproj   # Xcode 工程文件
    ├── Entertainment-macOS.xcworkspace # CocoaPods 生成的工作空间
    ├── Podfile                         # macOS 端 CocoaPods 依赖配置文件 (Masonry, GCDWebServer等)
    └── Podfile.lock                    # 依赖版本锁定文件