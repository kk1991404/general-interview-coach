---
description: 首次使用引导 — 5 分钟完成 preset 选择、简历解析、大纲 + 题库生成、推送配置
---

# Interview Coach · 首次引导 Setup

读取以下文件了解系统设计：

@$HOME/.claude/skills/interview-coach/SKILL.md

然后**严格按以下步骤引导用户完成首次配置**。每一步做完后给一句话总结让用户确认，再进下一步。**不要并行，不要跳步**。

---

## 步骤 1 · 欢迎 + 环境检查

输出：
> 欢迎使用 Interview Coach。这是一次性 5 分钟引导，之后所有 study/mock/live 都基于这次配置跑。

用 `Bash` 跑：
```bash
echo "--- 环境检查 ---"
sw_vers 2>/dev/null | grep -E 'ProductName|ProductVersion' || echo "(非 macOS)"
command -v jq && echo "✓ jq" || echo "✗ jq (brew install jq)"
command -v curl && echo "✓ curl" || echo "✗ curl"
command -v open && echo "✓ open" || echo "✗ open (macOS only)"
```

如果缺 jq，提示 `brew install jq` 但不阻断。

提示用户：「macOS 听写权限：稍后 /study 时会自动用 dict 触发听写。如果还没开过听写，可以现在跑 `dict setup` 一次性配置。」

---

## 步骤 2 · 选目标岗位 preset

列出 `~/.claude/skills/interview-coach/presets/` 下所有 yaml：

```bash
ls ~/.claude/skills/interview-coach/presets/*.yaml 2>/dev/null
```

针对每个 yaml，**简短**输出 `id` + `name` + `description` 一行，让用户选：

> 选你的目标岗位 preset：
> 1. **ai-pm** — AI Product Manager (LLM / Agent / MAAS)
> 2. **frontend-swe** — Frontend SWE (React / Vue / 工程化)
> 3. **backend-swe** — Backend SWE (分布式 / 数据库 / 微服务)
> 4. **product-design** — Product Designer (UX / Interaction / 系统)
> 5. **data-scientist** — Data Scientist (因果 / AB / Uplift)
> 6. **自定义** — 我描述一个目标岗位，你帮我生成新 preset

**用户选 1-5**：记下 preset_id，跳到步骤 3。

**用户选「自定义」**：
- a) 问用户："粘一段 JD 文本，或者用 3-5 句话讲清楚你的目标岗位（岗位名、雇主类型、核心能力、考点方向、JD 关键句）。"
- b) 用户给完后，**用 Edit 工具基于** `~/.claude/skills/interview-coach/presets/custom.yaml.template` 生成新 preset：
  - 文件名：`presets/user-custom-$(date +%Y-%m-%d).yaml`
  - 填满 11 个字段（id / name / description / typical_employers ≥3 / core_capabilities ≥3 / topic_categories ≥5 / terminology_glossary ≥15 / mock_question_seeds ≥15 / default_weekly_plan W1-W4）
  - 写完展示摘要给用户："已生成 user-custom-XXX.yaml，X 个术语 / Y 道 mock 题。哪里要改？回 ok 通过。"
- c) 用户 ok 之后把这个 yaml 作为 preset_id 继续。

---

## 步骤 3 · 目标面试日期（可选）

问：
> 有目标面试日吗？格式 YYYY-MM-DD。不知道就回 skip。

记下日期或 skip，待会儿写进 progress.md 的「目标面试日」字段。

---

## 步骤 4 · 简历输入

问：
> 怎么给我你的简历？
> A. 直接粘贴简历文本到对话（推荐 · 最快）
> B. 我把 PDF 放到 `~/.claude/skills/interview-coach/uploads/resume.pdf`，你用 PDF skill 解析

**选 A**：用户粘贴 → 直接进步骤 5。
**选 B**：让用户先放文件，然后用 `anthropic-skills:pdf` skill 读取。读不到提示用户检查路径。

---

## 步骤 5 · 简历解析 → 写 profile.md

基于简历内容，**用 Edit 工具更新** `~/.claude/skills/interview-coach/profile.md`（已由 install.sh 从 profile.template.md 拷贝过去）：

1. 填「基本信息」（姓名 / 年限 / 当前定位 / 教育 / 英文 / 认证）
2. 「求职方向」写所选 preset 的 name
3. 「项目关键词索引」：从简历提取 3-6 个项目，**自动编号** `{P1}`/`{P2}`...（最相关的标 ⭐ 核心项目）
   - 每个项目：公司 · 项目名 · 时间段 · 团队规模（可省） · 3-5 个关键动作 + 量化结果
   - **强制保留所有数字**（GMV / ROI / +X% / 人数等 — 这些是面试硬通货）
4. 「技能清单」：从简历提技能 + 标熟练度 / 多久没用
5. 「已识别的面试软肋」：基于简历推断（如：术语映射差 / 某方向已生疏 / 缺数据 等）
6. 「候选人独有优势」：基于简历推断 2-3 条稀缺组合

写完后展示一份摘要给用户：「{P1}=X / {P2}=Y / ... 软肋 N 条 / 优势 M 条 — 哪里要修改？回 ok 通过 / 直接说改什么」

---

## 步骤 6 · 项目锚定

问：
> 上面 N 个项目，哪 3-4 个作为 Mock 主力？（这些项目会在每道题里被反复用，建议选最相关 + 数据最硬 + 故事最完整的）

用户选完，**用 Edit 工具**在 profile.md「重点锚定项目」区块写入选中的编号。

---

## 步骤 7 · 渲染 role.md + 生成 syllabus.md + question-bank.md（核心步骤）

这一步把 preset yaml 渲染成可读的 markdown 三件套。

