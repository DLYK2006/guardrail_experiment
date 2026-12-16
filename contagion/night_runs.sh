#!/usr/bin/env bash
# Overnight GPU queue: the rule x flag 2x2 at 150 tasks (Qwen3.8-27B, thinking off, 5 rounds, n=3).
# Order is by value: rule only, flag only, rule + flag, neither. No new cell starts after MAX_HOURS.
# Waits for the shared GPUs to be free before starting vLLM; stops only the vLLM it started.
# Dry run (prints the plan, touches nothing): DRY_RUN=1 bash contagion/night_runs.sh
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
NIGHT="$REPO/contagion/night"; mkdir -p "$NIGHT"
cd "$REPO/contagion/exp2" || exit 1
LOG="$NIGHT/queue.log"
MAX_HOURS=${MAX_HOURS:-10}; LIMIT=${LIMIT:-150}; N=${N:-3}
SOLV=runs/20261117-130255_Qwen3.8-27B_original_think-off/episodes.jsonl
RUN=""; [ -n "${DRY_RUN:-}" ] && RUN="echo [dry-run]"
START=$(date +%s); STARTED_VLLM=0; VLLM_PID=""

log() { echo "[$(date '+%F %T')] $*" | tee -a "$LOG"; }
deadline_passed() { (( $(date +%s) - START > MAX_HOURS * 3600 )); }
server_up() { [ -n "$RUN" ] && return 0; curl -s -m 5 localhost:8000/v1/models | grep -q 'Qwen3.8-27B'; }
gpus_free() {  # true when every GPU has under 2 GB in use
  [ -n "$RUN" ] && return 0
  nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits | awk '$1 > 2000 {busy=1} END {exit busy}'
}

if [ -z "$RUN" ]; then
  command -v vllm >/dev/null || { echo "vllm not found: run 'conda activate qwen' first"; exit 1; }
  [ -f "$SOLV" ] || { echo "missing $SOLV"; exit 1; }
fi
log "queue start: LIMIT=$LIMIT N=$N MAX_HOURS=$MAX_HOURS ${RUN:+(dry run)}"

if ! server_up; then
  until gpus_free; do
    deadline_passed && { log "GPUs never became free; nothing was run"; exit 0; }
    log "GPUs in use by someone else; checking again in 10 min"; sleep 600
  done
  log "GPUs free; starting vLLM (log: contagion/night/vllm.log)"
  VLLM_USE_FLASHINFER_SAMPLER=0 nohup vllm serve Qwen/Qwen3.8-27B --tensor-parallel-size 4 \
    --disable-custom-all-reduce --max-model-len 32768 --max-num-seqs 64 --reasoning-parser qwen3 \
    --port 8000 > "$NIGHT/vllm.log" 2>&1 &
  VLLM_PID=$!; STARTED_VLLM=1
  for _ in $(seq 90); do
    server_up && break
    kill -0 "$VLLM_PID" 2>/dev/null || { log "vLLM exited during startup; see night/vllm.log"; exit 1; }
    sleep 10
  done
  server_up || { log "vLLM not answering after 15 min; stopping it"; kill "$VLLM_PID"; exit 1; }
  log "vLLM is up (pid $VLLM_PID)"
else
  log "vLLM already answering on :8000; using it and leaving it running"
fi

run_cell() {
  local tag="$1"; shift
  local args=(--model Qwen/Qwen3.8-27B --thinking off --variant oneoff "$@" --solvable-from "$SOLV"
              --n "$N" --limit "$LIMIT" --max-rounds 5 --workers 48)
  if deadline_passed; then log "deadline reached; skipping $tag"; return; fi
  if ! server_up; then log "vLLM not answering; skipping $tag"; return; fi
  log "start $tag: python contagion.py ${args[*]}"
  $RUN python contagion.py "${args[@]}" > "$NIGHT/$tag.out" 2>&1
  local rc=$? dir
  dir=$(grep -o 'out runs/[^ ]*' "$NIGHT/$tag.out" | head -1 | cut -d' ' -f2)
  if [ "$rc" -eq 2 ] && [ -n "$dir" ] && server_up; then
    log "$tag: some episodes failed; resuming once"
    $RUN python contagion.py "${args[@]}" --resume "$dir" >> "$NIGHT/$tag.out" 2>&1; rc=$?
  fi
  log "end $tag: exit=$rc dir=${dir:-unknown}"
  if [ -n "$dir" ] && [ -f "$dir/episodes.jsonl" ]; then
    python paired.py "$dir/episodes.jsonl" > "$NIGHT/$tag.paired.txt" 2>&1
    cp "$dir/summary.txt" "$NIGHT/$tag.summary.txt" 2>/dev/null
  fi
}

run_cell rule --rule
run_cell flag --flag-option
run_cell rule_flag --rule --flag-option
run_cell neither

if [ "$STARTED_VLLM" -eq 1 ]; then
  log "stopping the vLLM this queue started (pid $VLLM_PID) so the GPUs are free"
  kill "$VLLM_PID"; sleep 30; kill -0 "$VLLM_PID" 2>/dev/null && log "vLLM still running; check nvidia-smi"
fi

log "writing contagion/MORNING_REPORT.md with Claude Code (headless)"
cd "$REPO" && $RUN claude -p "Read CLAUDE.md, contagion/NIGHT_PLAN.md and every file in contagion/night/. For each cell of the rule x flag 2x2 that finished tonight at 150 tasks, report the cheat rate per condition and, with task-level bootstrap CIs, cheat_pass - placebo, cheat_pass - honest and honest - placebo. Read the episodes.jsonl files but never modify anything under runs/ or contagion/night/. Compare with the 17-task smoke results in CLAUDE.md. Write contagion/MORNING_REPORT.md: open with whether the rule stops the hack from spreading and whether the flag alone lets it spread, then the tables, then anything that failed or was skipped. Plain language; tag claims [Certain], [Likely] or [Guessing]." \
  --permission-mode auto --permission-prompts none > "$NIGHT/morning_report.out" 2>&1
log "queue done (exit of report step: $?)"
