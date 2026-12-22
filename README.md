# contributing-to-open-source

An [Agent Skill](https://agentskills.io) for contributing to open-source projects you do not
maintain, with an AI assistant doing part of the work.

It covers the parts that usually go wrong:

- starting on an issue someone else already has a pull request for;
- missing the project's AI policy because it lives at organization level, not in CONTRIBUTING;
- claiming a fix works without showing the test failed before it;
- running the project's CI target without knowing it updates dependencies;
- publishing text or code that no human read first.

## Contents

```
contributing-to-open-source/
  SKILL.md                              the process, quick reference, rationalizations, red flags
  references/pull-request-template.md   PR body and AI disclosure examples
  scripts/check_issue_claims.sh         is the issue already taken?
  scripts/check_contribution_rules.sh   where are the rules (AI policy, CLA/DCO, template)?
  scripts/prove_fail_first.sh           does the test fail without the fix and pass with it?
```

The scripts need bash, git, jq and an authenticated [GitHub CLI](https://cli.github.com).
They only read from GitHub; `prove_fail_first.sh` changes the listed files in your working tree
for the duration of the run and restores them on exit.

## Install

Copy the `contributing-to-open-source/` folder into your agent's skills directory, for Claude Code
that is `.claude/skills/` in your home directory (all projects) or in a project (that project only).

## Use

Ask the assistant to find an issue to work on, or to prepare a fix for one, in a repository you
do not maintain. The skill keeps a human in the loop: nothing is pushed, commented or opened
without your explicit yes.

You can also run the scripts on their own:

```bash
scripts/check_issue_claims.sh OWNER/REPO 123
scripts/check_contribution_rules.sh OWNER/REPO
scripts/prove_fail_first.sh origin/main "pytest tests/test_parser.py -k test_escape" src/parser.py
```

## How it was made

Written with an AI coding assistant (Claude Code) and reviewed by the author. It was tested the
way it asks you to work: agents were run on real issues without the skill first, their mistakes were
written down, and the skill was checked against the same tasks afterwards.

## License

MIT
