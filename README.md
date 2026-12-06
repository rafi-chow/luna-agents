# luna-agents

Pi setup for GPT-5.6 Luna: an orchestrator routine, role definitions, and settings.

## Install (once, at work)

```
pi install npm:pi-subagents
pi install npm:pi-lens
pi install npm:@capdiem/pi-todo
pi install npm:@juicesharp/rpiv-ask-user-question
pi install npm:pi-rtk-optimizer
```

Deliberately not installed: a plan-mode package. AGENTS.md enforces plan-first in prose; plan mode adds friction, not understanding.

## Place the files

| File | Goes to |
|---|---|
| `AGENTS.md` | `~/.pi/agent/AGENTS.md` |
| `agents/*.md` | `~/.pi/agent/agents/` |
| `settings.json` | `~/.pi/agent/settings.json` (merge if one exists) |
| `prompts/verify.md` | `~/.pi/agent/prompts/` |

## What each piece is

- **pi-subagents** — the capability: parallel sub-agents. Without it, nothing below can run.
- **AGENTS.md** — the policy: orchestrator role, plan template, plan gate, done gate.
- **agents/** — the job descriptions. Same names as the pi-subagents builtins, so they override them: scout (read-only, cited findings), planner (writes PLAN.md, then stops), worker (one task, never touches tests), reviewer (read-only, runs the plan gate and the code review).
- **settings.json** — pins Luna's thinking level to high and keeps more recent context verbatim through compaction.
- **prompts/verify.md** — `/verify`: runs the project's test command + ruff/bandit/mypy (or ScriptAnalyzer for .ps1) and reports verbatim results.
