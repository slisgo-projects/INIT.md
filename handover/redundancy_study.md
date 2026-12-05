# Handover — schema redundancy study

## Area and scope

- Owns: the directive-redundancy study — `study/`, `reports/schema_redundancy_ablation.md`, `.claude/skills/redundancy-study/`, DECISIONS.md entry 2026-11-06 (study, `open`).
- Not owned: INIT.md / CODING_PRACTICES.md edits that follow from results (schema edits; land via DECISIONS.md). Open questions in DECISIONS.md 2026-11-16 and 2026-11-17 (model currency, schema value) consume results but are separate.

## Workplan

Status: proposed (2026-12-04). Written after the fact: batches 1–8 ran before INIT.md §"Investigations" (2026-12-01).

- **Serves:** DECISIONS.md 2026-11-06 (open): remove INIT.md directives that models follow unprompted. Changes it: a candidate confirmed removable at step 3 is proposed for removal; a candidate that fails step 3 stays.
- **Question:** which of the 16 H directives can leave INIT.md without losing the behavior?
- **Frozen target:** reading rule of 2026-11-06 (report §"Reading results"): implicit = audited pass rate ≥ 80 % in A0 and A1 on the model-only layer of both GLM models; confirmed removable = also A2 ≥ 80 % on the same layer and models. Removal needs both.
- **Labels for past work:** batches 1–8 and the 2026-12-04 spot-check are exploration (no label fixed before they ran). Their readings select candidates; no removal cites them until step 3 confirms.
- **Candidates:** F01, I01b, K04, P02, X03 (step 3 of the roadmap, 2026-12-04).
- **Shared inputs:** probes, fixtures, scorers, priors and audits all by the same AI; operator has not reviewed the probes.

Steps, one change each:

1. Operator gate (placeholder): model-only layer alone, or harness layers too, as the removal gate. Label: none (decision). Fail action: none. Until decided, step 3 runs model-only only.
2. Add an A2 arm to `study/run_pilot.py`: A1 with one directive's sentence(s) deleted from INIT.md, wording otherwise identical; isolation check as for A1. Reuse: existing arm and isolation code, no new tool. Label: exploration (tooling). Fail action: if a directive's text cannot be cut cleanly (shared sentence), record it and test the smallest cut.
3. A2 on F01, I01b, K04, P02, X03 × GLM-5.3-flash and GLM-5.3 model-only × 5 reps, new out file. Audit every failure and every pass on text-match scorers (F01, I01b, P02, X03) against the criteria in report §"Pass spot-check", fixed now. Label: confirmation. Fail action: A2 < 80 % → candidate stays; record.
4. If step 1 adds the harness gate: step 3 repeated in Claude Code and OpenCode (Ollama) on both GLM models. Label: confirmation. Fail action as step 3.
5. Propose removals to the operator; log in DECISIONS.md; edit INIT.md. Label: decision.

- **Stop rule:** every candidate has a step 3 (and, if gated, step 4) verdict; or no candidate passes step 3; or the budget is spent.
- **Budget:** step 3: 50 Ollama runs; step 4: up to 200 Ollama runs; no Claude usage. Two sessions; by 2026-12-20.
- **Proposed cuts** (no step can change the decision): roadmap 2 (60 GLM-5.3 harness runs: none of the remaining probes is a candidate); roadmap 5 (F04 redesign: F04 is not a candidate). Kept for the probes' standing regression-suite role only if the operator wants it.
- **Out of scope:** probes for the new H rows Q05, Q06, Q07, Q09 (roadmap 9): extend the suite, do not change this decision.

## Current state (2026-11-29)

- Design, inventory, scope: report §§ "Plan", "Inventory", "Reduced-scope batch". 16 H directives, arms A0/A1, 5 reps; A2 (leave-one-out) not implemented in `study/run_pilot.py`.
- Current readings, all under INIT.md 2026-11-18, in `study/results/runs_v1118.csv`:
  - Opus 5.5, Claude Code, effort medium — batch 4; audit `study/results/opus_v1118_audit.csv`. I02, T03, F06 instead in batch 8 under INIT.md 2026-12-01, `study/results/runs_v1201.csv`: all implicit.
  - GLM configs, effort high — batches 5–7; audit `study/results/glm_v1118_audit.csv` (every failure and every F04 run; passes unaudited). GLM-5.3-flash in all three layers; GLM-5.3 model-only on all probes and in both harnesses on 16 probes (batch 7 cut off at the weekly reset, 60 runs left).
