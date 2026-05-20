#!/usr/bin/env bash
# uninstall.sh — 卸载 Interview Coach
# 保留用户数据（profile.md / progress.md / weak-points.md / role.md / syllabus.md / question-bank.md / review.html），
# 只删 skill 框架文件 + 命令 + 脚本 + launchd plist。

set -u

SKILL_DST="$HOME/.claude/skills/interview-coach"
CMD_DST="$HOME/.claude/commands"
BIN_DST="$HOME/.local/bin"
PLIST_DST="$HOME/Library/LaunchAgents/com.coach-daily.plist"

echo "即将卸载 Interview Coach。"
echo "保留：profile.md / role.md / syllabus.md / question-bank.md / progress.md / weak-points.md / review.html / .env / .study-style"
echo "删除：SKILL.md / presets / commands / bin 脚本 / launchd plist"
echo
read -r -p "继续？(y/N) " ans
case "$ans" in
  y|Y|yes) ;;
  *) echo "已取消"; exit 0 ;;
esac

# 1. 卸载 launchd（如果已 load）
if launchctl list 2>/dev/null | grep -q com.coach-daily; then
  echo "卸载 launchd com.coach-daily ..."
  launchctl unload "$PLIST_DST" 2>/dev/null || true
fi
[ -f "$PLIST_DST" ] && rm -f "$PLIST_DST" && echo "  ✓ 删除 $PLIST_DST"

# 2. 删 skill 框架文件（保留用户数据）
for f in SKILL.md .env.example .study-style.example \
         profile.template.md role.template.md syllabus.template.md \
         question-bank.template.md weak-points.template.md progress.template.md; do
  p="$SKILL_DST/$f"
  [ -f "$p" ] && rm -f "$p" && echo "  ✓ 删除 $p"
done

# 删 presets 目录（用户的 user-custom-*.yaml 自定义保留）
if [ -d "$SKILL_DST/presets" ]; then
  for f in "$SKILL_DST/presets"/*.yaml "$SKILL_DST/presets"/*.yaml.template; do
    [ -e "$f" ] || continue
    base="$(basename "$f")"
    case "$base" in
      user-custom-*.yaml) echo "  · 保留用户自定义 $base" ;;
      *) rm -f "$f" && echo "  ✓ 删除 $f" ;;
    esac
  done
  rmdir "$SKILL_DST/presets" 2>/dev/null || true
fi

# 3. 删 commands
for f in setup.md study.md mock.md live.md debrief.md progress.md recap.md; do
  p="$CMD_DST/$f"
  [ -f "$p" ] && rm -f "$p" && echo "  ✓ 删除 $p"
done

# 4. 删 bin 脚本
for f in coach-notify coach-daily-push coach-statusline dict prog; do
  p="$BIN_DST/$f"
  [ -f "$p" ] && rm -f "$p" && echo "  ✓ 删除 $p"
done

echo
echo "=== 卸载完成 ==="
echo
echo "你的个人数据仍然保留在 $SKILL_DST："
ls -1 "$SKILL_DST" 2>/dev/null | sed 's/^/  /' || echo "  (目录已空)"
echo
echo "如果想彻底清空，自己跑："
echo "  rm -rf $SKILL_DST"
