# Presets · 如何写一个新岗位 preset

每个 preset 是一份 yaml，描述一个目标岗位的画像。/setup 时用户选择哪个 preset，系统会基于它生成 `role.md` / `syllabus.md` / `question-bank.md`。

## 文件位置

- 仓库源：`presets/*.yaml`
- 安装后：`~/.claude/skills/interview-coach/presets/*.yaml`
- 用户自定义（/setup 生成）：`presets/user-custom-YYYY-MM-DD.yaml`

## 字段规范

复制 `presets/custom.yaml.template` 作为起点。所有字段说明都在模板的 inline 注释里。下面是关键约束：

| 字段 | 必填 | 数量约束 | 说明 |
|---|---|---|---|
| `id` | ✱ | — | 小写连字符（`frontend-swe`），将作为文件名 |
| `name` | ✱ | — | 完整岗位名 + 方向限定（"Senior ML Engineer (LLM Infra)"） |
| `description` | ✱ | ≤ 80 字 | 一段话讲清岗位画像，会进 role.md 顶部 |
| `typical_employers` | ✱ | ≥ 3 | 典型雇主 |
| `core_capabilities` | ✱ | ≥ 3 | 面试官最看重的能力，会影响 Mock 评分维度 |
| `topic_categories` | ✱ | ≥ 5 | 知识树一级分支 + syllabus.md Week 分组依据 |
| `terminology_glossary` | ✱ | **≥ 15** | study 模式术语卡的命中目标，是 preset 的核心 |
| `mock_question_seeds` | ✱ | **≥ 15** | Mock 模式起手题库 |
| `default_weekly_plan` | ✱ | W1-W4 4 个 | 4 周分组主题，从最基础到综合行为面 |

## 术语词汇表的写法

格式建议：`中文 / 英文 / 缩写：定义 — 触发：什么场景`

**反例（不要这么写）**：
- `RAG` （只有名字，没有定义和触发条件）
- `检索增强生成` （没有英文 / 缩写）

**正例**：
- `RAG / Retrieval-Augmented Generation：检索 + 生成 — 触发：知识时效 / 私有数据 / 引用要求`

为什么严格？因为这个词汇表是学习卡「术语三件套」的唯一信息源，写得糙学习卡也糙。

## Mock 题种的写法

模拟真实面试官的口吻，不要写成"请描述..."这种学术腔。

**反例**：
- `请描述 React Fiber 的工作原理`

**正例**：
- `给我讲一下 React 的 Fiber 是什么，它解决了什么问题？concurrent mode 是怎么工作的？`
- `你做过的最严重的一次性能优化，瓶颈在哪？你怎么定位？最后落地哪些方案？`

收尾留 3-5 道行为面 / 价值观题（"为什么从过去方向转 XXX"、"最近一次失败的项目"）。

## default_weekly_plan 的写法

4 周的主题分组，建议：
- **W1**：基础原理（最高频考点）
- **W2**：核心方法论 / 系统设计
- **W3**：进阶 + 工程权衡
- **W4**：综合 + 行为面

每周覆盖的话题数控制在 12-18 个，对应 syllabus.md 每周展开后的考点数（每天 1-2 个 × 7 天）。

## 验证你的 preset

写完后用 `bash install.sh --dry-run` 看看会被拷贝到位。然后实际跑：

```bash
bash install.sh
# 在 Claude Code 里
/setup
# 选你新加的 preset
```

观察生成的 `~/.claude/skills/interview-coach/role.md` / `syllabus.md` / `question-bank.md`，看看：
- role.md 的「行业术语词汇表」是不是把你 15 个术语都进了表
- syllabus.md 是不是覆盖到了你定义的 5+ 个 topic_categories
- question-bank.md 是不是用了你 15 道 seed + 衍生出项目原创题

## 贡献到主仓

如果你认为某个岗位是普遍需要的（如 `mobile-ios` / `devops` / `gtm-pm` / `ml-engineer`），欢迎 PR：

1. fork 仓库
2. 在 `presets/` 加你的 yaml（至少 15 术语 + 15 题）
3. 在 `README.md` 的「内置 Preset」表格里加一行
4. 提 PR

PR 标题建议：`feat(preset): add <role-id> for <one-sentence-summary>`
