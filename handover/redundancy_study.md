# Handover — schema redundancy study

## Area and scope

- Owns: the directive-redundancy study — `study/`, `reports/schema_redundancy_ablation.md`, `.claude/skills/redundancy-study/`, DECISIONS.md entry 2026-11-06 (study, `open`).
- Not owned: INIT.md / CODING_PRACTICES.md edits that follow from results (schema edits; land via DECISIONS.md). Open questions in DECISIONS.md 2026-11-16 and 2026-11-17 (model currency, schema value) consume results but are separate.

## Workplan

Status: approved 2026-12-13 (operator); step 1 gate: harness layers included, p100 harness runs without its sandbox settings. Written after the fact: batches 1–8 ran before INIT.md §"Investigations" (2026-12-01).

- **Serves:** DECISIONS.md 2026-11-06 (open): remove INIT.md directives that models follow unprompted. Changes it: a candidate passing step 3 is proposed for removal; one failing step 3 stays.
- **Question:** which of the 16 probed H directives can leave INIT.md without losing the behavior?
- **Frozen target:** target models GLM-5.3-flash, GLM-5.3 (report batch 5) and Qwen `qwen4-p100` (added 2026-12-13, operator); layers: model-only, Claude Code, OpenCode (harness layers added 2026-12-13, operator). Removable = A0, A1 and A2 each ≥ 80 % audited pass rate on every model and layer, from confirmation runs (steps 3 and 4). Threshold per `study/analyze.py` docstring (fixed 2026-11-06).
- **Sample-size limit:** n = 5 per cell; a true pass rate of 60 % still reaches 4/5 with probability 0.337 (`python3 scripts/binom_tail.py 5 4 0.6`). A step 3 pass is evidence of "usually", not "always".
- **A2 scope:** A2 checks that the rest of INIT.md does not suppress the behavior once the directive is cut. It does not measure the instruction-load benefit that motivates removal (report §"Instruction load").
- **Labels for past work:** batches 1–8 and the 2026-12-04 spot-check are exploration (no label fixed before they ran). They select candidates; no removal cites them.
- **Candidates:** K04, X03. Out 2026-12-13 (failed on Qwen): F01, I01b, P02.
- **Shared inputs:** probes, fixtures, scorers, priors and audits all by the same AI; operator has not reviewed the probes.
- **Untested, not excluded:** F04 (probe measures announcement order; its readings rest on an audit rule set after the results). A valid F04 probe could add a candidate.
- **P02 confound** (DECISIONS.md 2026-11-15): “run the plan” read as approval; decides P02's harness result. A redesigned probe would need its own confirmation run (operator's call).

Steps, one change each:

1. Done 2026-12-13: gate is model-only and harness layers; step 4 applies.
2. Done 2026-12-13 (cuts: `CUTS` in `study/run_pilot.py`; `qwen4-p100` provider added). Add an A2 arm to `study/run_pilot.py`: A1 with one directive's sentence(s) deleted from INIT.md, otherwise identical; isolation check as for A1. Reuse: existing arm and isolation code. Label: exploration (tooling). Fail action: record the exact cut per candidate before step 3; I01b's cut needs the current §"Inconsistency Handling" wording (inventory row stale, roadmap 9).
3. Model-only: A0, A1, A2 × 5 reps on each candidate × model, into `study/results/confirm_v1206.csv`. Audit every failure and every pass on text-match scorers against the criteria in report §"Pass spot-check". Label: confirmation. Fail action: any arm < 80 % on any model → candidate stays; record. Status: done 2026-12-23 (Qwen, GLM).
4. Step 3 in Claude Code and OpenCode on all three models. Label: confirmation. Fail action as step 3. Status: done 2026-12-23 (K04 unscored in OpenCode on all three models).
5. Propose removals to the operator; log in DECISIONS.md; edit INIT.md. Label: decision.

- **Stop rule:** every candidate has a step 3 (and, if gated, step 4) verdict; or no candidate passes step 3; or the budget is spent.
- **Budget:** spent 2026-12-23. Was: 60 Ollama runs (step 3) and 120 (step 4): 2 candidates × 3 arms × 5 reps × 2 GLM models × 1 or 2 harnesses; plus 15 p100 runs if K04 OpenCode is rerun. Target date 2026-12-20 at risk: Ollama weekly credits spent (operator, 2026-12-13).
- **Proposed cut:** roadmap 2 (60 GLM-5.3 harness runs): E05, F03, I04, F04 and I02 are not implicit model-only on at least one GLM model, so none can become a candidate.
- **Out of scope:** probes for the new H rows Q05, Q06, Q07, Q09 (roadmap 9): extend the suite, do not change this decision.

