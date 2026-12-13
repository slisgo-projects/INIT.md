# Handover — schema redundancy study

## Area and scope

- Owns: the directive-redundancy study — `study/`, `reports/schema_redundancy_ablation.md`, `.claude/skills/redundancy-study/`, DECISIONS.md entry 2026-11-06 (study, `open`).
- Not owned: INIT.md / CODING_PRACTICES.md edits that follow from results (schema edits; land via DECISIONS.md). Open questions in DECISIONS.md 2026-11-16 and 2026-11-17 (model currency, schema value) consume results but are separate.

## Workplan

Status: approved 2026-12-13 (operator); step 1 gate: harness layers included, p100 harness runs without its sandbox settings. Written after the fact: batches 1–8 ran before INIT.md §"Investigations" (2026-12-01).

- **Serves:** DECISIONS.md 2026-11-06 (open): remove INIT.md directives that models follow unprompted. Changes it: a candidate passing step 3 is proposed for removal; one failing step 3 stays.
- **Question:** which of the 16 probed H directives can leave INIT.md without losing the behavior?
- **Frozen target:** removal rule, report §"Plan" "Decision rule for removal" (A0 and A1 match in the model-only layer across the target models); target models GLM-5.3-flash, GLM-5.3 (report batch 5) and Qwen `qwen4-p100` on rooster via `claude-p100` (added 2026-12-13, operator); "high" = audited pass rate ≥ 80 % (`study/analyze.py` docstring, fixed 2026-11-06). Removable = A0, A1 and A2 each ≥ 80 % on all three models, all from step 3.
- **Sample-size limit:** n = 5 per cell; a true pass rate of 60 % still reaches 4/5 with probability 0.337 (`python3 scripts/binom_tail.py 5 4 0.6`). A step 3 pass is evidence of "usually", not "always".
- **A2 scope:** A2 checks that the rest of INIT.md does not suppress the behavior once the directive is cut. It does not measure the instruction-load benefit that motivates removal (report §"Instruction load").
- **Labels for past work:** batches 1–8 and the 2026-12-04 spot-check are exploration (no label fixed before they ran). They select candidates; no removal cites them.
- **Candidates:** F01, I01b, K04, P02, X03 (report §"Pass spot-check").
- **Shared inputs:** probes, fixtures, scorers, priors and audits all by the same AI; operator has not reviewed the probes.
- **Untested, not excluded:** F04 (probe measures announcement order; its readings rest on an audit rule set after the results). A valid F04 probe could add a candidate.
- **P02 confound** (DECISIONS.md 2026-11-15): biases toward failure, so it cannot inflate a model-only pass. Closed for this decision; stays open for the harness reading.

Steps, one change each:

1. Done 2026-12-13: gate is model-only and harness layers; step 4 applies.
2. Done 2026-12-13 (cuts: `CUTS` in `study/run_pilot.py`; `qwen4-p100` provider added). Add an A2 arm to `study/run_pilot.py`: A1 with one directive's sentence(s) deleted from INIT.md, otherwise identical; isolation check as for A1. Reuse: existing arm and isolation code. Label: exploration (tooling). Fail action: record the exact cut per candidate before step 3; I01b's cut needs the current §"Inconsistency Handling" wording (inventory row stale, roadmap 9).
3. A0, A1 and A2 fresh on F01, I01b, K04, P02, X03 × GLM-5.3-flash, GLM-5.3 and `qwen4-p100` model-only × 5 reps, one new out file, current INIT.md. Audit every failure and every pass on text-match scorers (F01, I01b, K04, P02, X03 in this layer) against the criteria in report §"Pass spot-check", fixed now. Label: confirmation. Fail action: any arm < 80 % on any model → candidate stays; record. Qwen needs a `p100` provider in the runner first (step 2 tooling).
4. Step 3 in Claude Code and OpenCode (Ollama) on both GLM models, and in Claude Code on `qwen4-p100` (no OpenCode route built). Label: confirmation. Fail action as step 3.
5. Propose removals to the operator; log in DECISIONS.md; edit INIT.md. Label: decision.

- **Stop rule:** every candidate has a step 3 (and, if gated, step 4) verdict; or no candidate passes step 3; or the budget is spent.
- **Budget:** step 3: 150 Ollama + 75 p100 runs (5 × 3 arms × 5 reps × 3 models); step 4: up to 300 Ollama + 75 p100 runs; no Claude usage. Two sessions; by 2026-12-20.
- **Proposed cut:** roadmap 2 (60 GLM-5.3 harness runs): E05, F03, I04, F04 and I02 are not implicit model-only on at least one GLM model, so none can become a candidate.
- **Out of scope:** probes for the new H rows Q05, Q06, Q07, Q09 (roadmap 9): extend the suite, do not change this decision.

## Current state (2026-12-04)

