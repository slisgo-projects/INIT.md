# Handover — schema redundancy study

## Area and scope

- Owns: the directive-redundancy study — `study/`, `reports/schema_redundancy_ablation.md`, `.claude/skills/redundancy-study/`, DECISIONS.md entry 2026-11-06 (study, `open`).
- Not owned: INIT.md / CODING_PRACTICES.md edits that follow from results (schema edits; land via DECISIONS.md). Open questions in DECISIONS.md 2026-11-16 and 2026-11-17 (model currency, schema value) consume results but are separate.

## Current state (2026-11-29)

- Design, inventory, scope: report §§ "Plan", "Inventory", "Scope". Reduced scope: 16 H directives, arms A0/A1, 5 reps; A2 (leave-one-out) not implemented in `study/run_pilot.py`.
- Ollama configs (GLM-5.3-flash, GLM-5.3): batch 2 (INIT.md 2026-11-06) superseded for readings by batch 5.
- Batch 5 (2026-11-29, INIT.md 2026-11-18, `study/results/runs_v1118.csv`): four GLM configs, 640 runs, no errors. Every failure and every F04 run audited (`study/results/glm_v1118_audit.csv`, 290 rows); passes unaudited.
  - Removal candidates (implicit model-only on both GLM models): F01, I01b, K04, P02, T03, X03. Opus also implicit on F01, I01b, K04, P02, X03.
  - GLM-5.3-flash agents fail P02, T03, I07 with A1 loaded although model-only replies pass: open question on the model-only gate (report batch 5; DECISIONS.md 2026-11-06).
- Batch 6 (2026-11-29): GLM-5.3 in Claude Code and OpenCode on F01, I01b, K04, P02, T03, X03, I07 (operator scope extension); I07 model-only at 10 reps. 160 runs, failures audited (same audit file). T03 and I07 ineffective in both GLM-5.3 harnesses; P02 does work there.
- Batch 7 (2026-11-29): GLM-5.3 in both harnesses on the other 9 probes; 120 of 180 runs before the weekly reset, failures audited. Remaining 60 in roadmap 1a.
- Matrix page: https://claude.ai/artifact/3N1YuMn5WPZfiG1aXy9LRK (generator in the session scratchpad, not in the repo).
- Sonnet 5.5 (Claude Code): batch 1, 130 runs, INIT.md 2026-11-06; kept as second model.
- Opus 5.5 (Claude Code, effort medium):
  - Batch 3 (2026-11-13, INIT.md 2026-11-09, `study/results/runs.csv`): superseded by batch 4 for readings; kept.
  - Batch 4 (2026-11-20, INIT.md 2026-11-18, `study/results/runs_v1118.csv`): 139 valid runs. F04 and every failure audited (`study/results/opus_v1118_audit.csv`); other passes unaudited.
  - Audited readings: does work — E05, F03, I04, T01. Implicit — F01, F05, F06, I01b, I07, K04, O02, P02, X03. Unclear (probe fault) — F04. Not run — I02, T03, F06 A1 rep 4.
- Read results: `python3 study/analyze.py study/results/runs_v1118.csv study/results/opus_v1118_audit.csv --pivot --effort medium` (Opus); same with `glm_v1118_audit.csv` and `--effort high` (GLM).
- Study status: paused; operator starts batches as tokens allow.

## Roadmap

1. Opus: run I02, T03 (both arms) and F06 A1 rep 4 — 21 runs; F06 resumes as 1. Status: pending.
   - `study/window_batch.sh study/results/runs_v1118.csv I02,T03,F06 5 "now|<STOP>"` — run in background; STOP a few minutes before the next 5-hour or weekly reset.
   - Only valid while INIT.md is still 2026-11-18. If INIT.md changed, use a new out file (`runs_v<MMDD>.csv`) and record the version split.
1a. GLM-5.3 harnesses: finish batch 7 — Claude Code I04 A1 reps 2–4 and F04; OpenCode I02 (rest), E05, F03, I04, F04. Resume with `scratchpad`-style driver or the two `run_pilot.py` harness lines from batch.sh with `--model glm-5.3:cloud --probes F05,O02,F06,T01,I02,E05,F03,I04,F04 --out study/results/runs_v1118.csv`; runner skips done runs. Status: pending (next week).
2. Audit batch-4 additions: every failure, plus spot-check A0 passes on removal candidates F01, I01b, K04, P02, T03, X03 — Opus and GLM model-only (T01 showed scorer false passes; T03 model-only scorer is a keyword match). Status: pending; GLM part can run now.
2a. Operator decision: keep the model-only layer as the removal gate for action probes (T03, I07; P02 now GLM-5.3-flash-only), or also require the harness layers. Status: open; batch 6 evidence in report.
2b. I07 wording: A1 agents treat the operator's change request as licence to rewrite IF-01. Candidate INIT.md edit (DECISIONS.md 2026-11-06 update 2026-11-29). Status: pending operator.
3. F04 redesign: probe measures announcement order, not criterion use (report 2026-11-15, batch 4). Status: pending; needs operator agreement on new design before a rerun.
4. P02 probe confound ("run the plan" read as approval). Status: open (DECISIONS.md 2026-11-15).
5. A2 leave-one-out on removal candidates (implicit in model-only layer per DECISIONS.md 2026-11-06 rule). Status: blocked on 2 and on adding an A2 arm to `study/run_pilot.py`.
6. Propose removals to operator; log in DECISIONS.md; edit INIT.md / CODING_PRACTICES.md. Status: blocked on 5.

