#!/bin/bash

# --- 配置区 ---
# 请根据你的代理工具修改端口，通常为 7890 (Clash), 1080 (Shadowsocks), 1087 (Surge)
PROXY_PORT="7890"
PROXY_URL="http://127.0.0.1:$PROXY_PORT"

# --- 颜色定义 ---
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # 无颜色

echo -e "${YELLOW}=== Xcode SPM 终端优化工具 ===${NC}"

show_menu() {
    echo -e "\n1) 🚀 开启 Git 全局代理 (端口: $PROXY_PORT)"
    echo -e "2) 🛑 关闭 Git 全局代理"
    echo -e "3) 🧹 清理 SPM & Xcode 缓存 (解决卡死)"
    echo -e "4) 🔍 诊断当前目录的 SPM 状态"
    echo -e "5) 🛠️ 优化 Git 传输设置 (增大缓存/并发)"
    echo -e "q) 退出"
    echo -ne "\n请选择操作: "
}

while true; do
    show_menu
    read choice
    case $choice in
        1)
            git config --global http.proxy $PROXY_URL
            git config --global https.proxy $PROXY_URL
            echo -e "${GREEN}✅ 已开启代理: $PROXY_URL${NC}"
            ;;
        2)
            git config --global --unset http.proxy
            git config --global --unset https.proxy
            echo -e "${YELLOW}❌ 已关闭代理${NC}"
            ;;
        3)
            echo -e "${YELLOW}正在清理缓存...${NC}"
            rm -rf ~/Library/org.swift.swiftpm
            rm -rf ~/Library/Caches/org.swift.swiftpm
            echo -ne "是否同时清理 DerivedData? (y/n): "
            read del_derived
            if [ "$del_derived" = "y" ]; then
                rm -rf ~/Library/Developer/Xcode/DerivedData
                echo -e "${GREEN}DerivedData 已清空${NC}"
            fi
            echo -e "${GREEN}✅ 缓存清理完毕${NC}"
            ;;
		4)
            if [ -f "Package.swift" ]; then
                echo -e "${YELLOW}检测到 Swift Package，正在解析...${NC}"
                swift package resolve
            elif [ -d *.xcodeproj ] || [ -d *.xcworkspace ]; then
                echo -e "${YELLOW}检测到 Xcode 项目，正在尝试解析 SPM 依赖...${NC}"
                # 使用专门针对 iOS App 项目的命令
                xcodebuild -resolvePackageDependencies
            else
                echo -e "${RED}错误: 当前目录下未找到 Package.swift 或 .xcodeproj${NC}"
                echo -e "当前目录内容:"
                ls -F
            fi
            ;;
        5)
            # 增大 Git 缓存，防止大仓库下载中断
            git config --global http.postBuffer 524288000
            # 开启并行下载
            git config --global fetch.parallel 0
            echo -e "${GREEN}✅ Git 传输性能已优化${NC}"
            ;;
        q)
            exit 0
            ;;
        *)
            echo -e "${RED}无效选择${NC}"
            ;;
    esac
done
