#!/usr/bin/env bash
# install.sh — 一键把 Interview Coach 安装到 ~/.claude 和 ~/.local/bin
# 用法：
#   bash install.sh             正常安装
#   bash install.sh --dry-run   只打印会做什么，不执行

set -euo pipefail

DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then
  DRY_RUN=1
  echo "=== DRY RUN — 不会真正写入任何文件 ==="
fi

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

SKILL_DST="$HOME/.claude/skills/interview-coach"
PRESET_DST="$SKILL_DST/presets"
CMD_DST="$HOME/.claude/commands"
BIN_DST="$HOME/.local/bin"
LAUNCHD_DST="$HOME/Library/LaunchAgents"

run() {
  if [ "$DRY_RUN" = "1" ]; then
    echo "  [dry] $*"
  else
    eval "$@"
  fi
}

echo "--- 1. 依赖检查 ---"
for tool in jq curl; do
  if command -v "$tool" >/dev/null 2>&1; then
    echo "  ✓ $tool"
  else
    echo "  ⚠ $tool 缺失（推送/解析会受影响，建议 brew install $tool）"
  fi
done

if [ "$(uname -s)" != "Darwin" ]; then
  echo "  ⚠ 非 macOS — 听写 / launchd / open 等功能不可用，仍可继续装核心 skill"
fi

echo
echo "--- 2. 创建目标目录 ---"
for d in "$SKILL_DST" "$PRESET_DST" "$CMD_DST" "$BIN_DST" "$LAUNCHD_DST"; do
  echo "  $d"
  run "mkdir -p \"$d\""
done

echo
echo "--- 3. 拷贝 skill/ → $SKILL_DST ---"
# 拷贝普通文件
for f in SKILL.md .env.example .study-style.example; do
  src="$REPO_DIR/skill/$f"
  dst="$SKILL_DST/$f"
  echo "  $f"
  run "cp \"$src\" \"$dst\""
done

# .template.md → 去掉 .template 后缀（但只在目标不存在时拷贝，保护用户已有数据）
for f in profile role syllabus question-bank weak-points progress; do
  src="$REPO_DIR/skill/${f}.template.md"
  dst="$SKILL_DST/${f}.md"
  if [ -e "$dst" ] && [ "$DRY_RUN" = "0" ]; then
    echo "  ${f}.md 已存在，保留（你的真实数据不会被覆盖）"
  else
    echo "  ${f}.template.md → ${f}.md"
    run "cp \"$src\" \"$dst\""
  fi
done

# 也保留 template 副本，方便用户日后参照 / 重置
for f in profile role syllabus question-bank weak-points progress; do
  src="$REPO_DIR/skill/${f}.template.md"
  dst="$SKILL_DST/${f}.template.md"
  run "cp \"$src\" \"$dst\""
done

echo
echo "--- 4. 拷贝 presets/ → $PRESET_DST ---"
for src in "$REPO_DIR"/presets/*.yaml "$REPO_DIR"/presets/*.yaml.template; do
  [ -e "$src" ] || continue
  base="$(basename "$src")"
  dst="$PRESET_DST/$base"
  echo "  $base"
  run "cp \"$src\" \"$dst\""
done

echo
echo "--- 5. 拷贝 commands/ → $CMD_DST ---"
for f in setup.md study.md mock.md live.md debrief.md progress.md recap.md; do
  src="$REPO_DIR/commands/$f"
  dst="$CMD_DST/$f"
  echo "  $f"
  run "cp \"$src\" \"$dst\""
done

echo
echo "--- 6. 拷贝 bin/ → $BIN_DST 并 chmod +x ---"
for f in coach-notify coach-daily-push coach-statusline dict prog; do
  src="$REPO_DIR/bin/$f"
  dst="$BIN_DST/$f"
  echo "  $f"
  run "cp \"$src\" \"$dst\""
  run "chmod +x \"$dst\""
done

echo
echo "--- 7. launchd plist 模板 → $LAUNCHD_DST/com.coach-daily.plist ---"
PLIST_SRC="$REPO_DIR/launchd/com.coach-daily.plist.template"
PLIST_DST="$LAUNCHD_DST/com.coach-daily.plist"
echo "  替换 {{HOME}} = $HOME"
if [ "$DRY_RUN" = "1" ]; then
  echo "  [dry] sed 's|{{HOME}}|$HOME|g' $PLIST_SRC > $PLIST_DST"
else
  sed "s|{{HOME}}|$HOME|g" "$PLIST_SRC" > "$PLIST_DST"
fi

echo
echo "=== ✅ 安装完成 ==="
echo
echo "下一步："
echo "  1. 打开 Claude Code，跑 /setup 完成首次引导（5 分钟）"
echo "  2. 引导里选 preset（ai-pm / algorithm-engineer / frontend-swe / backend-swe / product-design / product-operations / data-scientist / 自定义）"
echo "  3. 引导结束后，跑 /study 开始第一天学习"
echo
echo "想开每日 9 点的微信推送？跑："
echo "  launchctl load $PLIST_DST"
echo
echo "想用状态栏？编辑 ~/.claude/settings.json 加："
echo '  "statusLine": { "type": "command", "command": "~/.local/bin/coach-statusline" }'
