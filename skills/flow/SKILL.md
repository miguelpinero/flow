---
name: flow
description: Take a ticket, bug or feature from request to verified change. Use for end-to-end implementation with explicit scope, risk-based approvals and reproducible evidence. For review alone use review.
argument-hint: "TICKET-123 | task [guided|adaptive|autonomous] [full]"
---

# Flow

Keep one principal agent responsible for understanding, implementation, proof
and the final answer. Load `evidence`. Success means every requested outcome
has current proof and no unresolved required check or material finding remains.
Report partial work honestly. Only the user can waive a finding.

## Establish authority

Read the request, repo instructions, `.flow/profile.md` and `.flow/proof.md`
when present. Discover missing facts locally. Onboarding is optional.
Choose autonomy from explicit instructions, then profile, then adaptive.
An explicit approval requirement always applies. For legacy profiles without
an autonomy field and existing v1 runs, preserve guided unless explicitly changed.

| Mode | When to pause |
|---|---|
| guided | Show the full plan, checks, choices and recommendation. Wait for a clear yes before editing code, tests or config (Gate A). |
| adaptive | Proceed on clear, reversible work. Before risky work such as permission changes, destructive migrations or ambiguous product behavior, get approval for the specific decision unless already granted. |
| autonomous | Resolve implementation choices within granted scope. Finish independent work without routine questions. Report unresolved decisions and blocked outcomes. |

Legacy `autopilot` means guided approval followed by autonomous execution.
No mode grants new permissions. Never silently expand scope, change a requested
contract, choose unresolved access or data-loss policy, expose secrets, or
perform unapproved destructive or external actions. Ask only for missing
authority or decisions that materially affect the outcome. In unattended work
leave dependent steps undone and explain what is needed.

Check branch, base, divergence, staged, unstaged and untracked work. Never
implement on the base branch or switch/create branches without authorization.
Protect user changes. Continue around unrelated edits, pause on conflicting
work. Use a safe task slug under `.flow/runs/`, locally excluded via
`.git/info/exclude` if needed. Keep this metadata out of the product diff.

## Understand and plan

Use `explore` in context. Keep `task.md` as a short living record of the
request, branch and base revision, given and inferred criteria, non-goals,
permissions, mode, risks, approach, and a check per criterion. Record actual
approval and its scope when required. For complex work track milestones,
dependencies, decisions and unresolved questions. Update the user on material
discoveries and changes of direction. Avoid repeating internal checklists.

Scale effort to uncertainty, reversibility and impact. Legacy `light` favors
a short plan for low risk, `standard` adapts, `full` considers every review
lens and proof step, explaining exclusions. Size never weakens required proof.
Challenge assumptions for risky changes. Delegate only when allowed and useful
for independent research, isolated checks or fresh review. Give each helper
one question, relevant context, permissions and expected evidence. Validate
its findings. Keep dependent work together and avoid concurrent writers.

## Implement and verify

Before editing, capture relevant baseline checks and their inputs under
`evidence/`. For behavior changes reproduce the problem or write a failing
test first when feasible. Make small coherent edits. Revise tactics, files
and tests as evidence changes. Document why. Reopen approval only for changes
to approved boundaries or a newly required decision.

Follow the repo proof ladder and cover these applicable checks:

- Run changed tests, relevant regressions, lint and type checks where available.
- New or changed tests: `can-it-fail` in isolation.
- HTTP behavior: `prove-it` with real requests and state checks.
- Design supplied: `design-check`. Requested walkthrough: `manual-test`.
- Always `review` the final diff, including new files.

Checkers report the change as found. Only the implementation phase repairs it.
Preserve the first failure. For failed checks or high/blocking findings,
diagnose, repair in scope, then **rerun every applicable check** on the
new version. Use `evidence` for invalidation and counts. Keep concise commands,
observations and version identifiers in `evidence/`. Combine related checks.

Continue while attempts yield measurable progress, eliminate a hypothesis
or uncover new evidence. Record the observation and next hypothesis. Change
strategy when it stalls. Stop retrying when no useful alternative remains,
an agreed budget is exhausted, or a real dependency or permission blocks it.
Finish independent work. Report the limiting fact and remaining gaps.

## Resume and deliver

On interruption compare task, authority, approval, branch, base, HEAD and
content fingerprints with the recorded run. Reuse only matching evidence.
If uncertain, recheck. Read legacy brief.md, plan.md, baseline.md and checks/
as history. Never infer approval from files alone. Separate unrelated runs.

Write `report.md` with the evidence counts and table, baseline failures,
changes, open findings, decisions and review priorities. Link supporting proof.
Honor the PR text preference (always, ask, never) and explicit requests via
`describe-pr`. With no preference ask when interactive. Never publish a PR
as part of generating text.

Leave the diff for review (Gate B). Explicit task instructions take precedence
over commit preferences. Otherwise default to never, wait for permission
with ask, or proceed with authorized auto. Commit only verified task changes
after reporting, excluding unrelated files. An explicit leave-uncommitted
request overrides auto. Push only when explicitly authorized for a named
PR branch. Verify the remote and target, never force push or push to base.
Keep the user's configured Git identity. Never add co-author trailers,
agent signatures or AI attribution to commits or PR text. Inspect the full
commit message before pushing. Stop if a hook inserts attribution. Do not
rewrite existing history. Apply these limits to every delegated task.
