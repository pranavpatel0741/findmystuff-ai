#!/usr/bin/env bash
# Checks a running demo, the local Docker one (http://localhost:3080) or the
# hosted one, against docs/DEMO-ACCOUNTS.md: every account signs in with its
# role, the desks and their staff are right, a student is refused the
# desk's pages, and the demo items and the students' claims are where the
# doc says. It only reads: it changes no data and calls no model, so it
# needs no Gemini key and costs nothing. Unlike G6 it signs in, so it needs
# an accounts sheet.
#
#   scripts/check_demo.sh <web address> [<accounts sheet>]
#
# <accounts sheet>: deploy/azure/demo-accounts.local.md by default (made
# by deploy/local/up.sh, or by deploy/azure/setup.sh for the hosted demo),
# or the grader's private copy from the submission. Nothing secret is
# printed or kept. See findmystuff_agents/bin/check_demo.dart for each
# check.
#
# Writes reports/demo-<UTC time>.md and appends one row to RUN_LOG.md.
# Exits 1 if any check failed. A demo with no demo items yet skips those
# checks and says how to fill the desks.

set -u
# An accounts sheet given by a relative path is relative to where you are.
given="${2:-}"
if [ -n "$given" ] && [ -f "$given" ]; then
  given="$(cd "$(dirname "$given")" && pwd)/$(basename "$given")"
fi
cd "$(dirname "$0")/.." || exit 2

web="${1:-}"
case "$web" in
  "" | -h | --help)
    sed -n '2,/^$/p' scripts/check_demo.sh | sed 's/^# \{0,1\}//'
    exit 0
    ;;
esac
web="${web%/}"
sheet="${given:-deploy/azure/demo-accounts.local.md}"
args="$web"
[ $# -ge 2 ] && args="$args <accounts sheet>"
[ -f "$sheet" ] || {
  echo "No accounts sheet at $sheet: deploy/local/up.sh makes one for the local demo" >&2
  exit 2
}
sheet="$(cd "$(dirname "$sheet")" && pwd)/$(basename "$sheet")"

while :; do
  now="$(date -u +%s)"
  when="$(date -u -r "$now" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -d "@$now" +%Y-%m-%dT%H:%M:%SZ)"
  report="reports/demo-${when//:/-}.md"
  [ -e "$report" ] || break
  sleep 1
done
commit="$(git rev-parse --short HEAD 2>/dev/null || echo 'not a git checkout')"
[ -n "$(git status --porcelain 2>/dev/null)" ] && commit="$commit + uncommitted"
out="$(mktemp)"
trap 'rm -f "$out"' EXIT

start=$(date +%s)
(cd findmystuff_agents && dart run bin/check_demo.dart --web "$web" --accounts "$sheet") 2>&1 | tee "$out"
code=${PIPESTATUS[0]}
result="$(grep -E '^(PASSED|FAILED)' "$out" | tail -1)"
[ -n "$result" ] || result="FAILED: check_demo.dart exited $code before its summary"

mkdir -p reports
{
  printf '# scripts/check_demo.sh %s\n\n' "$args"
  printf -- '- When: %s\n- Checkout: %s\n- Web address: %s\n' "$when" "$commit" "$web"
  printf -- '- Took: %s s\n- Result: **%s**\n\n' "$(($(date +%s) - start))" "$result"
  printf 'Signs in with each demo account and checks it against '
  printf 'docs/DEMO-ACCOUNTS.md, reading only: no data changed, no model '
  printf 'called. See findmystuff_agents/bin/check_demo.dart.\n\n'
  printf '```text\n'
  cat "$out"
  printf '```\n'
} >"$report"
# shellcheck disable=SC2016 # the backticks are Markdown
printf '| %s | `scripts/check_demo.sh %s` | %s | %s | [%s](%s) |\n' \
  "$when" "$args" "$commit" "$result" "$report" "$report" >>RUN_LOG.md
printf '\nReport: %s (and a row in RUN_LOG.md)\n' "$report"
[ "$code" -eq 0 ] && exit 0 || exit 1
