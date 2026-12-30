Run the adversarial review and the CI review script. Post each result as a PR
comment. Verify acceptance criteria. Hand off to human when complete.

## Layer 1: Adversarial review

When the skill `adversarial-review` is absent from `~/.claude/skills/`, stop and
tell the user. Never skip Layer 1.

1. Run the skill `adversarial-review` on the head commit. Record kind:
   `pull-request`.
2. The author folds each finding that Fable and Opus both confirm (amend, push).
   A finding that they still dispute goes to the owner in Central.
3. Both reviewers confirm the new head. Record it with
   `~/.claude/skills/adversarial-review/scripts/review-record write`.
4. Post the record as a PR comment via `gh pr comment`. Print it with
   `~/.claude/skills/adversarial-review/scripts/review-record show`.

## Layer 2: CI review script

1. Run: `mise run review` (calls `scripts/ci-review.sh`)
2. For each suggestion, either fix it or dismiss it with evidence:
   - Actionable → fix, amend commit, push
   - Dismissed → explain why with reference to authoritative source
3. Post results as a PR comment via `gh pr comment`.
4. After an amend, go back to Layer 1, steps 3 and 4: a confirm round and a new
   record.

## Acceptance criteria verification

1. Fetch the issue: `gh issue view N` — extract acceptance criteria checklist.
2. Check each criterion against the diff.
3. Post a verification summary as a PR comment (pass/fail per criterion).

## Hand off

Report PR is ready for human merge review once:

- Fable and Opus approve the same head, and it is the head of the pull request:
  `~/.claude/skills/adversarial-review/scripts/review-record check --kind pull-request <head SHA>`
  passes
- the CI review passes
- all acceptance criteria are verified
