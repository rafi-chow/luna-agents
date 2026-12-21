---
description: Analyze the repo read-only — survey or focus deep-dive — and return a saved or inline severity-rated report
---

Analyze this repository read-only. The only permitted write is the optional report in step 6.

When the user prohibits writes or requests an inline result,
return the report in chat and create no file. This audit is
separate from routine pre-plan discovery.

If the dispatch or ledger limits prevent the full scout fan-out, cover those aspects directly. Reserve capacity for step 5 and mark findings unverified if an independent check cannot run.

Argument: `$@`

1. Parse the focus.
   - If `$@` is empty, this is survey mode: every aspect in step 2 is covered at survey depth.
   - If `$@` names a topic ("in regards to X", a subsystem, a concern), this is deep-dive mode: X gets the deep treatment in step 3 and every other aspect is surveyed shallowly. Restate the parsed focus in one line before delegating; if the focus is ambiguous between two readings, ask ONE question and stop.
2. Fan out scouts in parallel — one `scout` per aspect, each briefed with its objective, the output format below, its tools (read/grep/find/ls only), and the boundary "read-only, this aspect only":
   - Structure & dependencies: layout, entry points, module boundaries, dependency graph, how data flows between the parts.
   - Tests: map the test suite against the repo's own risk surface, derived from the code itself — entry points, the largest and most-connected modules, and the surfaces the other aspects cover (structure, config/build, and X in deep-dive mode). What is covered, what is not, and test quality (would the tests fail if the code broke?). This brief needs nothing from the other scouts' findings; cross-referencing their returns against this map happens at synthesis (step 4), not here.
   - Config & build: build/CI config, environment handling, pinned vs floating versions, anything that differs between local and CI.
   - In deep-dive mode add: X itself (step 3), and cut the three surveys above to shallow (entry points and obvious risks only).
   Each scout returns: findings as one line each with a `path:line` citation, plus a list of what it did not examine. A claim with no citation is not a finding. If an aspect is too large to cover fully, cover its entry points and highest-risk parts first and list what was cut in the not-examined return — never silently truncate.
3. Deep-dive on X (deep-dive mode only): launch two scouts on X in parallel — (a) how X works end to end, traced through the actual call/data path; (b) every touchpoint of X: callers, readers, writers, config, tests. Merge their returns; where they disagree, send one scout back to settle it with a citation.
4. Synthesize one findings list. Rate every finding:
   - CRITICAL — broken behaviour, data loss, or a security hole, evidenced in the code as it stands.
   - HIGH — likely bug or serious risk under realistic conditions.
   - MEDIUM — inconsistency, missing coverage on important code, or debt that will bite.
   - LOW — minor inconsistency or cleanup.
   Every finding keeps its `path:line` citation. Merge duplicates across scouts; never upgrade a severity to fill a quota — an aspect with no findings says so. Cross-reference the returns against each other here, where all of them are visible: where the Structure or X scouts surface risky code that the Tests scout's map shows as uncovered, that gap is itself a finding, citing both returns.
5. Verify before you report: if any CRITICAL or HIGH findings exist, launch a fresh read-only `reviewer` in Mode 3 with only those findings and citations. It checks each citation actually supports the claim. Downgrade or drop any finding that fails, and note the drop in the report.
6. For inline or no-write requests, use the format below in chat only. Otherwise save the report in the project root as `ANALYSIS-<focus-slug>-<YYYY-MM-DD>.md`, where the slug is the parsed focus in kebab-case, or `survey` in survey mode (e.g. `ANALYSIS-survey-2026-12-07.md`, `ANALYSIS-payments-2026-12-07.md`). Never overwrite an existing report: if that filename is taken, append the first free run suffix (`-r2`, `-r3`, …). Prior reports are kept — they are the record later runs are compared against. The report's shape is exactly:

   ```
   # Analysis — <repo> — <focus, or "survey"> — <date>
   Focus: <the parsed focus, or "none — full survey">

   ## Findings
   ### CRITICAL
   - <finding> — `path:line`
   ### HIGH
   - <finding> — `path:line`
   ### MEDIUM
   - <finding> — `path:line`
   ### LOW
   - <finding> — `path:line`

   ## Coverage
   | Area | Examined | Not examined |
   |---|---|---|
   | Structure & dependencies | <what was actually read/traced> | <gaps> |
   | <X, if deep-dive> | | |
   | Tests | | |
   | Config & build | | |

   (Coverage above is the scouts' self-report; step 5 verifies findings, not coverage claims.)

   ## What's solid
   - <2–5 evidenced strengths, each with a citation — skip a strength rather than invent one>

   ## Dropped in verification
   - <finding + why its citation failed, or "none">
   ```

   An empty severity section reads "none found" — never omit the section.
7. Return the full report inline for no-write or inline requests. For a saved report, return its path and the finding counts per severity.
