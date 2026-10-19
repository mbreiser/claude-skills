#!/bin/bash
# Run one non-interactive Codex agent task and collect its outputs in a run directory.
#
# Usage:
#   bash run-codex.sh [options] "task prompt"
#   bash run-codex.sh [options] --prompt-file task.md
#
# Options:
#   --mode read-only|workspace-write   sandbox for Codex's own shell commands (default: read-only)
#   --cd DIR                           working root for the agent (default: current directory)
#   --worktree                         run in a new Codex-managed git worktree (needs workspace-write)
#   --model MODEL                      model id (default: $CODEX_MODEL or gpt-6-astra)
#   --timeout SECS                     wall-clock cap (default: $CODEX_TIMEOUT or 900)
#   --resume                           continue the most recent Codex session instead of starting one
#   --out DIR                          parent for run directories (default: $CODEX_OUT_DIR or .codex-review)
#   --image FILE                       attach an image (repeatable)
#
# Prints the run directory's meta.json path on stdout. Inside the run directory:
#   prompt.md         the prompt as sent
#   last-message.md   Codex's final message (what to read first)
#   events.jsonl      the full event stream (tool calls, diffs) for provenance
#   stderr.log        Codex's stderr
#   meta.json         mode, model, cwd, exit code, timing, file paths
#
# Exit codes: 0 ok · 1 codex returned non-zero · 2 setup error · 124 timeout · 130 interrupted

set -eu

MODE="read-only"
WORKDIR="$(pwd)"
WORKTREE=0
MODEL="${CODEX_MODEL:-gpt-6-astra}"
TIMEOUT_SECS="${CODEX_TIMEOUT:-900}"
RESUME=0
OUT_PARENT="${CODEX_OUT_DIR:-.codex-review}"
PROMPT=""
PROMPT_FILE=""
IMAGES=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode) MODE="$2"; shift 2 ;;
    --cd) WORKDIR="$2"; shift 2 ;;
    --worktree) WORKTREE=1; shift ;;
    --model) MODEL="$2"; shift 2 ;;
    --timeout) TIMEOUT_SECS="$2"; shift 2 ;;
    --resume) RESUME=1; shift ;;
    --out) OUT_PARENT="$2"; shift 2 ;;
    --image) IMAGES+=("$2"); shift 2 ;;
    --prompt-file) PROMPT_FILE="$2"; shift 2 ;;
    -h|--help) sed -n '2,25p' "$0"; exit 0 ;;
    --) shift; PROMPT="${1:-}"; break ;;
    -*) echo "ERROR: unknown option $1" >&2; exit 2 ;;
    *) PROMPT="$1"; shift ;;
  esac
done

case "$MODE" in
  read-only|workspace-write) ;;
  *) echo "ERROR: --mode must be read-only or workspace-write (got '$MODE')" >&2; exit 2 ;;
esac
if ! [[ "$TIMEOUT_SECS" =~ ^[1-9][0-9]*$ ]]; then
  echo "ERROR: --timeout must be a positive integer (got '$TIMEOUT_SECS')" >&2; exit 2
fi
if [[ $WORKTREE -eq 1 && "$MODE" != "workspace-write" ]]; then
  echo "ERROR: --worktree only makes sense with --mode workspace-write" >&2; exit 2
fi
if ! command -v codex > /dev/null 2>&1; then
  echo "ERROR: codex CLI not found in PATH" >&2; exit 2
fi
if [[ ! -d "$WORKDIR" ]]; then
  echo "ERROR: --cd directory does not exist: $WORKDIR" >&2; exit 2
fi
WORKDIR="$(cd "$WORKDIR" && pwd)"

if [[ -n "$PROMPT_FILE" ]]; then
  [[ -r "$PROMPT_FILE" ]] || { echo "ERROR: cannot read --prompt-file $PROMPT_FILE" >&2; exit 2; }
  PROMPT="$(cat "$PROMPT_FILE")"
fi
if [[ -z "$PROMPT" && $RESUME -eq 0 ]]; then
  echo "ERROR: no prompt given (pass it as an argument or with --prompt-file)" >&2; exit 2
fi

TS=$(date +%Y%m%d-%H%M%S)
RUN_DIR="$OUT_PARENT/codex-$TS-$$"
mkdir -p "$RUN_DIR"
RUN_DIR="$(cd "$RUN_DIR" && pwd)"
printf '%s\n' "$PROMPT" > "$RUN_DIR/prompt.md"

if ! git -C "$WORKDIR" check-ignore -q "$OUT_PARENT" 2>/dev/null; then
  echo "WARN: $OUT_PARENT is not gitignored in $WORKDIR; run outputs may show up in git status" >&2
fi

ARGS=(exec --cd "$WORKDIR" --model "$MODEL" --sandbox "$MODE" --json
      --output-last-message "$RUN_DIR/last-message.md" --skip-git-repo-check)
if [[ "$MODE" == "workspace-write" ]]; then
  # exec has no interactive approver; a write-mode run must not stall on approval requests.
  ARGS+=(-c 'approval_policy="never"')
fi
if [[ $WORKTREE -eq 1 ]]; then ARGS+=(--worktree); fi
for img in "${IMAGES[@]:-}"; do [[ -n "$img" ]] && ARGS+=(--image "$img"); done
if [[ $RESUME -eq 1 ]]; then ARGS+=(resume --last); fi

START=$(date +%s)
RC=0
CHILD=0
cleanup() { [[ $CHILD -gt 0 ]] && kill "$CHILD" 2>/dev/null || true; }
trap 'cleanup; exit 130' INT TERM

# Prompt goes in on stdin so quoting in the task text never breaks the command line.
printf '%s' "$PROMPT" | codex "${ARGS[@]}" - > "$RUN_DIR/events.jsonl" 2> "$RUN_DIR/stderr.log" &
CHILD=$!
( sleep "$TIMEOUT_SECS"; kill "$CHILD" 2>/dev/null ) &
WATCHDOG=$!
wait "$CHILD" || RC=$?
kill "$WATCHDOG" 2>/dev/null || true
wait "$WATCHDOG" 2>/dev/null || true
END=$(date +%s)
TIMED_OUT=0
if [[ $RC -eq 143 || $RC -eq 137 ]]; then TIMED_OUT=1; RC=124; fi
[[ -f "$RUN_DIR/last-message.md" ]] || : > "$RUN_DIR/last-message.md"

cat > "$RUN_DIR/meta.json" <<JSON
{
  "mode": "$MODE",
  "model": "$MODEL",
  "cwd": "$WORKDIR",
  "worktree": $WORKTREE,
  "resume": $RESUME,
  "rc": $RC,
  "timed_out": $TIMED_OUT,
  "duration_s": $((END - START)),
  "prompt": "$RUN_DIR/prompt.md",
  "last_message": "$RUN_DIR/last-message.md",
  "events": "$RUN_DIR/events.jsonl",
  "stderr": "$RUN_DIR/stderr.log"
}
JSON

echo "$RUN_DIR/meta.json"
if [[ $TIMED_OUT -eq 1 ]]; then exit 124; fi
if [[ $RC -ne 0 ]]; then exit 1; fi
exit 0
