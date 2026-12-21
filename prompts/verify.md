---
description: Run every check that applies and report the verbatim results
---

Run the applicable safe verification checks for the current state.

1. Identify affected files and the project's actual test command.
2. Inspect command effects before running. Respect approval rules.
3. Run the project test command and triggered integration checks.
4. If Python changed, run once each:
   ruff check .
   bandit -r .
   mypy .
5. If PowerShell changed, run:
   Invoke-ScriptAnalyzer -Path .
6. Inspect pi-lens blockers on touched files.

Report each result verbatim. Identify unavailable or unexecuted
checks explicitly. Do not repair during this standalone command.
