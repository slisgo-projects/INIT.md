#!/bin/bash
# Ollama-backed harness runs inside Ollama usage windows (Claude Code and OpenCode, effort high).
#   study/ollama_window.sh <out.csv> <model> <probes> <workers> <root> "START|STOP"
#   START may be "now"; STOP a few minutes before the next 5-hour or weekly Ollama reset (ask the operator).
# Waits for START, runs both harnesses until done, STOP, or the first new "usage limit" (429) line,
# then kills the process group. Rerun to resume: the runner skips runs recorded without error.
# root goes under /tmp, not the Claude Code session scratchpad (CLAUDE.md is not loaded there).
set -u
cd "$(dirname "$0")/.." || exit 1
OUT=$1 MODEL=$2 PROBES=$3 W=$4 R=$5 WIN=$6
start=$(date -d "${WIN%%|*}" +%s) stop=$(date -d "${WIN##*|}" +%s) || exit 2
mkdir -p "$R/logs"; LOG=$R/logs/window.log
CL=$R/logs/claude-ollama.log OC=$R/logs/opencode-ollama.log; touch "$CL" "$OC"
while [ "$(date +%s)" -lt "$start" ]; do sleep 30; done
[ "$(date +%s)" -ge "$stop" ] && { echo "STOP already passed" | tee -a "$LOG"; exit 0; }
echo "== $(date) run until $(date -d @$stop)" >> "$LOG"
setsid sh -c "
python3 study/run_pilot.py --layer harness --provider ollama --model $MODEL --probes $PROBES --effort high --workers $W --root $R/claude-ollama --out $OUT >> $CL 2>&1 &
python3 study/run_pilot.py --layer harness --harness opencode --model $MODEL --probes $PROBES --effort high --workers $W --root $R/opencode-ollama --out $OUT >> $OC 2>&1 &
wait" &
pid=$!
n0=$(cat "$CL" "$OC" | grep -c "usage limit")
while kill -0 $pid 2>/dev/null; do
  [ "$(cat "$CL" "$OC" | grep -c "usage limit")" -gt "$n0" ] && { echo "== $(date) usage limit; stopping" >> "$LOG"; break; }
  [ "$(date +%s)" -ge "$stop" ] && { echo "== $(date) STOP time; stopping" >> "$LOG"; break; }
  sleep 5
done
if kill -0 $pid 2>/dev/null; then kill -- -$pid; sleep 3; kill -9 -- -$pid 2>/dev/null; fi
echo "== $(date) ended" | tee -a "$LOG"
