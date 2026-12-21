# luna-agents

Pi setup for GPT-5.6 Luna: an orchestrator routine, role definitions, vendored skills, and settings. Design A (2026-12-21): premade parts where they exist, Luna policy as the thin overlay. AGENTS.md outranks every skill.

## Install (once, at work)

Preconditions: Pi >= 1.2.0, npm registry reachable, `%USERPROFILE%\.pi\agent\` writable/persistent, employer policy allows third-party agent code (Pi has no sandbox). Back up the existing `.pi\agent\` folder first — rollback is restoring it.

```
pi install npm:pi-subagents@0.91.0
pi install npm:pi-web-access@0.49.0
pi install npm:pi-lens@4.7.0
pi install npm:@capdiem/pi-todo@0.3.2
pi install npm:@juicesharp/rpiv-ask-user-question@2.16.0
```

Versions are pinned exactly; record what you installed. Never `npx` a package (unpinned), never float to latest. If `pi-rtk-optimizer` is installed, remove it — its compaction fights verbatim-evidence rules. Deliberately not installed: a plan-mode package (AGENTS.md enforces plan-first in prose) and the Superpowers package/extension (its skills are vendored as plain folders below; the extension injects into every request).

Offline fallback: if npm is unreachable, vendor the pinned package folders from a personal machine if policy-clean, else stop with the previous setup intact.

## Place the files (plain copy, no scripts run)

| File | Goes to |
|---|---|
| `AGENTS.md` | `%USERPROFILE%\.pi\agent\AGENTS.md` |
| `agents/planner.md`, `agents/reviewer.md`, `agents/scout.md`, `agents/worker.md` | `%USERPROFILE%\.pi\agent\agents\` |
| `skills/*` (6 folders + `THIRD-PARTY.md`) | `%USERPROFILE%\.pi\agent\skills\` |
| `prompts/analyze.md`, `prompts/verify.md` | `%USERPROFILE%\.pi\agent\prompts\` |
| `settings.json` | merge keys into `%USERPROFILE%\.pi\agent\settings.json` — never overwrite an existing file |

**Delete any stale `agents/researcher.md`** in the target folder: research now uses the pi-subagents builtin `researcher` (+ pi-web-access), and a leftover custom file would shadow it. Builtin `evidence-auditor` and `oracle` are also used with no files. External-CLI agents in the package are never dispatched.

`COPY-PASTE.md` is the same file set in one document for paste-based setup; it is generated and byte-checked by `scripts/check-copy-paste.py`, never hand-edited.

## Verify before relying on it

1. `/subagents-doctor`, `/lens-health`, `/subagents-models` — no errors, expected models.
2. Dispatch builtin `researcher` on a docs question — returns a brief with a URL per claim.
3. `/analyze` runs read-only.
4. Seed a PLAN.md with an empty Test-escalation field and gate it — it must FAIL. A one-line config change must be refused the T0 exemption.
5. Exactly 6 skill folders present; no `using-superpowers`, no per-request injection.

First real task small (2–4 subagents). Any failed check: revert that piece alone from the backup.

## What each piece is

- **pi-subagents** — the capability: parallel sub-agents + builtin researcher/evidence-auditor/oracle. **pi-web-access** — web search/fetch for the builtin researcher. **pi-lens** — diagnostics; blockers on touched files are part of the Done gate.
- **AGENTS.md** — the policy: orchestrator role, precedence over skills, frozen gate checklist (blocker/nit, PASS_WITH_NITS, diff-only recheck, tier budgets, silent self-fix inside the fence, escalate only irreversible/truly-stuck), caps/ledger/dedupe/evidence, ask-first boundaries, done gate.
- **agents/** — job descriptions overriding same-named builtins by design: planner (embedded template, writes PLAN.md, stops), reviewer (read-only; Mode 1 plan gate with the identical checklist text, Mode 2 code review), scout (read-only, cited findings), worker (one task, never touches existing tests).
- **skills/** — 6 vendored folders (2 from obra/superpowers v7.1.0, 4 from addyosmani/agent-skills 0.6.20; provenance and local deletions in `skills/THIRD-PARTY.md`). Firing table is in AGENTS.md.
- **settings.json** — pins Luna's thinking level to high and keeps more recent context verbatim through compaction. Merge, never overwrite.
- **prompts/analyze.md** — `/analyze`: repository analysis routine. **prompts/verify.md** — `/verify`: runs the project's test command + ruff/bandit/mypy (or ScriptAnalyzer for .ps1) and reports verbatim results.

Updates: re-audit the diff, bump the pin deliberately, re-copy. Nothing floats.
