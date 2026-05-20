# Interview Coach

**English** · [中文](README.zh-CN.md)

> A personal interview coach that runs inside Claude Code — **for any target role**. Study, mock, live-assist, and debrief in one place. Questions anchored to your real resume projects, feedback aligned with the industry-standard terminology of *your* target role.

## Why

Most interview prep tools give generic advice. This project is purpose-built around a single insight: every candidate's weakness is the same — *they've done the work but can't translate it into the interviewer's vocabulary*.

It targets **any role** by reading a **role preset** (yaml) plus your resume, then generating a custom 30-day syllabus and a 30+ question bank grounded in both. No more "generic interview tips."

- **7 built-in presets**, ready out of the box: `ai-pm`, `algorithm-engineer`, `frontend-swe`, `backend-swe`, `product-design`, `product-operations`, `data-scientist`
- **Custom role**: paste a JD or describe your target in 3-5 sentences — the LLM generates a new preset on the fly
- **Project-anchored questions**: parses your resume so every concept ties back to a real project you've shipped (`{P1}` … `{Pn}`)
- **Senior-interviewer Mock mode**: 2-4 rounds of follow-up drilling, calls out hand-waving, no consoling
- **Live interview assist**: keep it open on a second screen; dictate the interviewer's question and get a structured 3-layer outline in 5-8 seconds
- **Debrief + weak-point tracking**: paste a transcript or speak your recall — it auto-categorizes weaknesses against your role's must-know topics
- **Slides-style study cards**: visually rich learning material via the `frontend-slides` skill (terminology cards, project anchors, talking-point scripts)
- **WeChat push (optional)**: daily study recommendations and "card ready" notifications via Server酱
- **Cumulative recap mind-map**: a single bookmark-able HTML that re-renders after every session

## Same architecture as [ai-pm-interview-coach](https://github.com/) — but **role-agnostic**

This project shares the engine with the AI-PM-specific edition: same SKILL.md modes (Study / Mock / Live / Debrief), same dynamic file system (`progress.md` / `weak-points.md`), same launchd / push pipeline. The difference: the **role profile**, **syllabus**, and **question bank** all live in role-specific files generated from a preset, so the coach works the same way whether you're a Frontend SWE or a Data Scientist.

## Features

| Mode | Trigger | What it does |
|---|---|---|
| Study | `/study` | Walk the 30-day syllabus, 1-2 topics/day + speed quiz + integration question + self-rating |
| Mock | `/mock` | Senior-interviewer-style drilling, per-question debrief + final scorecard |
| Live | `/live` | On standby on your second screen; outputs a 3-layer outline in 5-8 seconds |
| Debrief | `/debrief` | Paste recording transcript or recall verbally → per-question review + weak-point sync |
| Progress | `/progress` | Dashboard: overview + weekly focus + Top 3 weak points + next-step recommendation |
| Recap | `/recap` | Open the cumulative review HTML (mind-map + learned + weak; auto-refreshed each session) |

## Built-in Presets

| Preset ID | Role | Focus areas |
|---|---|---|
| `ai-pm` | AI Product Manager (LLM / Agent / MAAS) | Intent / context / memory / tool use / eval / alignment |
| `algorithm-engineer` | Algorithm / ML Engineer (Rec / Search / Ad / LLM) | Two-tower / DIN / MMoE / KV Cache / LoRA / RLHF / DPO |
| `frontend-swe` | Frontend SWE (React / Vue / Engineering) | Framework internals / state mgmt / perf / build / browser |
| `backend-swe` | Backend SWE (Distributed / DB / Microservices) | CAP / sharding / cache / MQ / consensus / observability |
| `product-design` | Product Designer (UX / Interaction / System) | Research / IA / design systems / a11y / data-driven |
| `product-operations` | Product Operations (User / Growth / Content / B2B) | AARRR / Cohort / LTV-CAC / activation / NRR |
| `data-scientist` | Data Scientist (Causal / AB / Uplift) | Hypothesis test / DID / PSM / Uplift / feature engineering |
| `custom` | Anything else | Describe your JD → LLM generates a new preset |

Each preset contains ≥ 15 industry terms and ≥ 15 mock question seeds. See [docs/presets.md](docs/presets.md) for how to author or contribute a new one.

## Quick Start (3 steps)

```bash
# 1. Clone
git clone https://github.com/<your-fork>/interview-coach.git
cd interview-coach

# 2. Install (copies skill / commands / bin / presets to ~/.claude and ~/.local/bin)
bash install.sh
# or preview first:
bash install.sh --dry-run

# 3. In Claude Code, run /setup for first-time onboarding (~5 minutes)
```

See [docs/quickstart.md](docs/quickstart.md) for the full walkthrough.

## Dependencies

- **Required**: macOS, [Claude Code](https://claude.com/claude-code), `jq`, `curl`
- **Optional**: [Server酱](https://sct.ftqq.com/) (WeChat push), `sox` + `whisper-cpp` (higher-quality recording transcription)
- **Dictation**: macOS Sonoma built-in dictation (double-tap Control)

## Project Layout

```
interview-coach/
├── skill/              # SKILL.md + 6 templates (profile / role / syllabus / question-bank / weak-points / progress)
├── presets/            # 7 built-in role yamls + custom.yaml.template
├── commands/           # /setup /study /mock /live /debrief /progress /recap
├── bin/                # coach-notify / coach-daily-push / coach-statusline / dict / prog
├── launchd/            # Daily push plist template
├── docs/               # quickstart / customization / architecture / presets
├── install.sh          # One-shot installer
└── uninstall.sh        # Uninstaller (preserves your data)
```

## How It Works

1. `/setup` asks you to pick a preset (or describe a custom role)
2. Parses your resume into `profile.md` — projects extracted as `{P1}` … `{Pn}`
3. Renders the chosen preset into `role.md` (job profile + must-know terms)
4. LLM generates a 30-day `syllabus.md` and `question-bank.md` from `role.md` + `profile.md`, **anchoring every topic to your projects where applicable**
5. `/study` picks today's topic (weak-priority > syllabus order), spawns a background agent to generate a slides-style HTML study card
6. After viewing the card, you answer a speed quiz (voice-dictated) — graded on whether you hit the right terminology + cite a real project anchor
7. `/mock` drills you with industry-standard follow-up questions; weak points auto-sync to `weak-points.md`
8. `/recap` regenerates a cumulative HTML mind-map you can bookmark

## Customization

- Edit the 30-day syllabus, add new topics, swap notification channel: see [docs/customization.md](docs/customization.md)
- Author a new preset and contribute back: see [docs/presets.md](docs/presets.md)
- System architecture + data flow: see [docs/architecture.md](docs/architecture.md)

## License

MIT — see [LICENSE](LICENSE).

## Contributing

PRs welcome: **new role presets** especially valued, plus alternative push channels, Linux compatibility, additional concept entries.
