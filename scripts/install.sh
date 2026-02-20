#!/bin/bash
# videocut 环境安装脚本
# 用法: bash scripts/install.sh

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ok()   { echo -e "${GREEN}✅ $*${NC}"; }
warn() { echo -e "${YELLOW}⚠️  $*${NC}"; }
err()  { echo -e "${RED}❌ $*${NC}"; }

echo "============================================"
echo "  videocut 环境检查 & 安装"
echo "============================================"
echo ""

# ---------- Node.js ----------
echo ">>> 检查 Node.js ..."
if command -v node &>/dev/null; then
    NODE_VER=$(node --version | sed 's/v//')
    NODE_MAJOR=$(echo "$NODE_VER" | cut -d. -f1)
    if [ "$NODE_MAJOR" -ge 18 ]; then
        ok "Node.js v${NODE_VER} (>= 18 ✓)"
    else
        err "Node.js v${NODE_VER} 版本过低，需要 18+"
        echo "    请使用 nvm 升级："
        echo "      curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash"
        echo "      nvm install 18 && nvm use 18"
    fi
else
    err "未找到 Node.js，请安装 Node.js 18+"
    echo "    推荐: https://github.com/nvm-sh/nvm"
fi

echo ""

# ---------- Python ----------
echo ">>> 检查 Python ..."
if command -v python3 &>/dev/null; then
    PY_VER=$(python3 --version 2>&1 | awk '{print $2}')
    PY_MAJOR=$(echo "$PY_VER" | cut -d. -f1)
    PY_MINOR=$(echo "$PY_VER" | cut -d. -f2)
    if [ "$PY_MAJOR" -ge 3 ] && [ "$PY_MINOR" -ge 8 ]; then
        ok "Python ${PY_VER} (>= 3.8 ✓)"
    else
        err "Python ${PY_VER} 版本过低，需要 3.8+"
        echo "    请升级 Python: https://www.python.org/downloads/"
    fi
else
    err "未找到 Python 3，请安装 Python 3.8+"
fi

echo ""

# ---------- FFmpeg ----------
echo ">>> 检查 FFmpeg ..."
if command -v ffmpeg &>/dev/null; then
    FFMPEG_VER=$(ffmpeg -version 2>&1 | head -1 | awk '{print $3}')
    ok "FFmpeg ${FFMPEG_VER}"
else
    warn "未找到 FFmpeg，尝试自动安装..."
    OS="$(uname -s)"
    case "$OS" in
        Linux*)
            if command -v apt-get &>/dev/null; then
                echo "    使用 apt-get 安装 FFmpeg ..."
                apt-get update -qq && apt-get install -y ffmpeg
                ok "FFmpeg 安装完成"
            elif command -v yum &>/dev/null; then
                echo "    使用 yum 安装 FFmpeg ..."
                yum install -y ffmpeg
                ok "FFmpeg 安装完成"
            else
                err "无法自动安装 FFmpeg，请手动安装: https://ffmpeg.org/download.html"
            fi
            ;;
        Darwin*)
            if command -v brew &>/dev/null; then
                echo "    使用 Homebrew 安装 FFmpeg ..."
                brew install ffmpeg
                ok "FFmpeg 安装完成"
            else
                err "请先安装 Homebrew (https://brew.sh)，再运行: brew install ffmpeg"
            fi
            ;;
        *)
            err "未知系统 $OS，请手动安装 FFmpeg: https://ffmpeg.org/download.html"
            ;;
    esac
fi

echo ""

# ---------- 火山引擎 API Key ----------
echo ">>> 检查火山引擎 API Key ..."
VOLC_OK=true
if [ -z "${VOLC_ACCESSKEY:-}" ]; then
    warn "VOLC_ACCESSKEY 未设置"
    VOLC_OK=false
fi
if [ -z "${VOLC_SECRETKEY:-}" ]; then
    warn "VOLC_SECRETKEY 未设置"
    VOLC_OK=false
fi

if [ "$VOLC_OK" = true ]; then
    ok "火山引擎 API Key 已配置"
else
    echo ""
    echo "    请按以下步骤配置火山引擎 API Key："
    echo "    1. 访问 https://console.volcengine.com/ 注册/登录"
    echo "    2. 在「访问控制 > 访问密钥」获取 AccessKey 和 SecretKey"
    echo "    3. 将以下内容添加到 ~/.bashrc 或 ~/.zshrc："
    echo ""
    echo '       export VOLC_ACCESSKEY="your_access_key"'
    echo '       export VOLC_SECRETKEY="your_secret_key"'
    echo ""
    echo "    4. 执行: source ~/.bashrc  （或重启终端）"
fi

echo ""

# ---------- Python 依赖 ----------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
if [ -f "$REPO_ROOT/requirements.txt" ]; then
    echo ">>> 安装 Python 依赖 ..."
    pip3 install -r "$REPO_ROOT/requirements.txt" --quiet
    ok "Python 依赖安装完成"
fi

echo ""
echo "============================================"
echo "  安装检查完成"
echo "============================================"
