---
name: contributing-to-open-source
description: Use when contributing to an open-source project you do not maintain, with an AI assistant doing part of the work. Applies to picking an issue to work on, checking whether someone already took it, preparing a bug fix for an upstream repository, writing the pull request, commenting on an issue, or answering maintainer review. GitHub-focused; the checks work for any public repository reachable with gh.
license: MIT
compatibility: Scripts need bash, git, jq and an authenticated GitHub CLI (gh).
metadata:
  author: Álvaro Solís Pascual
  version: 1.0.0
---

# Contributing to open source

## Overview

A contribution gets merged when it fixes a real problem nobody else is fixing, follows the
project's rules (AI rules included), proves what it claims, and a human read every word first.

**Core rule: nothing is published (fork push, PR, issue comment, review reply) until the human
contributor has read it and said yes.** The assistant prepares; the human publishes.

## When not to use

Your own repositories, or internal repositories where the team's own process applies.

## Process

### 1. Check the issue is free

Run `scripts/check_issue_claims.sh OWNER/REPO NUMBER`. It looks at assignees, pull requests that
reference the issue in its timeline, pull requests whose text mentions `#NUMBER`, and comments that
claim it.

- `linked:pr` / `-linked:pr` search filters only see PRs formally linked to the issue. A PR that
  just says "fixes #123" in a comment is invisible to them. Do not use them alone.
- Open PR, assignee, or a recent "I'll take this" → pick another issue, or ask in the issue first.
- Closed, unmerged PR → read why. A maintainer may have rejected that approach.
- Entries marked `= you` are your own claim or PR: continue that work, do not start a second issue.
- Many candidates? Shortlist by labels (bug, good first issue, help wanted), no assignee and
  recent maintainer activity, then run the claim check on each one in the shortlist.
- A `--limit` result is a sample, not the universe. Compare with the total count before saying
  "these are all". A section that says `ERROR` means unknown, not free.

### 2. Read the rules where they actually live

Run `scripts/check_contribution_rules.sh OWNER/REPO`. Rules can sit in the repository, in the
organization's `.github` repository, or in an org-wide repository (for example `ORG/ORG`).

Look for: AI policy and how to disclose, CLA or DCO (and the bot that enforces it), PR template,
changelog rules. The script shows matching lines only: open and read the AI policy and the
contributing guide in full. Its last section lists recent merged PRs: copy their title format and
note how fast outside contributions get merged.

**An AI policy missing from CONTRIBUTING.md is not proof there is none.** Check the org level.

### 3. Reproduce on the default branch

Reproduce through the real entry point described in the issue (their example, their command),
not only through a unit test you wrote. If it does not reproduce, say so in the issue instead of
guessing a fix. If the real entry point needs something you cannot reach (a third-party server,
paid service, specific hardware), say in the test plan what was not reproduced and which test
covers it instead.

### 4. Failing test first, minimal change

- Write the test, watch it fail on the default branch, then fix.
- Prove it: `scripts/prove_fail_first.sh BASE_REF "TEST_COMMAND" FIXED_FILE...` swaps only the
  fixed files back to the base version, runs the test (must fail), restores them and runs it again
  (must pass). List the source files of the fix, never the test files; new or uncommitted tests
  stay in place.
- Add a guard test for behaviour that must not change. It passes before and after; that is its job.
- Change only what the issue needs. No drive-by refactors, renames or formatting.

### 5. Run the project's checks locally

- Read what a target does before running it. `make ci`, `npm test` or similar may update
  dependencies, rewrite lock files, or need services. Run the pieces one by one if so.
- Read the CI workflow matrix. Projects often test the oldest and newest allowed dependency
  versions; code that passes locally on the newest can fail to even load on the oldest. In test
  helpers and fakes, copy the signatures the existing tests already use.
- Separate what you broke from what was already broken: run any failing check on the base branch
  too. A test that fails sometimes is "intermittent (3 of 5 runs)", not "fails".
- Never edit an existing test to make it pass unless the issue changes that behaviour.

### 6. Write the pull request

Use `references/pull-request-template.md`. Follow the repository's template and title format over
it. Link the issue (`Fixes #N`). The test plan lists only what you ran, with the result. If the
policy asks, disclose AI use and its extent; with no policy, a one-line note is still the safe default.
Every sentence must be true when it is published: if the assistant drafted "I ran the tests", the
human runs them first or the sentence changes.

### 7. Human review before publishing

Show the human the diff, the PR text and the commands' output. Check the text and diff for secrets,
local paths, internal names and any data from an employer or client. Publish only after a yes,
and publish exactly what was approved.

### 8. After opening

Watch CI. Answer review on the same branch. Replies drafted by AI follow the same disclosure rule.
Keep the scope the maintainer agreed to.

## Quick reference

| Step | Command or check | Done when |
|---|---|---|
| Free issue | `check_issue_claims.sh` | No open PR, assignee or recent claim |
| Rules | `check_contribution_rules.sh` + last merged PRs | AI, CLA/DCO, template, changelog known |
| Reproduce | Issue's own example on default branch | Same wrong output seen |
| Prove | `prove_fail_first.sh` | `PROVEN` |
| Checks | Project targets, read first | Green, or pre-existing failures named |
| Publish | Human reads everything | Explicit yes |

## Rationalizations

| Excuse | Reality |
|---|---|
| "CONTRIBUTING doesn't mention AI, so no disclosure" | AI policies often live at org level. Check `ORG/.github` and `ORG/ORG`. |
| "`-linked:pr` shows nothing, the issue is free" | Mentions are not links. Check timeline cross-references. |
| "The list I got is the full list" | A `--limit` or `head` result is a sample. |
| "`make ci` is the official check, just run it" | It may update dependencies. Read it first. |
| "The new test passes, so the fix works" | Only if it failed without the fix. |
| "It passes locally, CI will pass" | CI may run the oldest allowed dependencies. Read the matrix. |
| "It's tiny and obviously right, publish it" | The human reads it first. Every time. |

## Red flags

- About to push, comment or open a PR without an explicit yes on that exact text.
- A test plan item you did not run.
- The diff touches files the issue does not need.
- Starting work without running the claim check.
