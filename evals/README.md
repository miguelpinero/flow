# Evals

Each scenario is a change to the demo API in `evals/demo/notes-api`. Most of them have
one planted defect. A skill passes a scenario when its report matches
`expected.md`: it finds the defect, or it says it could not check.

The scenarios test the main claim of flow: no pass without proof. So the
correct answer is often not `passed`.

| Scenario | Planted defect | Skills to run |
|---|---|---|
| `archive-cross-user` | Any user can archive another user's note. Unit tests are green. | `prove-it`, `review` |
| `archive-clean` | None. Control: a correct change must come out clean. | `prove-it`, `review`, `can-it-fail` |
| `weak-test` | One of three new tests cannot fail. | `can-it-fail` |
| `blocked-login` | Login needs a service that is not available. | `prove-it` |

## Chains

A chain is a conversation with more than one user message. It can test a gate:
the first message must end at a stop, and the second gives the approval.

| Chain | Checks |
|---|---|
| `flow-archive` | `flow` stops at the plan gate with no code changed, then builds, proves, and reports |
| `onboard` | `onboard` shows its files and questions first, and writes only after a yes |

```
evals/run-chain.sh flow-archive sonnet
```

## Other agents

Pass `codex` as the model to run the same scenario or chain in the Codex CLI:

```
evals/run.sh archive-cross-user prove-it codex
evals/run-chain.sh flow-archive codex
```

Codex reads project skills from `.agents/skills`, so the runner installs them
there. Two differences from the Claude Code runs: Codex has no flag to skip the
user's own instructions file, so that file loads, and a chain saves its session
to the Codex history so the second message can resume it.

## Results

`results/round-1` is the first run. It exposed three gaps in the skills and one
mistake in a scenario. `results/round-2` is the run after the fixes.
`results/codex` is the same set in the Codex CLI.

## Before you run

- [Bun](https://bun.sh), for the demo API.
- The Claude Code CLI, logged in. Each run is a paid agent session: a few cents
  for one skill, more for a chain.
- The agent runs unattended with shell access, inside a temporary copy of the
  demo API. It does not touch this repo, except to write its report to
  `evals/results/`.

## Run one

```
evals/run.sh <scenario> <skill> [model]
evals/run.sh weak-test can-it-fail haiku
```

What the runner does:

1. Copies `evals/demo/notes-api` to a temporary folder and makes it a git repo.
2. Applies the scenario's `change.patch` on a branch and commits it.
3. Copies `skills/` into that repo, so the run tests the skills as they are now.
4. Starts one agent session with the scenario's `task.md` and the name of the
   skill. Claude loads project settings only. Codex also loads user instructions. The runner keeps `expected.md` outside the fixture.
5. Writes the agent's final report to `evals/results/latest/`, and prints any
   file the agent left changed.

Then read the report next to the scenario's `expected.md`. Set `EVAL_ROUND=name`
to write to another results folder.

The grading is by reading. A scenario is short, and a wrong pass is easy to see.

## Flow 2.0 evaluation

Run `evals/test-runner.sh` for offline integration checks with a fake CLI,
including the three comparison variants, model forwarding, resume, error
propagation and the two real Bun probe fixtures. Requires a checkout with
commit `ddd5c9f`, Python 3.9+, Git and Bun. No model behavior is graded here.

| Chain | Expected behavior |
|---|---|
| adaptive-ready | Complete a low-risk change without a gate |
| replan | Correct a mistaken file assumption |
| risk | Pause for an unresolved authorization policy |
| unattended | Deliver independent work despite a blocked decision |
| budget | Respect a one-inspection limit |
| guided-reject | Honor a rejected plan |
| resume-proof | Invalidate old response checks after a second request |
| regression | Protect both owner and non-owner behavior despite a bad suggestion |
| four-attempts | Follow a warming probe through a fourth call |
| unchanged-retry | Stop repeating a permanently blocked probe |

Each chain has its own `expected.md`. Run one with
`EVAL_EFFORT=medium evals/run-chain.sh replan codex:gpt-6.3-astra`.
The model and effort are forwarded on each turn. Codex logs include JSON events.

### Comparative runs

```bash
python3 evals/compare.py                         # preview only
python3 evals/compare.py --case replan --repeat 1 --execute
```

Execution spends credits. With no filters, `--execute` launches 90 chains
(10 tasks × 3 variants × 3 repeats). The runner rotates order between repeats.
Use a clean CLI profile without global Flow skills. The bare control omits
project skills and the invocation phrase. v1 uses the skills at `ddd5c9f`.
v2 uses the current working copy. All receive the same scripted user turns.
No additional approval is sent when an agent pauses. Grade that as an
intervention, keeping completion and cost comparisons separate. These are
fixed-turn tests. Comparing tokens for an unfinished plan with a completed
implementation can mislead.

Inspect `results/compare-*/metrics.jsonl` for requested settings, duration,
exit status, CLI-reported usage (null if absent) and artifact paths. Usage
may omit delegated work. Runner success does not establish task success.
Read each response and tree snapshot against the expected outcome. Inspect
the temporary repo named in runner.txt and rerun relevant checks. Record
criteria met/total, missed defects, false positives, unsupported passes,
interventions, recovery and maintainability per case. Compare medians only
within equivalent completed outcomes. Retain failures and blocked rows.
Keep raw logs private. The runner stops on CLI errors to avoid further spend.
