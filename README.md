# Videocut Skills for Claude Code

> 用 Claude Code Skills 构建的视频剪辑 Agent，专为口播视频设计

## 安装

```bash
# 克隆到 Claude Code skills 目录
git clone https://github.com/Ceeon/videocut-skills.git ~/.claude/skills/videocut

# 配置 API Key
cd ~/.claude/skills/videocut
cp .env.example .env
# 编辑 .env，填入火山引擎 API Key
# VOLCENGINE_API_KEY=your_api_key_here
```

### 获取火山引擎 API Key

1. 注册账号：https://console.volcengine.com/
2. 开通语音识别服务
3. 获取 API Key 填入 `.env` 文件

### 安装环境依赖

配置好 API Key 后，在 Claude Code 中运行：

```
/videocut:安装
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

## 来源

https://github.com/Ceeon/videocut-skills
