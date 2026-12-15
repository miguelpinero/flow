#!/usr/bin/env bash
# Offline integration test. Never invokes a real coding agent.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/evals"
cp -R "$root/skills" "$tmp/"
cp -R "$root"/evals/{demo,scenarios,chains,*.sh,compare.py} "$tmp/evals/"
export TMPDIR="$tmp" PATH="$tmp:$PATH" EVAL_EFFORT=medium
unset EVAL_CHAIN_DIR EVAL_SKILLS EVAL_ROUND
cat > "$tmp/codex" <<'STUB'
#!/usr/bin/env bash
set -eu
[[ "$*" == *'-m gpt-6.3-astra'* && "$*" == *'model_reasoning_effort="medium"'* ]] || exit 21
[[ "$*" != *'exec resume'* || "$*" == *'fixture-id'* ]] || exit 22
[[ ! -f expected.md ]] || exit 23
case "${EVAL_ROUND:-}" in
  */bare) [[ ! -d .agents && "$*" != *'Use the flow skill'* ]] || exit 24 ;;
  */v1) grep -q 'Three build' .agents/skills/flow/SKILL.md ;;
  *) grep -q 'adaptive' .agents/skills/flow/SKILL.md ;;
esac
[[ -z "${SIMULATE_ERROR:-}" ]] || exit 29
while [[ "$1" != -o ]]; do shift; done
echo 'fixture' > "$2"
echo 'warning before JSON'
echo '{"type":"thread.started", "thread_id": "fixture-id"}'
echo '{"type":"turn.completed","usage":{"input_tokens":12,"output_tokens":5}}'
STUB
chmod +x "$tmp/codex"
cd "$tmp"
for f in evals/*.sh; do bash -n "$f"; done
for dir in evals/chains/*; do
  test -s "$dir/expected.md"
  evals/run-chain.sh "${dir##*/}" codex:gpt-6.3-astra >/dev/null
done
for dir in evals/scenarios/*; do
  evals/run.sh "${dir##*/}" review codex:gpt-6.3-astra >/dev/null
done
if SIMULATE_ERROR=1 evals/run-chain.sh risk codex:gpt-6.3-astra >/dev/null; then exit 30; fi
for i in 1 2 3 4; do
  code=0
  (mkdir -p "$tmp/probe/.git" && cd "$tmp/probe" && bun run "$tmp/evals/chains/four-attempts/verify.ts") || code=$?
  [[ "$code" == "$((i < 4))" ]]
done
if bun run evals/chains/unchanged-retry/verify.ts; then exit 31; fi
# Use the original checkout only as a read-only source for the v1 archive.
python3 - "$root" <<'PY'
from pathlib import Path
import json, sys
sys.path.insert(0, 'evals')
import compare
repo = sys.argv[1]
sys.argv = ['compare', '--case','resume-proof','--repeat','1','--execute']
compare.main(repo)
rows = [json.loads(line) for line in next(compare.HERE.glob('results/compare-*/metrics.jsonl')).read_text().splitlines()]
assert [r['variant'] for r in rows] == ['bare','v1','v2']
assert all(r['usage']['input_tokens']==24 and not r['exit_code'] for r in rows)
PY
echo 'Offline runner tests passed'
