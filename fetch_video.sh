#!/usr/bin/env bash
#
# fetch_video.sh — 视频获取工具
# 替代直接上传视频，支持多种来源下载视频到本地
#
# 用法:
#   ./fetch_video.sh <URL> [输出目录]
#
# 支持的来源:
#   1. 直接链接 (http/https 指向 .mp4/.mov/.avi/.mkv 等)
#   2. 视频平台 (YouTube, Bilibili, 抖音等，通过 yt-dlp)
#   3. 云盘分享链接 (Google Drive, Dropbox 直链)
#
# 示例:
#   ./fetch_video.sh https://example.com/video.mp4
#   ./fetch_video.sh https://www.youtube.com/watch?v=xxxxx ./videos
#   ./fetch_video.sh https://www.bilibili.com/video/BVxxxxx

set -euo pipefail

URL="${1:-}"
OUTPUT_DIR="${2:-./videos}"

if [ -z "$URL" ]; then
    echo "用法: $0 <URL> [输出目录]"
    echo ""
    echo "支持的来源:"
    echo "  - 直接视频链接 (.mp4, .mov, .avi, .mkv, .webm, .flv)"
    echo "  - YouTube, Bilibili, 抖音, 快手等视频平台"
    echo "  - Google Drive, Dropbox 分享链接"
    echo ""
    echo "示例:"
    echo "  $0 https://example.com/video.mp4"
    echo "  $0 https://www.youtube.com/watch?v=xxxxx ./videos"
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

# 检测 URL 类型
is_direct_video() {
    local url="$1"
    echo "$url" | grep -qiE '\.(mp4|mov|avi|mkv|webm|flv|wmv|m4v|ts)(\?.*)?$'
}

is_google_drive() {
    local url="$1"
    echo "$url" | grep -qiE 'drive\.google\.com'
}

is_dropbox() {
    local url="$1"
    echo "$url" | grep -qiE 'dropbox\.com'
}

# Google Drive 直链转换
convert_gdrive_url() {
    local url="$1"
    local file_id
    # 从分享链接提取 file ID
    file_id=$(echo "$url" | grep -oP '(?<=/d/|id=)[a-zA-Z0-9_-]+' | head -1)
    if [ -n "$file_id" ]; then
        echo "https://drive.google.com/uc?export=download&id=${file_id}"
    else
        echo "$url"
    fi
}

# Dropbox 直链转换
convert_dropbox_url() {
    local url="$1"
    echo "$url" | sed 's/dl=0/dl=1/g; s/www\.dropbox\.com/dl.dropboxusercontent.com/g'
}

echo "=============================="
echo " 视频获取工具"
echo "=============================="
echo "来源: $URL"
echo "输出目录: $OUTPUT_DIR"
echo ""

# 方式1: 直接视频链接
if is_direct_video "$URL"; then
    echo "[模式] 直接下载视频文件..."
    FILENAME=$(basename "${URL%%\?*}")
    OUTPUT_PATH="${OUTPUT_DIR}/${FILENAME}"
    wget -q --show-progress -O "$OUTPUT_PATH" "$URL"
    echo ""
    echo "下载完成: $OUTPUT_PATH"
    echo "文件大小: $(du -h "$OUTPUT_PATH" | cut -f1)"
    exit 0
fi

# 方式2: Google Drive
if is_google_drive "$URL"; then
    echo "[模式] 从 Google Drive 下载..."
    DIRECT_URL=$(convert_gdrive_url "$URL")
    OUTPUT_PATH="${OUTPUT_DIR}/gdrive_video.mp4"
    wget -q --show-progress -O "$OUTPUT_PATH" "$DIRECT_URL"
    echo ""
    echo "下载完成: $OUTPUT_PATH"
    echo "文件大小: $(du -h "$OUTPUT_PATH" | cut -f1)"
    exit 0
fi

# 方式3: Dropbox
if is_dropbox "$URL"; then
    echo "[模式] 从 Dropbox 下载..."
    DIRECT_URL=$(convert_dropbox_url "$URL")
    OUTPUT_PATH="${OUTPUT_DIR}/dropbox_video.mp4"
    wget -q --show-progress -O "$OUTPUT_PATH" "$DIRECT_URL"
    echo ""
    echo "下载完成: $OUTPUT_PATH"
    echo "文件大小: $(du -h "$OUTPUT_PATH" | cut -f1)"
    exit 0
fi

# 方式4: 视频平台 (通过 yt-dlp)
if command -v yt-dlp &>/dev/null; then
    echo "[模式] 通过 yt-dlp 从视频平台下载..."
    echo ""

    # 先获取视频信息
    echo "正在获取视频信息..."
    yt-dlp --no-download --print title "$URL" 2>/dev/null || true
    echo ""

    # 下载视频，优先选择 mp4 格式
    yt-dlp \
        -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best" \
        --merge-output-format mp4 \
        -o "${OUTPUT_DIR}/%(title)s.%(ext)s" \
        --no-playlist \
        "$URL"

    echo ""
    echo "下载完成！文件保存在: $OUTPUT_DIR/"
    ls -lh "$OUTPUT_DIR/"
    exit 0
else
    echo "错误: 未安装 yt-dlp，无法从视频平台下载"
    echo "安装方法: pip3 install yt-dlp"
    exit 1
fi
