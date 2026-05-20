# Architecture · 系统设计

## 数据流图

```
                ┌─────────────────────────────────────┐
                │   Claude Code (主对话)              │
                │                                     │
                │   /setup  /study  /mock  /live      │
                │   /debrief  /progress  /recap       │
                └────────────┬────────────────────────┘
                             │
              加载 skill + commands
                             │
                             ▼
        ┌────────────────────────────────────────┐
        │  ~/.claude/skills/interview-coach/     │
        │                                        │
        │  SKILL.md         （主指令）           │
        │  presets/*.yaml   （岗位 preset 源）   │
        │  role.md          ★ 岗位画像 (setup)   │
        │  syllabus.md      ★ 30 天大纲 (setup)  │
        │  question-bank.md ★ 题库 (setup)       │
        │  profile.md       ★ 用户简历画像       │
        │  weak-points.md   ★ 动态薄弱档         │
        │  progress.md      ★ 动态进度档         │
        │  .env             （推送 key，可选）   │
        │  .study-style     （视觉风格 preset）  │
        │  review.html      （累积复习材料）     │
        └────────┬───────────────────────────────┘
                 │
       Edit 增量更新 ★ 文件
                 │
                 ▼
        ┌────────────────────────────────────────┐
        │  ~/.local/bin/  (脚本层)               │
        │                                        │
        │  coach-statusline → Claude Code 状态栏 │
        │  coach-notify     → Server酱 → 微信    │
        │  coach-daily-push → launchd 每日 9 点  │
        │  dict             → macOS 听写         │
        │  prog             → 终端进度查看 CLI   │
        └────────┬───────────────────────────────┘
                 │
                 ▼
        ┌────────────────────────────────────────┐
        │  ~/Library/LaunchAgents/               │
        │  com.coach-daily.plist (每日 9:00)     │
        └────────────────────────────────────────┘
```

## 8 个核心文件的角色

| 文件 | 性质 | 作用 | 谁更新 |
|---|---|---|---|
| `SKILL.md` | 静态 | Agent 主指令：四种模式 + 工作原则 + 流程 | 用户手动改 |
| `presets/*.yaml` | 静态 | 岗位画像模板（雇主 / 能力 / 类别 / 术语 / 题种 / 大纲分组） | 用户手动改 / 贡献 PR |
| `role.md` | 半动态 | 当前所选岗位的画像 + 必考类别 + 行业术语词汇表 | /setup 写一次，可手动改 |
| `syllabus.md` | 半动态 | 30 天大纲（由 role + preset + profile 生成） | /setup 写一次，可手动改 |
| `question-bank.md` | 半动态 | Mock 题库（preset.seeds + 项目原创） | /setup 写一次，可手动改 |
| `profile.md` | 半动态 | 候选人画像 + 项目锚点 `{P1}` ~ `{Pn}` | /setup 写一次，可手动改 |
| `progress.md` | 全动态 | 60+ 考点的状态机 + 学习日志 | Agent 每次 study/mock/debrief 增量改 |
| `weak-points.md` | 全动态 | 薄弱点 + 出现次数 + 最近表现 | Agent debrief / mock 时增量改 |

## /setup 的数据生成链路

```
   用户选 preset (或描述 JD 让 LLM 生成 user-custom-*.yaml)
              │
              ▼
   ┌──────────────────────────────────┐
   │ presets/{preset_id}.yaml          │  ← 静态源
   └──────────┬───────────────────────┘
              │
              │ Edit 渲染（保留章节）
              ▼
   ┌──────────────────────────────────┐
   │ role.md  (岗位画像 + 术语词汇表)  │
   └──────────┬───────────────────────┘
              │
              │ + profile.md（用户项目）
              ▼
   ┌──────────────────────────────────┐
   │ syllabus.md (30 天大纲，每考点    │
   │   可选附 → 对应 {PX})             │
   └──────────┬───────────────────────┘
              │
              ▼
   ┌──────────────────────────────────┐
   │ question-bank.md (preset seeds   │
   │   + 项目原创题 + 行为面)          │
   └──────────────────────────────────┘
              │
              ▼
   ┌──────────────────────────────────┐
   │ progress.md「考点全量列表」      │
   │ 一次性渲染所有 ⬜ DayN-X | 考点  │
   └──────────────────────────────────┘
```

