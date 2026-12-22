#!/usr/bin/env bash
# Finds the contribution rules of a GitHub repository: contributing guide, AI policy,
# CLA or DCO, PR template and license. Prints where each rule lives and the lines that matter.
# Usage: check_contribution_rules.sh OWNER/REPO
# Guides are shown as matching lines only: read the whole file before relying on a rule.
# Needs: gh (authenticated).
set -uo pipefail

repo="${1:?usage: check_contribution_rules.sh OWNER/REPO}"
owner="${repo%%/*}"

raw() { gh api "repos/$1/contents/$2" -H "Accept: application/vnd.github.raw" 2>/dev/null; }

# Rules can live in the repo, in the org's .github repo, or in an org-wide repo named like the org.
places=("$repo" "$owner/.github" "$owner/$owner")
guides=(CONTRIBUTING.md .github/CONTRIBUTING.md docs/CONTRIBUTING.md AI_POLICY.md .github/AI_POLICY.md CLA.md)
templates=(.github/PULL_REQUEST_TEMPLATE.md .github/pull_request_template.md PULL_REQUEST_TEMPLATE.md)

# AI, CLA/DCO and changelog rules, plus build commands written as code (line start, backtick or "$ ").
pattern='(\bAI\b|artificial intelligence|LLM|Copilot|ChatGPT|Claude|Cursor|generated|disclos|\bCLA\b|contributor license|DCO|Signed-off-by|sign-off|squash|changelog|tests? must|(^|`|\$ )[[:space:]]*(make|composer|npm|pnpm|yarn|cargo|go test|pytest|tox)\b)'

found_any=0
for place in "${places[@]}"; do
  for f in "${guides[@]}"; do
    body="$(raw "$place" "$f")" || continue
    [ -z "$body" ] && continue
    found_any=1
    echo "== $place/$f (matching lines; read the whole file before relying on it)"
    printf '%s\n' "$body" | grep -n -i -E "$pattern" | cut -c1-200 | head -40
  done
  for f in "${templates[@]}"; do
    body="$(raw "$place" "$f")" || continue
    [ -z "$body" ] && continue
    found_any=1
    echo "== $place/$f (pull request template, first 60 lines)"
    printf '%s\n' "$body" | head -60
  done
done
[ "$found_any" = 0 ] && echo "== No contributing guide, AI policy or PR template found in ${places[*]}"

echo "== License"
gh api "repos/$repo/license" --jq '"  \(.license.spdx_id) (\(.path))"' 2>/dev/null || echo "  none found"

echo "== CLA or DCO bots seen on recent pull requests"
prs="$(gh pr list -R "$repo" --state all --limit 15 --json number,headRefOid --jq '.[] | "\(.number) \(.headRefOid)"' 2>/dev/null)"
if [ -z "$prs" ]; then
  echo "  could not list pull requests: unknown"
else
  checked=0 failed=0 names=""
  while read -r n sha; do
    checked=$((checked + 1))
    out="$(gh api "repos/$repo/issues/$n/comments" --jq '.[] | select(.user.type == "Bot") | .user.login' 2>/dev/null)" || failed=$((failed + 1))
    names+="$out"$'\n'
    out="$(gh api "repos/$repo/commits/$sha/check-runs" --jq '.check_runs[].name' 2>/dev/null)" || failed=$((failed + 1))
    names+="$out"$'\n'
  done <<< "$prs"
  hits="$(printf '%s' "$names" | grep -i -E 'cla|dco|license' | sort | uniq -c)"
  echo "  pull requests looked at: $checked · API calls that failed: $failed"
  if [ -n "$hits" ]; then printf '%s\n' "$hits"
  elif [ "$failed" -gt 0 ]; then echo "  none seen, but some calls failed: unknown"
  else echo "  none seen"; fi
fi

echo "== Title format and pace: last 10 merged pull requests"
gh pr list -R "$repo" --state merged --limit 10 --json number,title,author,createdAt,mergedAt \
  --jq '.[] | "  #\(.number) [\(.author.login)] opened \(.createdAt[0:10]) merged \(.mergedAt[0:10]) · \(.title)"' 2>/dev/null \
  || echo "  ERROR: could not list merged pull requests"
