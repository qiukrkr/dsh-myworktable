#!/bin/bash
# 上游更新检查（只读）：对比已合入基线与我们关心的上游最新 release
set -uo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
BASE="$(cat "$REPO/.upstream-base" 2>/dev/null || echo unknown)"
LATEST=$("$HOME/.local/bin/gh" api repos/Aisland-SJL/dsh-worktable/releases/latest --jq '.tag_name' 2>/dev/null)
echo "baseline=$BASE latest=$LATEST"
if [ -n "$LATEST" ] && [ "$BASE" = "$LATEST" ]; then echo "NO_UPDATE"; else echo "HAS_UPDATE"; fi