## Agent 调用关系

### Study 模式（最复杂）

```
主对话 Agent
  │
  ├─► 读 progress.md + weak-points.md + role.md → 选考点
  │
  ├─► 派后台子 agent #1 (general-purpose)
  │     └─► 读 frontend-slides skill + profile + role + syllabus
  │         生成学习卡 HTML → 写 $TMPDIR/coach-study-*.html
  │         open 浏览器 / coach-notify 推微信
  │
  ├─► 出速答题 → 调用 ~/.local/bin/dict (Bash)
  │     用户口述 → Agent 判分（按 role.md 术语词汇表打分）
  │
  ├─► 深入讨论 → Edit 增量更新 progress.md
  ├─► 出整合题 → dict 听写 → 判分
  │
  ├─► 收自评 → Edit 工具更新 progress.md（自评 ≤3 同步写 weak-points.md）
  │
  └─► 派后台子 agent #2 (general-purpose)
        └─► 读 progress + weak-points + syllabus + role + profile
            生成累积复习思维导图 → 写 review.html / coach-notify
```

### Live 模式（最快）

```
用户口述问题 (macOS 听写或 dict)
  │
  ▼
主对话 Agent (硬约束 5-8 秒输出)
  │
  ▼
固定模板：题目理解 / 大纲 3 层 / 必带项目 / 易踩坑 / 加分话术
```

不调子 agent，不调 Edit 工具，纯响应模式。

### Debrief 模式

```
用户粘录音转写 / 口述回忆
  │
  ▼
主对话 Agent
  ├─► 抽问题 → 逐题复盘
  ├─► 整体打分 → 薄弱归类到 role.md 的必考类别
  └─► Edit 工具更新 weak-points.md + progress.md
```

## 关键设计原则

1. **静态 vs 动态分离**：`SKILL.md` / `presets/*.yaml` 是静态指令，可以放进 git；`role.md` / `syllabus.md` / `question-bank.md` / `profile.md` / `progress.md` / `weak-points.md` / `.env` / `review.html` 是动态用户数据，进 `.gitignore`。
2. **Preset 是单一信息源**：所有岗位强相关的逻辑（必考类别 / 行业术语 / 题种 / 周分组）都在 preset.yaml 里。换岗位只需要换一个 preset，引擎不动。
3. **Edit 工具增量改**：所有动态档永远用 Edit，不用 Write。避免 LLM 失误覆盖大段历史。
4. **后台子 agent 异步生成**：学习卡 + 复习材料 HTML 生成耗时 60-90 秒，必须异步。子 agent 完成后用 coach-notify 推微信，主对话不阻塞。
5. **听写优先于打字**：所有需要用户输入答案的场景（速答题 / 整合题），主动调 `dict` 触发 macOS 听写。
6. **降级容忍**：`.env` 不存在 → coach-notify 静默退出。`progress.md` 不存在 → statusline 提示跑 /setup。
7. **零依赖前端**：学习卡 / 复习材料用纯 HTML + CSS（无 JS / 无 CDN）。

## 扩展点

- **新岗位 preset**：在 `presets/` 加一个 yaml — 见 docs/presets.md
- **新模式**：在 `SKILL.md` 加「模式 E：...」+ 在 `commands/` 加对应 `.md`
- **新通知渠道**：改 `bin/coach-notify` 的 curl 调用（见 customization.md）
- **新输入源（如 LinkedIn 简历）**：扩展 `commands/setup.md` 步骤 4
