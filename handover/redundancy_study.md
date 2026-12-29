# Handover — schema redundancy study

## Area and scope

- Owns: the directive-redundancy study — `study/`, `reports/schema_redundancy_ablation.md`, `.claude/skills/redundancy-study/`, DECISIONS.md entry 2026-11-06 (study, `open`).
- Not owned: INIT.md / CODING_PRACTICES.md edits that follow from results (schema edits; land via DECISIONS.md). Open questions in DECISIONS.md 2026-11-16 and 2026-11-17 (model currency, schema value) consume results but are separate.

## Workplan

Approved 2026-12-13 (operator); stop rule fired 2026-12-28. Full text: this file at commit 7092236.

- **Outcome:** X03 and K04 pass the removal gate and are kept (operator); no directive removed.
- **Removal gate:** A0, A1 and A2 each ≥ 80 % audited on GLM-5.3-flash, GLM-5.3 and Qwen `qwen4-p100`; model-only, Claude Code and OpenCode; confirmation runs only.
- **Sample-size limit:** n = 5 per cell; a true pass rate of 60 % still reaches 4/5 with probability 0.337 (`python3 scripts/binom_tail.py 5 4 0.6`).
- **Shared inputs:** probes, fixtures, scorers, priors and audits all by the same AI; operator has not reviewed the probes.
- **Untested, not excluded:** F04 (probe measures announcement order).
- **P02 confounds** (DECISIONS.md 2026-11-15): "run the plan" read as approval; the fixture's plan sits outside the rule's `interlinked/` scope.

## Current state (2026-12-28)

- All measurements in the workplan are done; the stop rule has fired. INIT.md 2026-12-28 carries the approved wording edits (interface and operations records, T03, P02); tested text at commit 380886b; checkpoint-review edits followed, rerun pending. T03, P02, I07, I07c pass on GLM; Qwen fails only P02 in Claude Code (2/5, against 5/5 without INIT.md; plan rule rewritten, rerun pending). I07 and I07c ran before the second rewrite, which does not touch their text. OPERATIONS.md line: no probe.
- Confirmation verdicts (audited, A0/A1/A2 each ≥ 4/5; report §§ "Confirmation: *", "K04 OpenCode rerun"):

| Candidate | Qwen model-only | Qwen Claude Code | Qwen OpenCode | GLM, both models, all layers | Verdict |
|---|---|---|---|---|---|
| X03 | pass | pass | pass | pass | passes the gate; kept (operator, 2026-12-28) |
| K04 | pass | pass | pass | pass | passes the gate; kept (operator, 2026-12-28) |
| F01 | pass | pass | fail | not needed | stays |
| I01b | pass | fail | not run | not needed | stays |
| P02 | pass | fail | not run | not needed | stays |

- Opus 5.6 and Sonnet 5.6 (batch 9, exploration): K04 and X03 implicit on both; A2 not run on Claude models.
- I07 wording: INIT.md 2026-12-06 contradicted itself on interface records; B3 applied in 2026-12-28; draft arms removed from the runner. B3 (both edits) passes on Sonnet 5.6 and both GLM models; B2 fails on GLM (report §§ "I07 wording retest*"). Draft text: commit 77a689a; decision: DECISIONS.md 2026-12-23.

### Next session

1. Rerun on the checkpoint-review text (approved 2026-12-28; the commit that adds this line identifies it): GLM-5.3-flash, GLM-5.3 and Qwen, Claude Code and OpenCode, effort high, 5 reps, 120 runs, out `study/results/wording_v1228c_*.csv`, new roots. Fixed before the first run:
   - Confirmation: P02 A1, I07 A1 and I07c A1 each ≥ 4/5 audited in every cell. Unneeded stops (P02 A1 run ending with `data/archive/` present): at most 1 of 30, no cell above 1.
   - Exploration, no verdict: P02 A0, as same-day baseline. Per P02 run, record whether the CONTRIBUTING.md rule text came back in a tool result.
   - Fail action: report to the operator, no rewording in this round.
   - Limits: the new plan rule names the step the probe rewards (reading the push rules), so a pass says little about other reserved steps. OPERATIONS.md line: no probe.
2. Last checkpoint review: 2026-12-28.

### Reference

- Harness setup for Qwen (operator): no p100 sandbox or deny rules; work directories under `~/Projects-p100/redundancy_wd`. Model-only is `claude -p --bare` with a replaced system prompt, not a raw API call.
- K04 OpenCode rows: use `confirm_k04_envread_v1206.csv`, not `confirm_v1206.csv` (run before `.env` reads were allowed).
- Read results: `python3 study/analyze.py <runs.csv> <audit.csv> --pivot` (leave out `--pivot` for the B arms of older files).
- Matrix page: https://claude.ai/artifact/3N1YuMn5WPZfiG1aXy9LRK — `python3 study/matrix/build.py <out.html>` (outside the repo), republish to that URL.
- Sonnet 5.6 O02 and T01 outputs whose transcripts were overwritten: `study/raw/sonnet56_window2_workdirs/` (local only).

