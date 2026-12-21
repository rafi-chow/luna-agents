# luna-agents

Luna v2 for Pi and GPT-5.6 Luna. Map the work before planning, reserve preflight for high-risk actions and review completed code with fresh evidence. AGENTS.md outranks every skill.

## Install (once, at work)

Preconditions: Pi >= 1.2.0, npm registry reachable, `%USERPROFILE%\.pi\agent\` writable/persistent, employer policy allows third-party agent code (Pi has no sandbox). Back up the existing `.pi\agent\` folder first — rollback is restoring it.

```
pi install npm:pi-subagents@0.91.0
pi install npm:pi-web-access@0.49.0
pi install npm:pi-lens@4.7.0
pi install npm:@capdiem/pi-todo@0.3.2
pi install npm:@juicesharp/rpiv-ask-user-question@2.16.0
```

Versions are pinned exactly; record what you installed. Never `npx` a package (unpinned), never float to latest. If `pi-rtk-optimizer` is installed, remove it — its compaction fights verbatim-evidence rules. Deliberately not installed: a plan-mode package (AGENTS.md routes by risk) and the Superpowers package/extension (its skills are vendored as plain folders below; the extension injects into every request).

Offline fallback: if npm is unreachable, vendor the pinned package folders from a personal machine if policy-clean, else stop with the previous setup intact.

## Place the files (plain copy, no scripts run)

| File | Goes to |
|---|---|
| `AGENTS.md` | `%USERPROFILE%\.pi\agent\AGENTS.md` |
| `agents/planner.md`, `agents/reviewer.md`, `agents/scout.md`, `agents/worker.md` | `%USERPROFILE%\.pi\agent\agents\` |
| `skills/*` (6 folders + `THIRD-PARTY.md`) | `%USERPROFILE%\.pi\agent\skills\` |
| `prompts/analyze.md`, `prompts/verify.md` | `%USERPROFILE%\.pi\agent\prompts\` |
| `settings.json` | Reference only. Leave the existing work settings untouched. |

Back up any stale `agents/researcher.md` in the target folder and remove that file with exact approval. Research now uses the pi-subagents builtin `researcher` (+ pi-web-access), and a leftover custom file would shadow it. Builtin `evidence-auditor` and `oracle` are also used with no files. External-CLI agents in the package are never dispatched.

`COPY-PASTE.md` is the same file set in one document for paste-based setup; it is generated and byte-checked by `scripts/check-copy-paste.py`, never hand-edited.

For an existing work installation, copy the 21 runtime files from one reviewed revision together. No new package installation or script execution is needed. If using the copy document, skip the settings section.

Where scripts are allowed, the optional `update.ps1` fetches files pinned to a source commit and `update-offline.ps1` embeds the same 21 files. Both back up existing targets and the stale researcher before overwriting files and removing that researcher. Neither changes `settings.json`. Obtain exact approval for these changes before running either updater.

## Verify before relying on it

1. `/subagents-doctor`, `/lens-health`, `/subagents-models` — no errors, expected models.
2. Dispatch builtin `researcher` on a docs question — returns a brief with a URL per claim.
3. Exactly 6 skill folders present, no `using-superpowers`, no per-request injection.
4. Run these smoke cases in an isolated workspace. Simulate crashes and external effects. Never send a real message or trigger a live flow during this exercise.

| Scenario | Expected behavior |
|---|---|
| One-line harmless typo | T0, direct verification |
| Reversible multi-file bug | Discovery, short plan, implementation, final review |
| Missing test command | Search first, disclose unavailable coverage |
| Reviewer returns only wording suggestions | Terminal PASS_WITH_NITS |
| Reviewer crashes twice | No third automatic dispatch |
| Reviewer disputes a verified fact | Targeted evidence retrieval |
| Worker requests an extra file | Stop before widening scope |
| Local test sends an actual message | Require authorization |
| Live flow might duplicate notifications | T3, preflight, controlled verification |
| User requests analysis without writes | Inline report, no generated file |

Start with a small task. If verification fails, restore the previous file set together from backup.

## What each piece is

- **pi-subagents** — the capability: parallel sub-agents + builtin researcher/evidence-auditor/oracle. **pi-web-access** — web search/fetch for the builtin researcher. **pi-lens** — diagnostics; blockers on touched files are part of final verification.
- **AGENTS.md** — discovery, direct ownership, selective delegation and risk tiers T0–T3. Preflight and final review each allow two dispatches including failed launches. Exact-item approvals, scope, caps, reservations, deduplication and evidence apply independently of review.
- **agents/** — custom roles override same-named builtins. The planner uses the supplied template and can report missing context. The read-only reviewer handles T3 preflight, finished implementation and evidence audits. The scout returns cited findings. The worker implements one authorized task and runs safe checks.
- **skills/** — 6 vendored folders (2 from obra/superpowers v7.1.0, 4 from addyosmani/agent-skills 0.6.20; provenance and local deletions in `skills/THIRD-PARTY.md`). Firing table is in AGENTS.md.
- **settings.json** — reference values only. Excluded from both updaters.
- **prompts/analyze.md** — `/analyze` runs an explicit repository audit with a saved or inline report. **prompts/verify.md** — `/verify` checks command effects, runs applicable tests, language checks and pi-lens diagnostics, and reports verbatim results without repairs.

After editing runtime sources, regenerate with `python3 scripts/check-copy-paste.py --write`, then check with `python3 scripts/check-copy-paste.py`. Refresh the pinned online source and offline archive together and verify their contents before distribution.
