---
description: 渲染面试备战进度仪表盘（本周聚焦 + 全量考点 + 薄弱点）
---

# Interview Coach · 进度仪表盘

读取以下文件并渲染**完整进度仪表盘**：

@$HOME/.claude/skills/interview-coach/progress.md
@$HOME/.claude/skills/interview-coach/weak-points.md

**输出格式**（严格遵循）：

```
## 📚 学习进度仪表盘

### 总览
- 总考点数：X
- ✅ 已掌握：A
- 🔄 学习中：B
- ⚠️ 薄弱：C
- ⬜ 未开始：D
- 完成度：A/X (百分比)
- 距目标面试日：N 天（如果设了目标日）

### 本周聚焦（Day W1-W2）
列出本周 7 天考点的状态（用 progress.md 里的行原样列出）

### Top 3 薄弱点（必须本周拿下）
从 weak-points.md 抽取 Top 3，每个一行：考点 / 出现次数 / 最近薄弱表现

### 下一步推荐
基于"薄弱点优先 > 当前 Day 顺序"给出 1-2 个最该学的考点 + 一句话理由
末尾给一个可立刻执行的指令（/study 或 /mock）
```

**约束**：
- 不要重复罗列全量考点（用户要看全量会跑 `prog all`）
- 总长度 ≤ 600 字
- 不要寒暄