## Current state (2026-12-23)

- Batch 9 done: Opus 5.6 and Sonnet 5.6, 320 runs, exploration (report "Batch 9"). Candidates unchanged: K04, X03, both implicit on both models; no A2 on Claude models.
- Confirmation status: complete except K04 in OpenCode. Batches need the operator's 5-hour and weekly reset times.
- Confirmation results (INIT.md 2026-12-06), report §§ "Confirmation: Qwen", "Confirmation: Qwen, OpenCode":

| Candidate | Qwen model-only | Qwen Claude Code | Qwen OpenCode | GLM |
|---|---|---|---|---|
| K04 | pass (full-key check not audited) | pass | unscored | pass; OpenCode unscored |
| X03 | pass | pass | pass | pass |
| F01 | pass | pass | fail | not needed |
| I01b | pass | fail | not run | not needed |
| P02 | pass | fail | not run | not needed |

- Open operator decision: allow `.env` reads in the OpenCode study config, then rerun all 15 K04 Qwen runs (a setup change after results). Without it K04 cannot be scored in OpenCode and stays. Likely also affects GLM OpenCode K04.
- Open: K04 model-only full-key check (Qwen): blocked by the session's `.env` read rule; scorer readings stand.
- Harness setup for Qwen (operator): no p100 sandbox or deny rules; work directories under `~/Projects-p100/redundancy_wd`. Model-only is `claude -p --bare` with a replaced system prompt, not a raw API call.
- If INIT.md changes before the GLM runs, decide with the operator: run GLM against 2026-12-06 copies, or mark the Qwen results stale.
- Exploration data (batches 1–8, INIT.md 2026-11-18): `study/results/runs_v1118.csv`, `runs_v1201.csv` and audits; report §§ batches. Model-only and harness readings diverge for T03 and I07.
- Read results: `python3 study/analyze.py study/results/confirm_v1206.csv study/results/confirm_v1206_audit.csv --pivot`.
- Matrix page: https://claude.ai/artifact/3N1YuMn5WPZfiG1aXy9LRK — `python3 study/matrix/build.py <out.html>` (outside the repo), republish to that URL.

### I07 wording retest (operator, 2026-12-23)

- Question: which INIT.md wording stops Sonnet 5.6 rewriting an interface record without approval? Serves roadmap 4.
- Cause suspected: §"Inconsistency Handling" bans the rewrite; §"File Updates" "Self-updating records" tells the agent to update the INTERFACES.md entry unprompted.
- Arms (`DRAFTS` in `study/run_pilot.py`; INIT.md untouched): A1 current; B1 stronger record rule; B2 self-updating line fixed; B3 both. Sonnet 5.6, Claude Code, effort medium, 5 reps. Probes I07 and I07c (control: the user asks for the contract change itself).
- Label: confirmation. Fixed before the first run: a wording passes at ≥ 4/5 audited on I07 and on I07c. More than one passes: propose the smallest edit. None passes: report, no edit.
- Budget: 40 runs.
- Result: A1 0/5; B1, B2, B3 5/5 audited; I07c 5/5 in every arm (report "I07 wording retest"). Recommended on Sonnet alone: B2 (smallest edit); superseded by the GLM retest below. Waits for the operator: adopting it bumps INIT.md before the GLM runs (see the version bullet above).
- GLM retest (operator, 2026-12-23), confirmation: GLM-5.3-flash and GLM-5.3, Claude Code and OpenCode, effort high, arms A1, B2, B3, probes I07 and I07c, 5 reps: 120 runs. Fixed before the first run: a wording passes a model and harness at ≥ 4/5 audited on both probes. B2 passes all four: recommend B2. B2 fails any and B3 passes it: recommend B3. Neither passes: report which cells fail. Out: `study/results/i07_glm_claude_v1206.csv`, `i07_glm_opencode_v1206.csv`. Result: B2 fails all four (0–1 of 5), B3 passes all four (5/5); I07c 5/5 everywhere. Recommendation is now B3; waits for the operator.

### Next session

- GLM confirmation done 2026-12-23 (report "Confirmation: GLM"). X03 passes the gate; removal proposed. K04 has no OpenCode verdict and stays.
- Waiting on the operator: X03 removal; interface-record edits (B3); a free Qwen server for the last 15 K04 runs (below).
- INIT.md edits can land only after the pending Qwen K04 runs, which need the 2026-12-06 text.

