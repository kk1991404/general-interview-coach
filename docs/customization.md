# Customization · 自定义指引

## 改 30 天大纲

编辑 `~/.claude/skills/interview-coach/syllabus.md`。

格式：每行一个考点 `- DayN-序号 | 考点名 | （可选注释）`，按 Week 分组。

改完后，**同步修改** `progress.md` 的「考点全量列表」（保持两者考点编号一致），否则 study 模式推考点时会找不到。

## 加新考点

1. 在 `syllabus.md` 相应 Week 加 `- DayN-序号 | 考点名 |`
2. 在 `progress.md`「考点全量列表」对应 Week 加 `- ⬜ DayN-序号 | 考点名 | 自评 -/5 | Mock -/5 | — |`
3. （可选）在 `question-bank.md` 加 2-3 道针对该考点的 mock 题
4. （可选）在 `role.md` 行业术语词汇表里补充相关术语

## 改岗位画像

编辑 `~/.claude/skills/interview-coach/role.md`：
- 加新术语 → 「行业术语词汇表」表格追加行
- 调必考类别 → 「必考考点类别」改动后**同步**改 syllabus.md 的 Week 分组主题
- 改典型雇主 / 核心能力 → 直接编辑

## 换 preset

如果发现选错了 preset，最简单的方式是重新跑 `/setup`（profile.md / progress.md 等不会被覆盖，role.md / syllabus.md / question-bank.md 会被重新生成）。

## 换学习卡视觉风格

编辑 `~/.claude/skills/interview-coach/.study-style`：

```
PRESET=Dark Botanical
```

可选值见 `~/.claude/skills/frontend-slides-main/STYLE_PRESETS.md`。

## 换通知渠道（不用 Server酱）

`coach-notify` 默认用 Server酱（微信）。替换成其他渠道：

### 改 PushPlus

编辑 `~/.local/bin/coach-notify`，把 curl 部分换成：

```bash
curl -sS -X POST "https://www.pushplus.plus/send" \
  -H "Content-Type: application/json" \
  -d "{\"token\":\"${PUSHPLUS_TOKEN}\",\"title\":\"${title}\",\"content\":\"${desp}\"}"
```

然后 `.env` 改为 `PUSHPLUS_TOKEN=xxx`。

### 改 Telegram Bot

```bash
curl -sS "https://api.telegram.org/bot${TG_BOT_TOKEN}/sendMessage" \
  -d "chat_id=${TG_CHAT_ID}" \
  -d "text=${title}%0A%0A${desp}"
```

`.env` 改为 `TG_BOT_TOKEN=xxx` `TG_CHAT_ID=yyy`。

### 改本地通知（macOS）

```bash
osascript -e "display notification \"${desp}\" with title \"${title}\""
```

完全不依赖网络，但只在本机弹通知。

## 调整 Agent 风格

编辑 `SKILL.md`「你的工作原则」区块。常见调整：
- 想要更温和的 Mock 风格 → 改原则 2、3 让 Agent 允许圆场
- 想要更长的 Live 大纲 → 改模式 C「总长度不超过 250 字」
- 想要不调用听写 → 删掉模式 A 第 4 步的 `dict` 调用

## 不要听写 / 改键

编辑 `~/.local/bin/dict`，或者直接把 SKILL.md 里所有 `~/.local/bin/dict` 替换为空操作。

## 关闭每日推送

```bash
launchctl unload ~/Library/LaunchAgents/com.coach-daily.plist
```

或者删 plist：

```bash
rm ~/Library/LaunchAgents/com.coach-daily.plist
```

## 重置进度

如果想清零重来：

```bash
cp ~/.claude/skills/interview-coach/progress.template.md ~/.claude/skills/interview-coach/progress.md
cp ~/.claude/skills/interview-coach/weak-points.template.md ~/.claude/skills/interview-coach/weak-points.md
```

profile.md / role.md / syllabus.md / question-bank.md 不需要重置（除非简历或岗位变了）。
