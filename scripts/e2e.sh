#!/usr/bin/env bash
# The whole flow, end to end, against a running FindMyStuff: the local
# Docker demo (http://localhost:3080) or the hosted one. Unlike G6 it signs
# in, so it needs the demo accounts sheet and calls Gemini at every AI step
# (a few cents a run). It changes the demo's data as a real desk day would.
#
#   scripts/e2e.sh <web address> [<photos dir>] [-- <more e2e.dart options>]
#
# <photos dir>: at least 3 .jpg photos of one power bank (default
# deploy/azure/demo-photos.local/power-bank, made by
# deploy/azure/demo-photos.sh). Accounts come from
# deploy/azure/demo-accounts.local.md; nothing secret is printed or kept.
# See findmystuff_agents/bin/e2e.dart for each step.
#
# Writes reports/e2e-<UTC time>.md and appends one row to RUN_LOG.md.
set -u
cd "$(dirname "$0")/.." || exit 2

web="${1:-}"
case "$web" in
  "" | -h | --help)
    sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'
    exit 0
    ;;
esac
web="${web%/}"
shift
photos="deploy/azure/demo-photos.local/power-bank"
if [ $# -gt 0 ] && [ "$1" != "--" ]; then
  photos="$1"
  shift
fi
[ "${1:-}" = "--" ] && shift
args="$web"
[ "$photos" = "deploy/azure/demo-photos.local/power-bank" ] || args="$args $photos"
[ $# -gt 0 ] && args="$args -- $*"
photos="$(cd "$photos" 2>/dev/null && pwd)" || {
  echo "No photos folder: run deploy/azure/demo-photos.sh first" >&2
  exit 2
}

while :; do
  now="$(date -u +%s)"
  when="$(date -u -r "$now" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -d "@$now" +%Y-%m-%dT%H:%M:%SZ)"
  report="reports/e2e-${when//:/-}.md"
  [ -e "$report" ] || break
  sleep 1
done
commit="$(git rev-parse --short HEAD 2>/dev/null || echo 'not a git checkout')"
[ -n "$(git status --porcelain 2>/dev/null)" ] && commit="$commit + uncommitted"
out="$(mktemp)"
trap 'rm -f "$out"' EXIT

start=$(date +%s)
(cd findmystuff_agents && dart run bin/e2e.dart --web "$web" --photos "$photos" "$@") 2>&1 | tee "$out"
code=${PIPESTATUS[0]}
result="$(grep -E '^(PASSED|FAILED)' "$out" | tail -1)"
[ -n "$result" ] || result="FAILED: e2e.dart exited $code before its summary"

mkdir -p reports
{
  printf '# scripts/e2e.sh %s\n\n' "$args"
  printf -- '- When: %s\n- Checkout: %s\n- Web address: %s\n' "$when" "$commit" "$web"
  printf -- '- Took: %s s\n- Result: **%s**\n\n' "$(($(date +%s) - start))" "$result"
  printf 'Signs in with the demo accounts and drives the whole flow through the '
  printf 'app'\''s API, Gemini included. See findmystuff_agents/bin/e2e.dart.\n\n'
  printf '```text\n'
  cat "$out"
  printf '```\n'
} >"$report"
# shellcheck disable=SC2016 # the backticks are Markdown
printf '| %s | `scripts/e2e.sh %s` | %s | %s | [%s](%s) |\n' \
  "$when" "$args" "$commit" "$result" "$report" "$report" >>RUN_LOG.md
printf '\nReport: %s (and a row in RUN_LOG.md)\n' "$report"
[ "$code" -eq 0 ] && exit 0 || exit 1