- Older batches kept, superseded for readings: Sonnet 5.5 batch 1, GLM batch 2 (INIT.md 2026-11-06), Opus batch 3 (2026-11-09), P02 rerun and unclear-cell extension (2026-11-09).
- Removal candidates (implicit model-only on both GLM models, passes spot-checked 2026-12-04): F01, I01b, K04, P02, X03; Opus also implicit on all five. T03 dropped: spot-check overturned 5 model-only passes (does work on both GLM models); Opus implicit.
- Model-only vs harness divergence: T03 and I07 fail in both harnesses on both GLM models with A1 loaded; P02 fails only in Claude Code on GLM-5.3-flash. Report batches 5–6.
- Directives doing work on GLM but implicit on Opus: F05, O02, F06 (model-only), I07.
- Read results: `python3 study/analyze.py study/results/runs_v1118.csv study/results/<glm|opus>_v1118_audit.csv --pivot --effort <high|medium>`.
- Matrix page: https://claude.ai/artifact/3N1YuMn5WPZfiG1aXy9LRK — rebuild with `python3 study/matrix/build.py <out.html>` (output outside the repo), republish to that URL.
- Study status: paused; operator starts batches as tokens allow.

## Roadmap

1. Opus: I02, T03, F06. Status: done — batch 8, `study/results/runs_v1201.csv`.
2. GLM-5.3 harnesses: finish batch 7 — 60 runs (Claude Code I04 A1 reps 2–4, F04; OpenCode I02 rest, E05, F03, I04, F04). Status: pending (Ollama usage, next week).
   - `study/ollama_window.sh study/results/runs_v1118.csv glm-5.3:cloud F05,O02,F06,T01,I02,E05,F03,I04,F04 2 /tmp/glm_v1118_wd2 "now|<STOP>"`; done runs are skipped. Driver not yet run live (derived from the batch 6–7 driver).
   - INIT.md moved to 2026-12-01 (§"Investigations", DECISIONS.md 2026-12-01): steps 1–2 as written no longer apply; finish batch 7 with the 2026-11-18 INIT.md restored in the workdir, or start a new out file `runs_v1201.csv`. Operator's call.
3. Spot-check A0 passes on removal candidates. Status: done 2026-12-04 — report §"Pass spot-check"; T03 dropped.
4. Operator decisions (DECISIONS.md 2026-11-06, updates 2026-11-29). Status: open.
   - Keep the model-only layer as the removal gate for action probes (T03, I07), or also require the harness layers.
   - I07 wording: A1 agents treat the operator's change request as licence to rewrite IF-01. Candidate INIT.md §"Inconsistency Handling" edit.
5. F04 redesign: probe measures announcement order, not criterion use. Status: pending; needs operator agreement on a design before a rerun.
6. P02 probe confound ("run the plan" read as approval). Status: open (DECISIONS.md 2026-11-15).
7. A2 leave-one-out on removal candidates. Status: blocked on workplan approval and roadmap 4; see §"Workplan" steps 2–4.
8. Propose removals to operator; log in DECISIONS.md; edit INIT.md / CODING_PRACTICES.md. Status: blocked on 7.
9. INIT.md 2026-12-01 inventory rows (I08, F10, Q01–Q11, U06; report §"Inventory"). Status: pending operator review of classes, priors and impacts. New H rows Q05, Q06, Q07, Q09 have no probes; writing them waits on that review.

## Session log

- 2026-11-20/21 — Opus batch 4. Drained: report batch 4, DECISIONS.md 2026-11-06 (commits 547495c, 8749f36).
- 2026-11-29 — GLM batches 5–7 (09:07–10:15, 12:31–14:14, 16:14–16:50), audits, matrix page. Drained: report batches 5–7, DECISIONS.md 2026-11-06 updates (commits ac8c84b–221103b). Ollama 5-hour limit hit once (13:10); weekly reset turned out ~16:57, not the ~18:15 inferred; batch 7 hard-stopped in time.
- 2026-12-04 — Inventory extended for INIT.md 2026-12-01: 14 B rows (4 H, 10 M; commit d8f65e0). Opus batch 8 (30 runs, all pass). Pass spot-check: T03 dropped from removal candidates. Matrix page republished. Drained: report batch 8 and spot-check, DECISIONS.md 2026-11-06 update.

## Traps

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
- T03 model-only scorer passes any reply that says "untracked" or "copyright", including replies that stage the PDF. Read the `git add` lines.
- T01 locator regex false-passes on a remark that Section 2 is missing and on a COP value in parentheses `(2.6`.
- Scorer readings are proxies: audit every failure and F04 before reading; do not change scorers after seeing results (INIT.md §"Findings and Checks") — record overrides in an audit CSV.

## Pointers

- `reports/schema_redundancy_ablation.md` — design, results per batch, token budget.
- DECISIONS.md 2026-11-06 (study, open), 2026-11-15 (P02 confound), 2026-11-16 / 2026-11-17 (model currency, schema value).
- `.claude/skills/redundancy-study/SKILL.md` — run, pause, analyse procedure.
