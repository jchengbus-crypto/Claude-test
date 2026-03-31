# Videocut Skills for Claude Code

> 用 Claude Code Skills 构建的视频剪辑 Agent，专为口播视频设计

## 安装

```bash
# 克隆到 Claude Code skills 目录
git clone https://github.com/Ceeon/videocut-skills.git ~/.claude/skills/videocut
```

## 功能

| Skill | 功能 | 输入 | 输出 |
|-------|------|------|------|
| `/videocut:安装` | 环境准备 | 无 | 安装日志 |
| `/videocut:剪口播` | 转录 + AI 审核 + 剪辑 | 视频文件 | 剪辑后视频 |
| `/videocut:字幕` | 生成字幕 | 视频文件 | 带字幕视频 |
| `/videocut:自更新` | 记录偏好 | 用户反馈 | 更新规则文件 |

## 依赖

- Node.js 18+
- FFmpeg
- Python 3.8+
- 火山引擎 API Key

## 视频获取（替代上传）

如果无法直接上传视频文件，可以使用 `fetch_video.sh` 从多种来源下载视频到本地：

```bash
# 1. 直接链接下载
./fetch_video.sh https://example.com/video.mp4

# 2. 从视频平台下载 (YouTube, Bilibili, 抖音等)
./fetch_video.sh https://www.bilibili.com/video/BVxxxxx
./fetch_video.sh https://www.youtube.com/watch?v=xxxxx

# 3. 从云盘下载 (Google Drive, Dropbox)
./fetch_video.sh https://drive.google.com/file/d/xxxxx/view

# 指定输出目录
./fetch_video.sh <URL> ./my_videos
```

也可以手动下载：

```bash
# 使用 wget 直接下载
wget -O ./videos/input.mp4 "<视频直链>"

# 使用 yt-dlp 从平台下载
yt-dlp -o ./videos/input.mp4 "<视频页面链接>"

# 本地视频直接指定路径即可
# 例如: /home/user/videos/my_video.mp4
```

## 来源

https://github.com/Ceeon/videocut-skills
