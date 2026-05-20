# Interview Coach

[English](README.md) · **中文**

> 一个跑在 Claude Code 里的私人面试教练 — **支持任意目标岗位**。学习 / Mock / 实战陪面 / 复盘一站式，按你自己的简历项目锚点出题、按目标岗位的行业标准术语纠偏。

## Why

市面上多数面试教练只会泛泛而谈。这个项目针对一个核心痛点：**绝大多数候选人不是不会做，是「做了讲不出行业术语」**。

它支持任意岗位 — 通过读取一个**岗位 preset（yaml）**+ 你的简历，自动生成定制的 30 天大纲 + 30+ 道题库。

- **7 个内置 preset**，开箱即用：`ai-pm`、`algorithm-engineer`、`frontend-swe`、`backend-swe`、`product-design`、`product-operations`、`data-scientist`
- **自定义岗位**：粘 JD 或者 3-5 句话描述目标 — LLM 即时生成新 preset
- **项目锚点出题**：解析你的简历，把每个考点和你的真实项目（`{P1}` … `{Pn}`）对齐
- **资深面试官风格 Mock**：追问 2-4 轮、击穿假大空、不安慰不圆场
- **实战陪面**：副屏开着，面试官提问后口述给 Agent，5-8 秒给结构化大纲
- **复盘 + 薄弱档**：录音转写或口述回忆，自动按你目标岗位的「必考考点类别」归类薄弱点
- **学习卡 slides 风格**：基于 frontend-slides 体系生成可视化学习材料
- **微信推送（可选）**：通过 Server酱 把每日推荐 / 学习卡就绪通知推到微信
- **累积复习思维导图**：一张可书签的 HTML，每次学习结束自动重新渲染

## 和 [ai-pm-interview-coach](https://github.com/) 同架构 — 但**岗位无关**

本项目沿用 AI PM 专属版的引擎：相同的 SKILL.md 四模式（学习 / Mock / 实战陪面 / 复盘）、相同的动态文件机制（`progress.md` / `weak-points.md`）、相同的 launchd / 推送管道。差异在于：**岗位画像、大纲、题库**都来自岗位 preset，所以无论你是前端 SWE 还是数据科学家，体验一致。

## Features

| 模式 | 触发 | 用途 |
|---|---|---|
| 学习模式 | `/study` | 按 30 天大纲推进，每日 2 个考点 + 速答 + 整合 + 自评 |
| Mock 模式 | `/mock` | 资深面试官风格深挖追问 + 单题复盘 + 汇总打分 |
| 实战陪面 | `/live` | 副屏待命，5-8 秒输出大纲帮你应战 |
| 面试复盘 | `/debrief` | 粘录音转写 / 口述回忆 → 逐题复盘 + 写薄弱档 |
| 进度仪表盘 | `/progress` | 总览 + 本周聚焦 + Top 3 薄弱 + 下一步推荐 |
| 累积复习 | `/recap` | 打开累积思维导图 HTML（每次 study 结束自动更新） |

## 内置 Preset

| Preset | 岗位 | 重点方向 |
|---|---|---|
| `ai-pm` | AI 产品经理 (LLM / Agent / MAAS) | 意图 / 上下文 / 记忆 / 工具调用 / 评测 / 对齐 |
| `algorithm-engineer` | 算法 / ML 工程师 (推荐 / 搜广 / 大模型) | 双塔 / DIN / MMoE / KV Cache / LoRA / RLHF / DPO |
| `frontend-swe` | 前端工程师 (React / Vue / 工程化) | 框架原理 / 状态管理 / 性能 / 构建 / 浏览器底层 |
| `backend-swe` | 后端工程师 (分布式 / 数据库 / 微服务) | CAP / 分库分表 / 缓存 / MQ / 共识 / 可观测 |
| `product-design` | 产品设计师 (UX / 交互 / 系统) | 用户研究 / IA / 设计系统 / a11y / 数据驱动 |
| `product-operations` | 产品运营 (用户 / 增长 / 内容 / B 端) | AARRR / Cohort / LTV-CAC / 激活 / NRR |
| `data-scientist` | 数据科学家 (因果 / AB / Uplift) | 假设检验 / DID / PSM / Uplift / 特征工程 |
| `custom` | 其他岗位 | 描述 JD → LLM 即时生成新 preset |

每个 preset 含 ≥ 15 个核心术语 + ≥ 15 道 mock 题种。新建 preset 的规范见 [docs/presets.md](docs/presets.md)。

## Quick Start（3 步）

```bash
# 1. clone
git clone https://github.com/<your-fork>/interview-coach.git
cd interview-coach

# 2. install（拷贝 skill / commands / bin / presets 到 ~/.claude 和 ~/.local/bin）
bash install.sh
# 或先 dry run：
bash install.sh --dry-run

# 3. 在 Claude Code 里跑 /setup 完成首次引导（5 分钟）
```

详细上手见 [docs/quickstart.md](docs/quickstart.md)。

## Dependencies

- **必需**：macOS、[Claude Code](https://claude.com/claude-code)、`jq`、`curl`
- **可选**：[Server酱](https://sct.ftqq.com/)（微信推送）、`sox` + `whisper-cpp`（高质量录音转写）
- **听写**：macOS Sonoma 内置听写（双击 Control 触发）

## 项目结构

```
interview-coach/
├── skill/              # SKILL.md + 6 个模板 (profile/role/syllabus/question-bank/weak-points/progress)
├── presets/            # 7 个内置岗位 yaml + custom.yaml.template
├── commands/           # /setup /study /mock /live /debrief /progress /recap
├── bin/                # coach-notify / coach-daily-push / coach-statusline / dict / prog
├── launchd/            # 每日推送的 launchd plist 模板
├── docs/               # quickstart / customization / architecture / presets
├── install.sh          # 一键安装
└── uninstall.sh        # 卸载（保留你的数据）
```

## 自定义

- 修改 30 天大纲 / 加考点 / 换通知渠道：见 [docs/customization.md](docs/customization.md)
- 写一个新 preset 并贡献回来：见 [docs/presets.md](docs/presets.md)
- 系统架构 + 数据流图：见 [docs/architecture.md](docs/architecture.md)

## License

MIT — 见 [LICENSE](LICENSE)。

## 贡献

欢迎 PR：**新岗位 preset 最受欢迎**、其他推送渠道、Linux 适配、更多考点。
