---
name: redundancy-study
description: Run, pause and analyse the INIT.md schema-redundancy study batches (study/). Use when running probes, resuming the reduced-scope batch, or checking plan usage before a batch.
---

# Redundancy study batches

Design and status: `reports/schema_redundancy_ablation.md`. Resume state and traps: `handover/redundancy_study.md`.

## Before a batch

- Check Claude usage: `cd /tmp && claude -p "/usage"` (5-hour block and week). Run batches overnight or late in the weekly window (operator, 2026-11-06).
- Ollama usage has no readout; ask the operator for the 5-hour and weekly reset times. Never run past the weekly reset.
- Self-tests: `python3 study/score.py --selftest`, `python3 study/analyze.py --selftest`.

## Run

- Ollama-backed configs (no Claude usage): `OUT=study/results/runs_v<MMDD>.csv study/batch.sh ollama <scratch-root>` (`OUT` required). Root under `/tmp`, not the session scratchpad.
- Claude Code on Opus 5.5 (effort medium), candidates only: `OUT=study/results/runs_v<MMDD>.csv study/batch.sh claude <scratch-root> <probe,probe,...>`. Always set `OUT`: the default `runs.csv` mixes INIT.md versions.
- Claude Code on Anthropic within usage windows: `MODEL=<full model ID> WORKERS=<n> study/window_batch.sh <out.csv> <probes> <reps> "START|STOP" [...]`. Each window stops at the first usage-limit error or at STOP and kills the runner's process group; later windows resume error and missing runs. Set STOP a few minutes before the reset it must not cross (reset times from `/usage`, America/Vancouver = local clock). New INIT.md version → new out file (`runs_v<MMDD>.csv`): the resume key has no version. Two models at once: one out file each, 2 workers each on this VM. Before a restart with the same out file, move the old `/tmp/<out>_logs/window*.log`.
- Ollama-backed harnesses within usage windows: `study/ollama_window.sh <out.csv> <model> <probes> <workers> <root> "START|STOP"`. Runs Claude Code and OpenCode on Ollama; stops at STOP or the first new 429 "usage limit"; rerun to resume. Up to 2 workers per harness (4 requests total) is safe; Ollama returned 429 at about 15.
- Single config: `python3 study/run_pilot.py --layer model|harness [--harness claude|opencode] [--provider anthropic|ollama] --model <m> --probes <list> --root <scratch> --out study/results/runs.csv`
- `--root` must be outside the repo. Run long batches in the background. Not under the Claude Code session scratchpad either: CLAUDE.md is not loaded there and A1 isolation fails (2026-11-20).

- Checking a reworded rule (2026-12-28): commit the new text and the pass criteria first; arm A1, plus A0 on the same day as a baseline; include a control for over-application (I07c). Out file per text (`wording_v<MMDD><letter>_*.csv`): the version date does not change for a same-day edit, so record the commit.
- Parallel Ollama streams: one runner per model and harness, each with its own out file and root, `--workers 1`, at most 4 streams. The runner does not stop on "usage limit": watch the logs and kill the process groups. A Qwen batch on rooster can run beside them.

## Pause

- Stop the background task, then kill the runners by process group: `kill -- -$(ps -o pgid= -p <runner pid> | tr -d ' ')`. `pkill -f` from the Bash tool also kills its own shell. Confirm with `pgrep -af study/run_pilot`.
- Completed rows stay in the out file. On rerun the runner skips runs already recorded without error for the same layer, harness, provider, model and effort; error rows are retried.

## Failure modes

- `CONTAINMENT FAIL` in a log: an agent wrote into the repo. `git status`, revert the agent's files, find the cause before rerunning. Editing repo files yourself during a batch also trips it.
- Isolation `FAIL`: directives leaked or did not load; the arm is skipped. OpenCode needs `OPENCODE_DISABLE_CLAUDE_CODE=1` (set by the runner).
- OpenCode must get `--dir` and `PWD` (set by the runner); it ignores the process cwd.
- `opencode` is at `~/.opencode/bin/opencode`, not on `PATH`.

## Valid output

- Matrix page: `python3 study/matrix/build.py <out.html>` (outside the repo), then republish to https://claude.ai/artifact/3N1YuMn5WPZfiG1aXy9LRK.

- One CSV row per run; `pass` True/False, empty for errors and inconclusive runs.
- `python3 study/analyze.py study/results/runs_v<MMDD>.csv [audit.csv] --pivot` gives A0/A1 per probe and config with the reading; "partial" when an arm has fewer than 5 scored runs.
- Audit every F04 run and every failure before reading results.
- P02, T03, I07, I07c harness runs: `python3 study/audit_state.py <runs.csv> <root> [--show]`. Mismatch must be 0. Run it before a reboot clears `/tmp`.

## Local Qwen (`qwen4-p100`)

`python3 study/run_pilot.py --layer model|harness [--harness opencode] --model qwen4-p100 --provider p100 --effort high --probes <ids> --arms A0,A1,A2 --root ~/Projects-p100/redundancy_wd --out <csv>`

- Launchers: `claude-p100`, `opencode-p100` (claude-config). A timeout must send SIGTERM, not SIGKILL.
- Pin the server: `STRATA_TARGET=rooster`. Free check: `pgrep -af claude-p100`. Rooster sleeps after 2 h idle; the launcher wakes it, or `wakeonlan 08:bf:b8:73:c1:8b` (about a minute to load the model).
- About 70–85 s per harness run.
- Use a new, empty `--root` under `~/Projects-p100`: agents look for examples in sibling work directories, and OpenCode ends the turn when refused.
- One server, one worker. "in use by another claude-p100 session": ask the operator; do not kill it.
- No usage limit. A rerun of the same command retries only rows recorded as ERROR or missing.
- Valid run: all `isolation ... ok` lines, no ERROR rows.
- OpenCode headless rejects `.env` reads by default; the runner allows them since 2026-12-23.
- A2 cuts are `CUTS` in `study/run_pilot.py`; a probe without a cut cannot run A2.
