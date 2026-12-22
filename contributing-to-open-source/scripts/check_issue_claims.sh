#!/usr/bin/env bash
# Reports whether an open-source issue is already taken, before you start working on it.
# Usage: check_issue_claims.sh OWNER/REPO ISSUE_NUMBER
# Needs: gh (authenticated), jq.
# Every section prints "none" when it finds nothing and "ERROR" when the call failed,
# so an empty result is never mistaken for a failed search.
set -uo pipefail

repo="${1:?usage: check_issue_claims.sh OWNER/REPO ISSUE_NUMBER}"
issue="${2:?usage: check_issue_claims.sh OWNER/REPO ISSUE_NUMBER}"
me="$(gh api user --jq .login 2>/dev/null || echo "")"
errors=0

# Prints the lines given on stdin, tagging the authenticated user's own entries, or "none".
show() {
  local out; out="$(cat)"
  if [ -z "$out" ]; then echo "  none"; return; fi
  if [ -n "$me" ]; then out="$(printf '%s\n' "$out" | sed "s/\[$me\]/[$me = you]/")"; fi
  printf '%s\n' "$out"
}

echo "== Issue (you are: ${me:-unknown})"
gh issue view "$issue" -R "$repo" --json number,title,state,assignees,labels,createdAt \
  --jq '"#\(.number) \(.state) · \(.title)\n  created \(.createdAt[0:10]) · assignees: \([.assignees[].login] | join(", ") | if . == "" then "none" else . end) · labels: \([.labels[].name] | join(", "))"' \
  || { echo "  ERROR: could not read the issue"; exit 1; }

echo "== Pull requests that reference it (timeline cross-references)"
# A PR that only mentions the issue is not "linked", so `linked:pr` filters miss it.
if out="$(gh api "repos/$repo/issues/$issue/timeline" --paginate \
  --jq '.[] | select(.event == "cross-referenced" and .source.issue.pull_request != null)
        | "  #\(.source.issue.number) \(.source.issue.state) merged=\(.source.issue.pull_request.merged_at != null) [\(.source.issue.user.login)] \(.source.issue.repository.full_name // "") \(.source.issue.title)"')"; then
  printf '%s' "$out" | sort -u | show
else echo "  ERROR: timeline call failed"; errors=$((errors + 1)); fi

echo "== Pull requests whose text mentions #$issue (search)"
if out="$(gh search prs --repo "$repo" "#$issue" --json number,state,title,author \
  --jq '.[] | "  #\(.number) \(.state) [\(.author.login)] \(.title)"')"; then
  printf '%s' "$out" | show
else echo "  ERROR: search failed"; errors=$((errors + 1)); fi

echo "== Comments that claim it (phrase match; skim the thread if it is long)"
claim='(?i)(i.?d (like|love|want) to (work|take|try|tackle|fix)|i (would|could|can) (work|take|try|fix)|i.?ll (take|work|pick|submit|open|send|fix)|can i (take|work|try)|assign (it |this )?(to )?me|working on (it|this)|i.?m on it|i.?m working|picking (it|this) up|i.?ll have a pr|pr (is )?(coming|incoming|on the way))'
# The pattern has no quotes or backslashes, so it can sit inside the jq string literal.
if out="$(gh api "repos/$repo/issues/$issue/comments" --paginate \
  --jq ".[] | select(.body | test(\"$claim\")) | \"  \(.created_at[0:10]) [\(.user.login)] \(.body | gsub(\"\\n\"; \" \") | .[0:160])\"")"; then
  printf '%s' "$out" | show
else echo "  ERROR: comments call failed"; errors=$((errors + 1)); fi

echo "== Verdict"
if [ "$errors" -gt 0 ]; then
  echo "  UNKNOWN: $errors check(s) failed. Fix access and run again before deciding."
else
  echo "  Free only if: no assignee, no open PR above, no recent claim above, and no closed PR you have not read."
  echo "  Entries marked '= you' are yours: continue that work instead of starting a second one."
fi