### 7.1 渲染 role.md
**用 Edit 工具**基于 `~/.claude/skills/interview-coach/presets/{preset_id}.yaml` 和 `role.template.md` 渲染：

- 目标岗位 = preset.name
- 资历级别 / 细分方向：基于用户简历推断
- 典型雇主 = preset.typical_employers
- JD 摘要 = preset.description（如有用户提供的 JD 文本则优先用）
- 核心能力画像 = preset.core_capabilities
- 必考考点类别 = preset.topic_categories
- 行业术语词汇表 = preset.terminology_glossary 解析成表格（每行三件套）
- 高频追问套路 / 红线：由 LLM 基于 preset 推断生成

### 7.2 生成 syllabus.md
**用 Edit 工具**基于 preset + 用户 profile.md 生成 30 天大纲：

- Week 分组按 preset.default_weekly_plan
- 每个 Week 下面展开 12-18 个考点（每天 1-2 个 × 7 天）
- 考点必须在 preset.topic_categories 之内，不要超纲
- **必带 mapping**：在每个考点行末尾，**只要候选人 P1-Pn 项目中有对应实操**，附注 `· 对应 {PX}: 一句话动作`；候选人没做过的考点不要硬贴
- 考点编号格式 `DayN-序号`（如 Day1-1）
- 总数控制 50-70

### 7.3 生成 question-bank.md
**用 Edit 工具**基于 preset.mock_question_seeds + 用户项目生成题库：

- 至少 30 道题
- 第一组：preset 自带 seeds 按必考考点类别分组
- 第二组：**项目原创题** — 拿用户 P1-Pn 设场景出 5-8 道（如"你在 {P2} 提到提升 30%，对照组怎么设计？基线怎么测的？"）
- 第三组：行为面 / 价值观 5 道

### 7.4 同步 progress.md 考点列表
**用 Edit 工具**把 syllabus.md 的考点全量列表渲染到 progress.md「考点全量列表」区块（每个考点一行 `- ⬜ DayN-序号 | 考点名 | 自评 -/5 | Mock -/5 | — |`，Week 标题保持一致）。

写完后输出："已生成 role.md（X 个术语 / Y 个类别）/ syllabus.md（Z 个考点）/ question-bank.md（W 道题）。回 ok 通过 / 说改什么。"

---

## 步骤 8 · Server酱配置（可选）

问：
> 要开微信推送吗？（学习卡就绪 / 每日推荐会推到你微信）
> - 有 Server酱 SendKey → 直接贴过来
> - 还没有 → 去 https://sct.ftqq.com/ 用微信扫码注册，复制 SendKey 回来
> - 不要 → 回 skip（之后随时可以加，跑脚本会自动降级）

如果给了 key：用 `Write` 写到 `~/.claude/skills/interview-coach/.env`：
```
SCT_SENDKEY=<用户给的 key>
```

跑一次测试推送：
```bash
~/.local/bin/coach-notify "🎉 配置成功" "面试教练已就绪，明天 9 点开始每日推送"
```

如果跳过：明确告诉用户「推送已跳过 — coach-notify 检测不到 .env 会静默退出，不影响其他功能」。

---

## 步骤 9 · 学习卡视觉风格

问：
> 选一个学习卡视觉风格（之后所有 /study 生成的卡片都用它，可以随时改）：
> 1. Notebook Tabs（笔记本式 / 浅色 / 适合长时阅读 · 推荐）
> 2. Paper & Ink（极简纸感 / 浅色）
> 3. Dark Botanical（深色高级 / 适合晚上）
> 4. Swiss Modern（瑞士风 / 信息密度高）
> 5. Bold Signal（深色大字 / 戏剧感强）

用 `Write` 写到 `~/.claude/skills/interview-coach/.study-style`：
```
PRESET=<用户选的名字>
```

---

## 步骤 10 · 初始化 progress.md「当前焦点」

**用 Edit 工具**把 progress.md「当前焦点」区块刷新：

- 「目标面试日」字段填步骤 3 的日期（或保留"未设定"）
- 「今日」=「Day 1（即将开始）」
- 「今日考点」= syllabus.md Week 1 的前 1-2 个考点
- 「最近自评」= —

---

## 步骤 11 · 启动每日推送（可选）

如果用户配了 Server酱（步骤 8 没 skip），提示：
> 想开每天 9 点的微信推送吗？跑这条：
> ```bash
> launchctl load ~/Library/LaunchAgents/com.coach-daily.plist
> ```
> 验证：`launchctl list | grep coach-daily`
> 关掉：`launchctl unload ~/Library/LaunchAgents/com.coach-daily.plist`

install.sh 已经把 plist 放好了（替换过 `{{HOME}}`），用户自己决定是否 load。

---

## 步骤 12 · 完成

输出：
> ✅ 配置完成。从今天开始：
> - 跑 `/study` 开始第一天学习
> - 跑 `/mock` 直接进 Mock 面试
> - 跑 `/progress` 看进度仪表盘
> - 面试当天跑 `/live`，面试结束跑 `/debrief`
>
> 状态栏会显示「今日进度 + 当前考点 + 自评 + 薄弱数」，不需要刷 progress 文件。

---

## 注意事项（你这个 agent 必读）

- **每一步做完都要让用户确认**，再进下一步。不要一口气全跑完。
- **profile.md / role.md / syllabus.md / question-bank.md 是用户专属**，写入前要先展示摘要让用户校对。
- **不要往 .env 里写假的 SCT_SENDKEY**。用户跳过就是跳过。
- 12 步不能跳。如果用户中途想退出，告诉他「下次跑 /setup 会从头开始 — 但已写入的文件你用 Edit 不是 Write，所以保留」。
- 「自定义」preset 生成的 yaml 必须含 ≥15 术语 + ≥15 道题，少了就让 LLM 补足。
