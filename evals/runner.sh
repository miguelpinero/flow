# Shared by both runners. EVAL_SKILLS=none is the no-Flow control.
install_skills() {
  local target=".claude" source="${EVAL_SKILLS:-$root/skills}"
  [[ "$model" == codex* ]] && target=".agents"
  [[ "$source" != none ]] || return 0
  mkdir -p "$target"
  cp -R "$source" "$target/skills"
  echo "$target/" >> .git/info/exclude
}

run_codex() {
  local prompt="$1" kind="$2"
  local args=(exec)
  [[ "$kind" != resume ]] || args+=(resume)
  [[ "$kind" != single ]] || args+=(--ephemeral)
  args+=(--json -c 'sandbox_mode="workspace-write"' -c sandbox_workspace_write.network_access=true)
  [[ "$model" != codex:* ]] || args+=(-m "${model#codex:}")
  [[ -z "${EVAL_EFFORT:-}" ]] || args+=(-c "model_reasoning_effort=\"$EVAL_EFFORT\"")
  args+=(-o "$out.md")
  [[ "$kind" != resume ]] || args+=("$session")
  codex "${args[@]}" "$prompt" < /dev/null > "$out.log" 2>&1
  [[ -s "$out.md" ]] || { echo "missing Codex response" >&2; return 1; }
}

# Read structured events only. CLI warnings may precede JSON.
thread_id() {
  python3 - "$1" <<'PY'
import json, sys
for line in open(sys.argv[1]):
    try:
        event = json.loads(line)
    except ValueError:
        continue
    if event.get("thread_id"):
        print(event["thread_id"])
        break
else:
    sys.exit("no Codex session id found")
PY
}
