#!/bin/bash
# 上游更新检查（只读）：对比已合入基线 vs 上游最新 tag（tag 比 release 更全，发布前也可能打 tag）
set -uo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
BASE="$(cat "$REPO/.upstream-base" 2>/dev/null || echo unknown)"
GH="$HOME/.local/bin/gh"
TAG=$("$GH" api repos/Aisland-SJL/dsh-worktable/tags --jq '.[0].name' 2>/dev/null)
REL=$("$GH" api repos/Aisland-SJL/dsh-worktable/releases/latest --jq '.tag_name' 2>/dev/null)
echo "baseline=$BASE latest_tag=$TAG latest_release=$REL"
if [ -n "$TAG" ] && [ "$BASE" = "$TAG" ]; then echo "NO_UPDATE"; else echo "HAS_UPDATE"; fi
