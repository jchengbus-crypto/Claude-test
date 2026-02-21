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

## 环境变量配置

在使用前，需设置火山引擎访问凭证。

**Windows (PowerShell)**

```powershell
[System.Environment]::SetEnvironmentVariable("VOLC_ACCESSKEY", "your_access_key", "User")
[System.Environment]::SetEnvironmentVariable("VOLC_SECRETKEY", "your_secret_key", "User")
```

**macOS / Linux**

```bash
export VOLC_ACCESSKEY="your_access_key"
export VOLC_SECRETKEY="your_secret_key"
```

永久生效请将上述命令添加到 `~/.bashrc` 或 `~/.zshrc`。

> 访问凭证可在 [火山引擎控制台](https://console.volcengine.com/iam/keymanage/) 的「访问控制 → 密钥管理」中获取。

## 来源

https://github.com/Ceeon/videocut-skills
