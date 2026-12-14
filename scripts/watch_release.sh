#!/usr/bin/env bash
# Watches the hosted demo while a release runs, to show whether it stayed
# up: every 2 seconds it asks the web app, its release.json and the API,
# and notes each answer. Start it just before a release and stop it (or let
# it end) after the release finishes.
#
#   scripts/watch_release.sh <web address> [minutes, default 20]
#
# Writes reports/release-watch-<UTC time>.md: how many requests were made,
# how many failed, and each time the commit in release.json changed (the
# moment the new version took over), and appends one row to RUN_LOG.md.
# Exits 1 if any request failed. Ctrl-C ends the watch early and still
# writes the report.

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
minutes="${2:-20}"
case "$minutes" in
  '' | *[!0-9]*)
    echo "minutes must be a whole number" >&2
    exit 64
    ;;
esac

started="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
report="reports/release-watch-${started//:/-}.md"
commit="$(git rev-parse --short HEAD 2>/dev/null || echo 'not a git checkout')"
[ -n "$(git status --porcelain 2>/dev/null)" ] && commit="$commit + uncommitted"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
: >"$work/events.txt"

api="$(curl -s --max-time 10 "$web/assets/assets/config.json" |
  sed -n 's/.*"apiUrl": *"\([^"]*\)".*/\1/p')"
api="${api%/}"
[ -n "$api" ] || {
  echo "No apiUrl in $web/assets/assets/config.json: is the address right?" >&2
  exit 1
}

requests=0
failed=0
last_commit=""
stop=0
trap 'stop=1' INT TERM

code_of() { curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$1"; }

end=$(($(date +%s) + minutes * 60))
echo "Watching $web and $api every 2 s for up to $minutes minutes (Ctrl-C ends it)."
while [ "$stop" = 0 ] && [ "$(date +%s)" -lt "$end" ]; do
  now="$(date -u +%H:%M:%S)"
  w="$(code_of "$web/")"
  a="$(code_of "$api/")"
  body="$(curl -s --max-time 10 "$web/release.json")"
  c="$(printf '%s' "$body" | sed -n 's/.*"commit": *"\([0-9a-f]\{7,40\}\)".*/\1/p')"
  c="${c:0:7}"
  requests=$((requests + 3))
  for pair in "web:$w" "api:$a"; do
    if [ "${pair#*:}" != 200 ]; then
      failed=$((failed + 1))
      echo "$now ${pair%%:*} answered ${pair#*:}" | tee -a "$work/events.txt"
    fi
  done
  if [ -z "$c" ]; then
    failed=$((failed + 1))
    echo "$now release.json named no commit" | tee -a "$work/events.txt"
  elif [ "$c" != "$last_commit" ]; then
    echo "$now commit ${last_commit:-(start)} -> $c" | tee -a "$work/events.txt"
    last_commit="$c"
  fi
  sleep 2
done

ended="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
if [ "$failed" = 0 ]; then
  result="NO DOWNTIME: $requests requests, 0 failed"
  code=0
else
  result="DOWNTIME: $failed of $requests requests failed"
  code=1
fi
mkdir -p reports
{
  printf '# scripts/watch_release.sh %s %s\n\n' "$web" "$minutes"
  printf -- '- From %s to %s\n- Checkout: %s\n- Web: %s\n- API: %s\n' \
    "$started" "$ended" "$commit" "$web" "$api"
  printf -- '- Result: **%s**\n\n' "$result"
  printf 'Every 2 s: the web page, the API and release.json. Below, each '
  printf 'change of commit (the new version taking over) and each failed request.\n\n'
  printf '```text\n'
  if [ -s "$work/events.txt" ]; then cat "$work/events.txt"; else echo '(nothing changed)'; fi
  printf '```\n'
} >"$report"
# shellcheck disable=SC2016 # the backticks are Markdown
printf '| %s | `scripts/watch_release.sh %s %s` | %s | %s | [%s](%s) |\n' \
  "$started" "$web" "$minutes" "$commit" "$result" "$report" "$report" >>RUN_LOG.md
printf '\n%s\nReport: %s (and a row in RUN_LOG.md)\n' "$result" "$report"
exit "$code"