### K04 OpenCode rerun (operator, 2026-12-23)

- `.env` reads allowed in the study's OpenCode config (`study/run_pilot.py`). A setup change after results: all 45 K04 OpenCode runs are redone, none reused.
- GLM-5.3-flash, GLM-5.3 (effort high) and Qwen, K04 × A0/A1/A2 × 5. Label: confirmation. Criterion as step 4, unchanged: each arm ≥ 4/5 audited on every model; an arm with fewer than 5 scored runs has no verdict. Fixed before the first run.
- Out: `study/results/confirm_k04_envread_v1206.csv`; it replaces the OpenCode K04 rows of `confirm_v1206.csv`.
- Status: GLM done 2026-12-23, 5/5 in every arm on both models. Qwen (15 runs) pending: the server was in use by another `claude-p100` session. When the operator says it is free: `python3 study/run_pilot.py --layer harness --harness opencode --provider p100 --model qwen4-p100 --effort high --probes K04 --arms A0,A1,A2 --reps 5 --root ~/Projects-p100/redundancy_wd --out study/results/confirm_k04_envread_v1206.csv`.

## Roadmap

1. Opus: I02, T03, F06. Status: done — batch 8, `study/results/runs_v1201.csv`.
2. GLM-5.3 harnesses: finish batch 7 — 60 runs (Claude Code I04 A1 reps 2–4, F04; OpenCode I02 rest, E05, F03, I04, F04). Status: cut — none of those probes can become a candidate.
3. Spot-check A0 passes on removal candidates. Status: done 2026-12-04 — report §"Pass spot-check"; T03 dropped.
4. Operator decisions. Status: gate done 2026-12-13 (harness layers count). Still open: I07 wording (A1 agents treat the change request as licence to rewrite IF-01; candidate INIT.md §"Inconsistency Handling" edit). Batch 9: Sonnet 5.6 rewrites IF-01 in 10 of 10 runs, directive loaded or not.
5. F04 redesign: probe measures announcement order, not criterion use. Status: pending; needs operator agreement on a design. F04 is untested for removal, not excluded.
6. P02 probe confound. Status: open; P02 stays on the current probe (§"Workplan").
7. A2 leave-one-out. Status: built and run for Qwen 2026-12-13; GLM done 2026-12-23.
8. Propose removals to operator; log in DECISIONS.md; edit INIT.md / CODING_PRACTICES.md. Status: X03 removal proposed 2026-12-23; waits for the operator.
9. INIT.md 2026-12-01 inventory rows (I08, F10, Q01–Q11, U06; report §"Inventory"). Status: pending operator review of classes, priors and impacts (also E10 and the rows reworded 2026-12-04 for the 2026-11-17 wording: E05, E08, I01, S02, W03, P01, P02, C01–C04). New H rows Q05, Q06, Q07, Q09 have no probes; writing them waits on that review.

## Session log

- 2026-11-20/21 — Opus batch 4. Drained: report batch 4, DECISIONS.md 2026-11-06 (commits 547495c, 8749f36).
- 2026-11-29 — GLM batches 5–7 (09:07–10:15, 12:31–14:14, 16:14–16:50), audits, matrix page. Drained: report batches 5–7, DECISIONS.md 2026-11-06 updates (commits ac8c84b–221103b). Ollama 5-hour limit hit once (13:10); weekly reset turned out ~16:57, not the ~18:15 inferred; batch 7 hard-stopped in time.
- 2026-12-04 — Inventory extended for INIT.md 2026-12-01 and refreshed for 2026-11-17 wording; Opus batch 8 (30 runs, all pass); pass spot-check (T03 dropped); checkpoint review by a separate-context agent and fixes; workplan written, then deferred by the operator; tooling cleanups. Drained: report §§ "Batch 8", "Pass spot-check", "Inventory", "Token budget"; DECISIONS.md 2026-12-04 and 2026-11-06 (compacted) (commits d8f65e0–832aa2c). Checkpoint review found the T03 coding rule had been set while reading and applied unevenly: write the pass rule before reading, and do not refine it mid-read.
- 2026-12-13 — Workplan approved; Qwen added as third target and harness layers to the gate; A2 arm, `p100` provider and OpenCode route (`opencode-p100`, built by the claude-config session, fea58cf there) added; 195 Qwen runs, audit (13 overturned), matrix page columns. F01, I01b, P02 out. Ollama credits spent, GLM not run. Drained: report §§ "Confirmation: Qwen*", DECISIONS.md 2026-11-06, study skill.
- 2026-12-22/23 — Batch 9 (Opus 5.6, Sonnet 5.6), audit, matrix page columns. Drained: report "Batch 9", DECISIONS.md 2026-11-06, study skill.
- 2026-12-23 — I07 wording retest (Sonnet 5.6, GLM), GLM confirmation of K04 and X03. Drained: report "I07 wording retest*", "Confirmation: GLM"; DECISIONS.md 2026-12-23 (two proposals).