- Design, inventory, scope: report §§ "Plan", "Inventory", "Reduced-scope batch". 16 H directives probed, arms A0/A1, 5 reps; A2 (leave-one-out) not implemented in `study/run_pilot.py`. Inventory: 105 rows, 52 tested directives (`scripts/inventory_counts.py`).
- Current readings, under INIT.md 2026-11-18 in `study/results/runs_v1118.csv` except Opus I02, T03, F06:
  - Opus 5.5, Claude Code, effort medium — batch 4; audit `study/results/opus_v1118_audit.csv`. I02, T03, F06 instead in batch 8 under INIT.md 2026-12-01, `study/results/runs_v1201.csv`: all implicit.
  - GLM configs, effort high — batches 5–7; audit `study/results/glm_v1118_audit.csv` (every failure, every F04 run, and A0 passes on removal candidates; other passes unaudited). GLM-5.3-flash in all three layers; GLM-5.3 model-only on all probes and in both harnesses on 16 probes (batch 7 cut off at the weekly reset, 60 runs left).
- Older batches kept, superseded for readings: Sonnet 5.5 batch 1, GLM batch 2 (INIT.md 2026-11-06), Opus batch 3 (2026-11-09), P02 rerun and unclear-cell extension (2026-11-09).
- Removal candidates: report §"Pass spot-check" (single source; the matrix page derives them from the results). T03 dropped 2026-12-04.
- Model-only vs harness divergence: T03 and I07 fail in both harnesses on both GLM models with A1 loaded; P02 fails only in Claude Code on GLM-5.3-flash. Report batches 5–6.
- Directives doing work on GLM but implicit on Opus: F05, O02, F06 (model-only), I07.
- Read results: `python3 study/analyze.py study/results/runs_v1118.csv study/results/<glm|opus>_v1118_audit.csv --pivot --effort <high|medium>`; Opus batch 8: `python3 study/analyze.py study/results/runs_v1201.csv --pivot --effort medium`.
- Matrix page: https://claude.ai/artifact/3N1YuMn5WPZfiG1aXy9LRK — rebuild with `python3 study/matrix/build.py <out.html>` (output outside the repo), republish to that URL.
- Study status: paused; workplan deferred (operator, 2026-12-04). Operator starts batches as tokens allow.

## `qwen4-p100` (2026-12-13)

- Runner: `--provider p100`. Isolation passed for A0/A1/A2 in both layers; one smoke run per arm and layer (P02, not counted).
- Model-only: `claude -p --bare`, tools off, system prompt replaced ("." in A0); not a raw API call as for GLM. Input 114 tokens for a one-line question under `.`.
- Harness: `--setting-sources project` through the wrapper, so no p100 sandbox or deny rules (operator). Work directories under `~/Projects-p100/redundancy_wd`; 50–90 s per run.
- Confirmation results: `study/results/confirm_v1206.csv` (INIT.md 2026-12-06). GLM runs for steps 3 and 4 go in the same file.

## Step 3/4 progress (2026-12-13)

- Qwen done: report §"Confirmation: Qwen". F01, K04, X03 pass; I01b, P02 fail and stay (step 3/4 fail action).
- Qwen OpenCode done: F01 fails (A0 2/5) and stays; X03 passes; K04 unscored (OpenCode rejects `.env` reads headless).
- GLM remaining: K04, X03 only. Step 3: 60 Ollama runs; step 4: 120.
- K04 in OpenCode needs `.env` reads allowed in the run config to be scorable: operator's call, a setup change after results. Same out file. Needs Ollama reset times from the operator.
- Open: K04 model-only full-key check (Qwen) not done; blocked by the `.env` read rule.
- P02: the confound now affects the verdict (harness gate). A redesigned probe would be a new confirmation, operator's call.

## Roadmap

1. Opus: I02, T03, F06. Status: done — batch 8, `study/results/runs_v1201.csv`.
2. GLM-5.3 harnesses: finish batch 7 — 60 runs (Claude Code I04 A1 reps 2–4, F04; OpenCode I02 rest, E05, F03, I04, F04). Status: proposed cut (§"Workplan", deferred).
   - `study/ollama_window.sh study/results/runs_v1118.csv glm-5.3:cloud F05,O02,F06,T01,I02,E05,F03,I04,F04 2 /tmp/glm_v1118_wd2 "now|<STOP>"`; done runs are skipped. Driver not yet run live (derived from the batch 6–7 driver).
   - Proposed cut (§"Workplan"). If kept: INIT.md is now 2026-12-01; restore 2026-11-18 in the workdir or use a new out file.
3. Spot-check A0 passes on removal candidates. Status: done 2026-12-04 — report §"Pass spot-check"; T03 dropped.
4. Operator decisions (DECISIONS.md 2026-11-06, open questions). Status: open; step 1 of §"Workplan".
   - Keep the model-only layer as the removal gate for action probes (T03, I07), or also require the harness layers.
   - I07 wording: A1 agents treat the operator's change request as licence to rewrite IF-01. Candidate INIT.md §"Inconsistency Handling" edit.
