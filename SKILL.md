---
name: videocut
description: 视频剪辑 Agent，专为口播视频设计。支持以下子命令：安装（环境准备）、剪口播（转录+AI审核+剪辑）、字幕（生成字幕）、自更新（记录偏好）。Use this skill for video cutting, subtitle generation, and environment setup for the videocut workflow.
---

# Videocut Skill — 视频剪辑 Agent

根据用户调用的子命令执行对应操作。

## 子命令路由

- `安装` → 执行环境检查与依赖安装（见下方「安装流程」）
- `剪口播` → 转录 + AI 审核 + 自动剪辑（需先完成安装）
- `字幕` → 为视频生成嵌入字幕（需先完成安装）
- `自更新` → 根据用户反馈更新剪辑规则

## 安装流程

当用户调用 `/videocut:安装` 时，执行以下步骤：

### 1. 创建 Todo 列表

为以下任务创建 todo 列表并逐一执行：
- 检查 Node.js（需要 18+）
- 检查 Python（需要 3.8+）
- 检查 FFmpeg
- 检查 / 配置火山引擎 API Key
- 安装缺失依赖
- 输出安装报告

### 2. 检查 Node.js

```bash
node --version
```

若版本低于 18 或未安装，提示用户安装。推荐使用 [nvm](https://github.com/nvm-sh/nvm)：

```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
nvm install 18
nvm use 18
```

### 3. 检查 Python

```bash
python3 --version
```

若版本低于 3.8 或未安装，提示用户通过系统包管理器安装（`apt install python3`、`brew install python3` 等）。

### 4. 检查并安装 FFmpeg

```bash
ffmpeg -version
```

若未安装，根据操作系统选择安装方式：

**Linux (apt):**
```bash
apt-get update && apt-get install -y ffmpeg
```

**macOS (brew):**
```bash
brew install ffmpeg
```

**Windows:**
提示用户从 https://ffmpeg.org/download.html 下载并添加到 PATH。

### 5. 检查火山引擎 API Key

检查环境变量 `VOLC_ACCESSKEY` 和 `VOLC_SECRETKEY` 是否已设置：

```bash
echo "VOLC_ACCESSKEY: ${VOLC_ACCESSKEY:-(未设置)}"
echo "VOLC_SECRETKEY: ${VOLC_SECRETKEY:-(未设置)}"
```

若未设置，指导用户：
1. 访问 https://console.volcengine.com/ 注册账号
2. 在控制台获取 AccessKey 和 SecretKey
3. 将以下内容添加到 `~/.bashrc` 或 `~/.zshrc`：
   ```bash
   export VOLC_ACCESSKEY="your_access_key"
   export VOLC_SECRETKEY="your_secret_key"
   ```
4. 执行 `source ~/.bashrc`（或重启终端）

### 6. 安装 Python 依赖

若项目目录下存在 `requirements.txt`：

```bash
pip3 install -r requirements.txt
```

### 7. 输出安装报告

以表格形式汇报各依赖的检查结果，格式如下：

```
环境检查报告
============
✅ Node.js  v22.22.0  (>= 18 ✓)
✅ Python   3.11.14   (>= 3.8 ✓)
✅ FFmpeg   已安装
⚠️  火山引擎 API Key  未配置（需手动设置）
```

## 注意事项

- 安装脚本幂等：多次运行不会破坏已有环境
- 所有 shell 命令执行前先确认操作系统类型
- 若某依赖无法自动安装，给出清晰的手动安装指引