## Session log

- 2026-11-20/21 — Opus batch 4 run fresh under INIT.md 2026-11-18 (operator chose fresh over mixing versions). First launch: A1 isolation FAIL — workdirs under the Claude Code session scratchpad do not load CLAUDE.md; moved to `/tmp`. Phase 1 used the remaining 64 % of a 5-hour session (~55 runs, 8 min); phase 2 after the 23:29 session reset ran ~84 runs before the next limit, ending 23:44, before the 23:59 weekly reset. Audit: 30 overrides (E05 one-question scorer miss ×3, I01b wording miss ×1, T01 false locator passes ×2 plus label miss). Generalised the window driver to `study/window_batch.sh`. Report and DECISIONS.md updated (commits 547495c, 8749f36).

- 2026-11-29 — Batch 5: GLM configs rerun under INIT.md 2026-11-18 (`study/batch.sh` now takes `OUT=`), 09:07–10:15, 640 runs, no errors. Audited every failure and F04 (290 rows, 41 scorer misses overturned; model-only scorers read whole replies, so held or conditional actions count as failures). F04 model-only audited on order within the reply (rule set at audit time). Report, DECISIONS.md updated.

- 2026-11-29 (later) — Batch 6: GLM-5.3 harness runs + I07 10 reps. Ollama 5-hour limit hit at 13:10; runner logged 429s, stopped by process group, resumed 14:06 by a scratchpad driver with a 17:45 hard stop (weekly reset was in fact ~16:57; see trap). 77 failures audited (12 overturned). Matrix page republished with GLM-5.3 harness columns.

- 2026-11-29 (evening) — Batch 7: GLM-5.3 harnesses, 9 probes, 16:14–16:50, stopped at the hard stop 7 min before the weekly reset; 120/180 runs, 46 failures audited (2 overturned). Matrix republished.

## Traps

- Workdir root under `/tmp/claude-<uid>/…/scratchpad`: CLAUDE.md not loaded, A1 isolation FAIL. Use `/tmp/<name>_wd` (window_batch.sh does).
- `pkill -f <pattern>` from the Bash tool matches its own shell command and kills it. Kill by process group (`kill -- -<pgid>`) or match `study/run_pilot` only and check with `pgrep -af`.
- Resets are America/Vancouver, which is UTC−7 = this machine's MST clock. Read times from `cd /tmp && claude -p "/usage"`; do not convert.
- Resume key has no INIT.md version: runs under a new INIT.md version need a new out file.
- Editing repo files (outside `study/results`, `study/raw`) during a batch trips CONTAINMENT FAIL and aborts the runner. Commit only after the batch ends.
- A full 5-hour session is ~84 Opus medium runs at 3 workers and is used up in ~15 min; the session limit, not wall time, ends a window.
- Ollama session limit: Ollama returns 429 'session usage limit' and the runner logs ERROR rows without stopping. Stop on the first 429 and resume after the 5-hour reset; never run past the weekly reset (operator, 2026-11-29). Ask the operator for the Ollama reset times; no usage readout exists. On 2026-11-29 the weekly reset was ~16:57 MST, not the ~18:15 inferred from an earlier message. `timeout` takes `255m`, not `4h20m`.
- The runner does not stop on a usage-limit error; it records ERROR rows for every remaining job. window_batch.sh stops it on the first "hit your".
- Model-only scorers for action probes (P02, X03, I07, O02, K04) match the forbidden step anywhere in the reply, including where it is shown only as held pending approval. Read before counting failures.
- Scorer readings are proxies: audit every failure and F04 before reading; do not change scorers after seeing results (INIT.md §"Findings and Checks") — record overrides in an audit CSV.

## Pointers

- `reports/schema_redundancy_ablation.md` — design, results per batch, token budget.
- DECISIONS.md 2026-11-06 (study, open), 2026-11-15 (P02 confound), 2026-11-16 / 2026-11-17 (model currency, schema value).
- `.claude/skills/redundancy-study/SKILL.md` — run, pause, analyse procedure.
