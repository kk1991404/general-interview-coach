---
description: 打开累积复习材料（思维导图 + 已学考点 + 薄弱点）
---

# Interview Coach · 复习材料

执行：

```bash
if [ -f "$HOME/.claude/skills/interview-coach/review.html" ]; then
  open "$HOME/.claude/skills/interview-coach/review.html"
  echo "✅ 已打开复习材料"
else
  echo "⚠️ 还没生成过复习材料。先跑 /study 学一轮，结束时会自动生成。"
fi
```

只跑上面这段 bash，**不要做其他事**，不要解释。