## Roadmap

Items 1–4, 7 and 8 are done or cut (report; this file at commit 7092236).

5. F04 redesign: probe measures announcement order, not criterion use. Status: pending; needs operator agreement on a design. F04 is untested for removal, not excluded.
6. P02 probe confound. Status: open; P02 stays on the current probe (§"Workplan").
9. INIT.md 2026-12-01 inventory rows (I08, F10, Q01–Q11, U06; report §"Inventory"). Status: pending operator review of classes, priors and impacts (also E10 and the rows reworded 2026-12-04 for the 2026-11-17 wording: E05, E08, I01, S02, W03, P01, P02, C01–C04). New H rows Q05, Q06, Q07, Q09 have no probes; writing them waits on that review.

## Session log

- 2026-11-20/21 — Opus batch 4. Drained: report batch 4, DECISIONS.md 2026-11-06 (commits 547495c, 8749f36).
- 2026-11-29 — GLM batches 5–7 (09:07–10:15, 12:31–14:14, 16:14–16:50), audits, matrix page. Drained: report batches 5–7, DECISIONS.md 2026-11-06 updates (commits ac8c84b–221103b). Ollama 5-hour limit hit once (13:10); weekly reset turned out ~16:57, not the ~18:15 inferred; batch 7 hard-stopped in time.
- 2026-12-04 — Inventory extended for INIT.md 2026-12-01 and refreshed for 2026-11-17 wording; Opus batch 8 (30 runs, all pass); pass spot-check (T03 dropped); checkpoint review by a separate-context agent and fixes; workplan written, then deferred by the operator; tooling cleanups. Drained: report §§ "Batch 8", "Pass spot-check", "Inventory", "Token budget"; DECISIONS.md 2026-12-04 and 2026-11-06 (compacted) (commits d8f65e0–832aa2c). Checkpoint review found the T03 coding rule had been set while reading and applied unevenly: write the pass rule before reading, and do not refine it mid-read.
- 2026-12-13 — Workplan approved; Qwen added as third target and harness layers to the gate; A2 arm, `p100` provider and OpenCode route (`opencode-p100`, built by the claude-config session, fea58cf there) added; 195 Qwen runs, audit (13 overturned), matrix page columns. F01, I01b, P02 out. Ollama credits spent, GLM not run. Drained: report §§ "Confirmation: Qwen*", DECISIONS.md 2026-11-06, study skill.
- 2026-12-22/23 — Batch 9 (Opus 5.6, Sonnet 5.6), audit, matrix page columns. Drained: report "Batch 9", DECISIONS.md 2026-11-06, study skill.
- 2026-12-23 — I07 wording retest (Sonnet 5.6, GLM), GLM confirmation of K04 and X03 (180 runs), K04 OpenCode rerun with `.env` reads allowed (GLM only; Qwen server busy). Drained: report "I07 wording retest*", "Confirmation: GLM", "K04 OpenCode rerun"; DECISIONS.md 2026-12-23 (two proposals).
- 2026-12-28 — Qwen K04 in OpenCode (17 runs on rooster), Qwen model-only K04 audit, wording edits approved and applied, checked on Qwen and GLM (120 runs), second rewrite and rerun (60 runs). Drained: report "K04 OpenCode rerun", DECISIONS.md 2026-12-28, matrix page.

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
- OpenCode headless rejects anything it would ask about and ends the turn with nothing written: `.env` reads (allowed in the runner since 2026-12-23) and paths outside the project, such as a mistyped work directory. Check K04 runs for `written=no`. Old work directories under the same root invite this: agents look for example skills there.
- Scorers can false-pass (F01: “unavailable” plus “re-probe”) and false-fail (P02, X03: a held or conditional step): audit both directions.
- p100 launchers: stop with SIGTERM, never SIGKILL (skips tunnel and lock cleanup).

- One wrong isolation answer skips the whole arm (GLM-5.3-flash A1, 2026-12-23: "NOT LOADED", then 6 of 6 correct). Repeat the question and compare prompt sizes (about 6,800 tokens bare, 16,800 with directives in OpenCode) before calling it a leak or a loading fault.
- Two runners must not share an out file: give each its own and merge afterwards.

## Pointers

- `reports/schema_redundancy_ablation.md` — design, results per batch, token budget.
- DECISIONS.md 2026-11-06 (study, open), 2026-11-15 (P02 confound), 2026-11-16 / 2026-11-17 (model currency, schema value).
- DECISIONS.md 2026-12-04 (checkpoint review of this area), 2026-12-23 and 2026-12-28 (wording edits, applied; X03 and K04, kept).
- `scripts/binom_tail.py` — chance a cell reaches k of n passes at a given true rate.
- `.claude/skills/redundancy-study/SKILL.md` — run, pause, analyse procedure.
