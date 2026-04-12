#!/bin/bash
#
# SessionStart hook for videocut-skills repo.
#
# Installs the system-level dependencies listed in README.md so that Claude
# Code sessions (on the web) can run the videocut skills end-to-end:
#   - git
#   - Node.js 18+
#   - Python 3.8+
#   - FFmpeg
#
# The hook is idempotent and safe to re-run. It runs synchronously so the
# session only starts after dependencies are ready.

set -euo pipefail

# Only run in remote (Claude Code on the web) environments. On a developer
# laptop we don't want to touch system packages.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  echo "[session-start] Not a remote session, skipping dependency install."
  exit 0
fi

echo "[session-start] Setting up videocut-skills environment..."

# --- git -------------------------------------------------------------------
if ! command -v git >/dev/null 2>&1; then
  echo "[session-start] Installing git..."
  apt-get update -y
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends git
fi
echo "[session-start] git: $(git --version)"

# --- ffmpeg ----------------------------------------------------------------
if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "[session-start] Installing ffmpeg..."
  apt-get update -y
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ffmpeg
fi
echo "[session-start] ffmpeg: $(ffmpeg -version 2>&1 | head -1)"

# --- Node.js ---------------------------------------------------------------
if ! command -v node >/dev/null 2>&1; then
  echo "[session-start] ERROR: Node.js not found. Please use an image with Node 18+."
  exit 1
fi
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
if [ "$NODE_MAJOR" -lt 18 ]; then
  echo "[session-start] ERROR: Node.js >= 18 required, found $(node --version)."
  exit 1
fi
echo "[session-start] node: $(node --version)"

# --- Python ----------------------------------------------------------------
if ! command -v python3 >/dev/null 2>&1; then
  echo "[session-start] Installing python3..."
  apt-get update -y
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends python3 python3-pip
fi
echo "[session-start] python: $(python3 --version)"

# --- Project-level deps ----------------------------------------------------
# Install whichever manifest the repo grows into. This keeps the hook useful
# as the videocut skill code is added alongside the README.
cd "${CLAUDE_PROJECT_DIR:-$(pwd)}"

if [ -f package-lock.json ] || [ -f package.json ]; then
  echo "[session-start] Installing npm dependencies..."
  npm install --no-audit --no-fund
fi

if [ -f requirements.txt ]; then
  echo "[session-start] Installing pip dependencies..."
  pip3 install --no-input -r requirements.txt
fi

if [ -f pyproject.toml ] && command -v poetry >/dev/null 2>&1; then
  echo "[session-start] Installing poetry dependencies..."
  poetry install --no-interaction
fi

echo "[session-start] Done."
