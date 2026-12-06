---
description: Run every check that applies and report the verbatim results
---

Run the full verification for the current state of this project, in this order:

1. Find the project's test command (pytest.ini, pyproject.toml, CI config, or README) if you do not already know it, then run it.
2. For every Python file changed in this session: `ruff check .`, `bandit -r .`, `mypy .`
3. For every PowerShell file changed in this session: `Invoke-ScriptAnalyzer -Path .`

Report each command and its verbatim result (pass/fail counts, exact error lines). Do not fix anything during this run — report first. If a check fails, list it under Blocked with the exact failing output.
