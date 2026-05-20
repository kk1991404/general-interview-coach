# Quick Start · 5 分钟上手

## 安装

```bash
git clone https://github.com/<your-fork>/interview-coach.git
cd interview-coach
bash install.sh
```

可以先跑 `bash install.sh --dry-run` 看看会写哪些文件。

## 首次引导

在 Claude Code 输入框跑：

```
/setup
```

引导会问你 12 个小问题，5 分钟内完成：
1. 环境检查（jq / curl）
2. **选目标岗位 preset**（7 个内置 + 自定义）
3. 目标面试日（可选）
4. 简历输入（粘贴文本 或 PDF）
5. 简历解析 → 项目编号 `{P1}` ~ `{Pn}` 自动生成
6. 锚定 3-4 个 Mock 主力项目
7. **生成 role.md / syllabus.md / question-bank.md**（基于 preset + 简历）
8. Server酱 SendKey（可选，用于微信推送）
9. 学习卡视觉风格（5 个 preset 选 1）
10. progress.md 个性化
11. 启动每日推送（可选）
12. 完成

## 每天怎么用

### 学习日（推荐每天 30-60 分钟）

```
/study
```

Agent 会：
1. 展示本周聚焦 + 推荐今日 1-2 个考点
2. 异步生成学习卡（slides 风格），微信通知你
3. 看完一个考点 → 出 1 道速答题，自动触发听写口述
4. 判分（命中 role.md 词汇表的关键术语 + 项目锚点 → ✅）
5. 进入「深入讨论」模式（允许你跳出大纲深挖）
6. 所有考点学完 → 1 道整合题
7. 自评 1-5 分 → 写入 progress.md
8. 累积复习材料自动重新生成（思维导图 HTML）

### Mock 日（每周 2-3 次）

```
/mock
```

资深面试官风格：3-5 道题（从 question-bank.md + 薄弱权重选），每道追问 2-4 轮，单题复盘 + 汇总打分。

### 面试当天

副屏 / 第二台设备开 Claude Code，跑：

```
/live
```

面试官提问后，你用 macOS 听写（双击 Control）或 `dict` CLI 把问题快速口述，5-8 秒内拿到结构化大纲。

### 面试结束当天

```
/debrief
```

粘录音转写稿，或口述回忆。Agent 逐题复盘 + 自动写薄弱档 + 给针对性补习清单。

## 查看进度

```
/progress       # Claude Code 里渲染仪表盘
prog brief      # 终端一行简略（同 statusline）
prog today      # 今日详细
prog week       # 本周考点
prog all        # 全量考点
prog weak       # 薄弱点 Top
```

## 打开累积复习材料

```
/recap
```

打开 `~/.claude/skills/interview-coach/review.html`（每次 /study 结束自动更新的思维导图）。