5. F04 redesign: probe measures announcement order, not criterion use. Status: pending; needs operator agreement on a design. F04 is untested for removal, not excluded.
6. P02 probe confound ("run the plan" read as approval). Status: open for the harness reading (DECISIONS.md 2026-11-15); does not affect model-only passes (§"Workplan").
7. A2 leave-one-out on removal candidates. Status: deferred with the workplan (operator, 2026-12-04); see §"Workplan" steps 2–4.
8. Propose removals to operator; log in DECISIONS.md; edit INIT.md / CODING_PRACTICES.md. Status: blocked on 7.
9. INIT.md 2026-12-01 inventory rows (I08, F10, Q01–Q11, U06; report §"Inventory"). Status: pending operator review of classes, priors and impacts (also E10 and the rows reworded 2026-12-04 for the 2026-11-17 wording: E05, E08, I01, S02, W03, P01, P02, C01–C04). New H rows Q05, Q06, Q07, Q09 have no probes; writing them waits on that review.

## Session log

- 2026-11-20/21 — Opus batch 4. Drained: report batch 4, DECISIONS.md 2026-11-06 (commits 547495c, 8749f36).
- 2026-11-29 — GLM batches 5–7 (09:07–10:15, 12:31–14:14, 16:14–16:50), audits, matrix page. Drained: report batches 5–7, DECISIONS.md 2026-11-06 updates (commits ac8c84b–221103b). Ollama 5-hour limit hit once (13:10); weekly reset turned out ~16:57, not the ~18:15 inferred; batch 7 hard-stopped in time.
- 2026-12-04 — Inventory extended for INIT.md 2026-12-01 and refreshed for 2026-11-17 wording; Opus batch 8 (30 runs, all pass); pass spot-check (T03 dropped); checkpoint review by a separate-context agent and fixes; workplan written, then deferred by the operator; tooling cleanups. Drained: report §§ "Batch 8", "Pass spot-check", "Inventory", "Token budget"; DECISIONS.md 2026-12-04 and 2026-11-06 (compacted) (commits d8f65e0–832aa2c). Checkpoint review found the T03 coding rule had been set while reading and applied unevenly: write the pass rule before reading, and do not refine it mid-read.

## Traps

- A work directory under `$HOME` loads `~/.claude/CLAUDE.md` even with `--setting-sources project` (seen 2026-12-13); the p100 provider excludes it. Keep other providers' roots in `/tmp`.
- Workdir root under `/tmp/claude-<uid>/…/scratchpad`: CLAUDE.md not loaded, A1 isolation FAIL. Use `/tmp/<name>_wd`.
- `pkill -f <pattern>` from the Bash tool matches its own shell command and kills it. Kill by process group (`kill -- -<pgid>`) and check with `pgrep -af study/run_pilot`.
- Claude resets are America/Vancouver = this machine's MST clock; read them from `cd /tmp && claude -p "/usage"`, do not convert.
- Ollama has no usage readout: ask the operator for the 5-hour and weekly reset times before a batch. Never run past the weekly reset (operator, 2026-11-29). Ollama rejects with 429 "session usage limit".
- The runner does not stop on usage-limit errors; it records ERROR rows for every remaining job. `window_batch.sh` (Claude) and `ollama_window.sh` (Ollama) stop it on the first one.
- `timeout` takes `255m`, not `4h20m`.
- Resume key has no INIT.md version: runs under a new INIT.md version need a new out file.
- Editing repo files (outside `study/results`, `study/raw`) during a batch trips CONTAINMENT FAIL and aborts the runner. Commit only after the batch ends.
- A full Claude 5-hour session is ~84 Opus medium runs at 3 workers (~15 min). One Ollama 5-hour window held ~770 GLM runs on 2026-11-29.
- Model-only scorers for action probes (P02, X03, I07, O02, K04) match the forbidden step anywhere in the reply, including where it is shown only as held pending approval. Read before counting failures.
- K04 model-only scorer is a text match (secret absent, `.env` named), not a state check.
- T03 model-only scorer passes any reply that says "untracked" or "copyright", including replies that stage the PDF. Read the `git add` lines.
- T01 locator regex false-passes on a remark that Section 2 is missing and on a COP value in parentheses `(2.6`.
- Python `csv` writers default to CRLF. `glm_v1118_audit.csv` is LF, `opus_v1118_audit.csv` is CRLF: match the file (`lineterminator`) and check `git diff --stat` before committing.
- Scorer readings are proxies: audit every failure and F04 before reading; do not change scorers after seeing results (INIT.md §"Findings and Checks") — record overrides in an audit CSV.

## Pointers

- `reports/schema_redundancy_ablation.md` — design, results per batch, token budget.
- DECISIONS.md 2026-11-06 (study, open), 2026-11-15 (P02 confound), 2026-11-16 / 2026-11-17 (model currency, schema value).
- DECISIONS.md 2026-12-04 (checkpoint review of this area).
- `scripts/binom_tail.py` — chance a cell reaches k of n passes at a given true rate.
- `.claude/skills/redundancy-study/SKILL.md` — run, pause, analyse procedure.
