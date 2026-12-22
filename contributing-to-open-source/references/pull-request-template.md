# Pull request template

Use the repository's own template and title format when it has one. This is the fallback, and a
checklist of what a good upstream PR carries.

## Title

Follow the format of recently merged PRs (for example `[Component] Short imperative summary`).
Say what changes for the user, not how.

## Body

```markdown
## Summary

<One or two sentences: what was wrong, from the user's point of view.>

<Cause, in one short paragraph: where it happens and why.>

<The change, and anything it deliberately does not change.>

Fixes #<issue>

## Test plan

- [x] New test `<name>` fails on `<base branch>` and passes with this change
- [x] Guard test `<name>` passes before and after (behaviour that must not change)
- [x] `<suite or class>`: <N> tests pass
- [x] `<static analysis / linter>`: clean
- [x] Reproduced with the example from the issue: <input> → <output before> / <output after>

<Pre-existing failures, if any: "<test> also fails on <base branch> (intermittent, 3 of 5 runs),
unrelated to this change.">

## AI disclosure

<Follow the project's or organization's policy wording if it has one.>
```

## AI disclosure examples

Match the extent honestly. Pick the one that is true.

- *Mostly AI, human reviewed:* "This change was prepared with an AI coding assistant (analysis,
  fix and tests). I reviewed the diff, ran the test plan above and take responsibility for it."
- *Human written, AI assisted:* "I wrote this change; an AI assistant helped review it and draft
  this description."
- *AI drafted reply in review:* "Reply drafted with an AI assistant and checked by me."

## Before publishing

- Every ticked item was run, and its result is the one written.
- No secrets, tokens, local paths, internal hostnames, or employer or client data in the diff,
  the description, or the commit messages.
- Commit author email is one you are happy to make public (GitHub's noreply address works).
- The human contributor has read the final text and said yes.