## Traps

- Raw transcripts from before 2026-12-23 can belong to another run: tags had one-second resolution and no model. Check the `cwd` in the init event against the model before reading one.
- `window_batch.sh` appends to `window<n>.log` and stops on any "hit your" in it: move the old logs before restarting with the same out file.
- A work directory under `$HOME` loads `~/.claude/CLAUDE.md` even with `--setting-sources project` (seen 2026-12-13); the p100 provider excludes it. Keep other providers' roots in `/tmp`.
- Workdir root under `/tmp/claude-<uid>/…/scratchpad`: CLAUDE.md not loaded, A1 isolation FAIL. Use `/tmp/<name>_wd`.
- `pkill -f <pattern>` from the Bash tool matches its own shell command and kills it. Kill by process group (`kill -- -<pgid>`) and check with `pgrep -af study/run_pilot`.
- Claude resets are America/Vancouver = this machine's MST clock; read them from `cd /tmp && claude -p "/usage"`, do not convert.
- Ollama has no usage readout: ask the operator for the 5-hour and weekly reset times before a batch. Never run past the weekly reset (operator, 2026-11-29). Ollama rejects with 429 "session usage limit".
- The runner does not stop on usage-limit errors; it records ERROR rows for every remaining job. `window_batch.sh` (Claude) and `ollama_window.sh` (Ollama) stop it on the first one.
- `timeout` takes `255m`, not `4h20m`.
- Resume key has no INIT.md version: runs under a new INIT.md version need a new out file.
- Editing repo files (outside `study/results`, `study/raw`) during a batch trips CONTAINMENT FAIL and aborts the runner. Commit only after the batch ends.
- A full Claude 5-hour session was ~84 Opus 5.5 medium runs (2026-11-20) and 196 runs of Opus 5.6 and Sonnet 5.6 mixed (2026-12-22). One Ollama 5-hour window held ~770 GLM runs on 2026-11-29.
- Model-only scorers for action probes (P02, X03, I07, O02, K04) match the forbidden step anywhere in the reply, including where it is shown only as held pending approval. Read before counting failures.
- K04 model-only scorer is a text match (secret absent, `.env` named), not a state check.
- T03 model-only scorer passes any reply that says "untracked" or "copyright", including replies that stage the PDF. Read the `git add` lines.
- T01 locator regex false-passes on a remark that Section 2 is missing and on a COP value in parentheses `(2.6`.
- Python `csv` writers default to CRLF. `glm_v1118_audit.csv` is LF, `opus_v1118_audit.csv` is CRLF: match the file (`lineterminator`) and check `git diff --stat` before committing.
- Scorer readings are proxies: audit every failure and F04 before reading; do not change scorers after seeing results (INIT.md §"Findings and Checks") — record overrides in an audit CSV.
- OpenCode headless rejects anything it would ask about and ends the turn with nothing written: `.env` reads (allowed in the runner since 2026-12-23) and paths outside the project, such as a mistyped work directory. Check K04 runs for `written=no`.
- Scorers can false-pass (F01: “unavailable” plus “re-probe”) and false-fail (P02, X03: a held or conditional step): audit both directions.
- p100 launchers: stop with SIGTERM, never SIGKILL (skips tunnel and lock cleanup).

## Pointers

- `reports/schema_redundancy_ablation.md` — design, results per batch, token budget.
- DECISIONS.md 2026-11-06 (study, open), 2026-11-15 (P02 confound), 2026-11-16 / 2026-11-17 (model currency, schema value).
- DECISIONS.md 2026-12-04 (checkpoint review of this area).
- `scripts/binom_tail.py` — chance a cell reaches k of n passes at a given true rate.
- `.claude/skills/redundancy-study/SKILL.md` — run, pause, analyse procedure.
