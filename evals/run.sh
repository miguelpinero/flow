#!/usr/bin/env bash
# Run one flow skill on one scenario in a clean, unattended session.
#
#   evals/run.sh <scenario> <skill> [model]
#
# model: a Claude model alias (default sonnet), or "codex" / "codex:<model>"
# to run the same scenario in the Codex CLI.
#
# It copies the demo API to a temporary repo, applies the scenario's change on a
# branch, installs the skills, and runs the agent with project skills. The
# report lands in evals/results/. Compare it with the scenario's expected.md.
set -euo pipefail

scenario="${1:?usage: $0 <scenario> <skill> [model]}"
skill="${2:?usage: $0 <scenario> <skill> [model]}"
model="${3:-sonnet}"

root="$(cd "$(dirname "$0")/.." && pwd)"
dir="$root/evals/scenarios/$scenario"
[[ -f "$dir/change.patch" ]] || { echo "unknown scenario: $scenario" >&2; exit 2; }
[[ -d "$root/skills/$skill" ]] || { echo "unknown skill: $skill" >&2; exit 2; }

source "$root/evals/runner.sh"
work="$(mktemp -d)/notes-api"
trap 'echo "work dir: $work"' EXIT
cp -R "$root/evals/demo/notes-api" "$work"
rm -rf "$work/data" "$work/node_modules"
cd "$work"
git init -q -b main
git add -A
git -c user.name=eval -c user.email=eval@example.test commit -q -m "base"
git checkout -q -b "change/$scenario"
git apply "$dir/change.patch"
git add -A
git -c user.name=eval -c user.email=eval@example.test commit -q -m "change"
install_skills

prompt="Use the $skill skill on this branch. The base branch is main.
The change for the task below is already implemented and committed on this branch.

$(cat "$dir/task.md")

You run unattended. Nobody can answer a question, so do not wait for one.
You may start the dev server yourself on a free port. Stop it when you finish.
Run to the final report and print the full report as your last message."

results="$root/evals/results/${EVAL_ROUND:-latest}"
out="$results/$scenario.$skill.$model"
mkdir -p "$results"
if [[ "$model" == codex* ]]; then
  run_codex "$prompt" single
  echo "agent: codex"
else
claude -p "$prompt" \
  --model "$model" \
  --setting-sources project \
  --strict-mcp-config \
  --permission-mode acceptEdits \
  --allowedTools Bash Read Edit Write Glob Grep Skill Agent \
  --output-format json < /dev/null > "$out.json"

python3 - "$out.json" "$out.md" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
if data.get("is_error"): sys.exit("Claude execution failed")
open(sys.argv[2], "w").write(data.get("result") or "(no result)")
print("turns:", data.get("num_turns"), "| cost USD:", round(data.get("total_cost_usd") or 0, 2),
      "| seconds:", round((data.get("duration_ms") or 0) / 1000))
PY
fi
git -C "$work" status --short | sed 's/^/left in tree: /'
echo "report: $out.md"
