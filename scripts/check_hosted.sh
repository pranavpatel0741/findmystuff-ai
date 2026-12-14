#!/usr/bin/env bash
# Gate G6, the hosted demo, checked from outside: no key, no password and
# no cloud account, so anyone can run it against the web address.
#
#   scripts/check_hosted.sh <web address>                  the commit must be this checkout's HEAD
#   scripts/check_hosted.sh <web address> --commit <sha>   the commit must be <sha>
#   scripts/check_hosted.sh <web address> --no-commit      a build without release.json (local Docker);
#                                                          the report says the commit was not checked
#
# Checks, in order; the first that fails stops the run:
#   the sealed endpoints listed below are still real methods in this
#   checkout (Serverpod refuses an unknown method of a known endpoint with
#   401 too, so a stale name would otherwise pass unseen);
#   the web app answers (waiting up to 60 s for a cold start);
#   release.json names the commit it was built from, and it is the expected one;
#   config.json names the API and keeps sign-up closed;
#   the API answers;
#   the one open endpoint (desks/list) answers and a made-up one is not
#   found, so a 401 below comes from the server's own sign-in check; then
#   every listed endpoint refuses a caller who is not signed in, and one
#   with a forged token (401), instead of answering.
#
# Writes reports/hosted-<UTC time>.md and appends one row to RUN_LOG.md,
# whether it passes or stops.

# The checks are called by name through check(); shellcheck cannot see it.
# shellcheck disable=SC2329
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
expected="$(git rev-parse HEAD 2>/dev/null || true)"
check_commit=yes
case "${1:-}" in
  "") ;;
  --commit) expected="${2:?--commit needs a commit}" ;;
  --no-commit) check_commit=no ;;
  *)
    echo "Unknown option: $1 (see --help)" >&2
    exit 64
    ;;
esac
args="$web${1:+ $1}${2:+ $2}"

# One report per run: two runs in the same second must not share a file.
while :; do
  now="$(date -u +%s)"
  when="$(date -u -r "$now" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -d "@$now" +%Y-%m-%dT%H:%M:%SZ)"
  report="reports/hosted-${when//:/-}.md"
  [ -e "$report" ] || break
  sleep 1
done
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
: >"$work/body.md"
commit="$(git rev-parse --short HEAD 2>/dev/null || echo 'not a git checkout')"
[ -n "$(git status --porcelain 2>/dev/null)" ] && commit="$commit + uncommitted"

# check <what> <function>: runs a check, shows its output and keeps it for
# the report. Returns the check's exit code.
check() {
  local what="$1" fn="$2" start code
  printf '\n--- G6 %s\n' "$what"
  start=$(date +%s)
  # Not in a pipe: a check may set a variable the next one uses.
  "$fn" >"$work/out.txt" 2>&1
  code=$?
  cat "$work/out.txt"
  {
    printf '#### G6 %s\n\nexited %s after %s s\n\n```text\n' \
      "$what" "$code" "$(($(date +%s) - start))"
    if [ -s "$work/out.txt" ]; then cat "$work/out.txt"; else echo '(no output)'; fi
    printf '```\n\n'
  } >>"$work/body.md"
  return "$code"
}

finish() {
  local code="$1" result="$2"
  mkdir -p reports
  {
    printf '# scripts/check_hosted.sh %s\n\n' "$args"
    printf -- '- When: %s\n- Checkout: %s\n- Web address: %s\n' "$when" "$commit" "$web"
    if [ "$check_commit" = yes ]; then
      printf -- '- Expected commit: %s\n' "$expected"
    else
      printf -- '- Expected commit: not checked (--no-commit)\n'
    fi
    printf -- '- Result: **%s**\n\n' "$result"
    printf 'G6 checks the hosted demo from outside, with no key, password or cloud account. '
    printf 'See AGENTS.md for what to do when it fails.\n\n## Checks\n\n'
    cat "$work/body.md"
  } >"$report"
  # shellcheck disable=SC2016 # the backticks are Markdown
  printf '| %s | `scripts/check_hosted.sh %s` | %s | %s | [%s](%s) |\n' \
    "$when" "$args" "$commit" "$result" "$report" "$report" >>RUN_LOG.md
  printf '\n%s\nReport: %s (and a row in RUN_LOG.md)\n' "$result" "$report"
  exit "$code"
}
stop() { finish 1 "STOPPED at G6: $1"; }

status() { curl -s -o /dev/null -w '%{http_code}' --max-time 15 "$@"; }

web_answers() {
  local code
  for _ in $(seq 1 12); do
    code="$(status "$web/")"
    echo "GET $web/ -> $code"
    [ "$code" = 200 ] && return 0
    sleep 5
  done
  return 1
}

runs_commit() {
  local body got
  body="$(curl -s --max-time 15 "$web/release.json")"
  got="$(printf '%s' "$body" | sed -n 's/.*"commit": *"\([0-9a-f]\{7,40\}\)".*/\1/p')"
  case "$body" in
    "{"*) echo "GET $web/release.json -> $body" ;;
    # nginx answers unknown paths with the app page (index.html).
    *) echo "GET $web/release.json -> no JSON (this build has no release.json)" ;;
  esac
  echo "expected: $expected"
  [ -n "$got" ] || { echo "no commit in release.json"; return 1; }
  # Either may be short (at least 7 characters): the same commit if one
  # begins with the other.
  if [[ ${#expected} -ge 7 && ("$got" == "$expected"* || "$expected" == "$got"*) ]]; then
    echo "same commit"
  else
    echo "a different commit"
    return 1
  fi
}

config_ok() {
  local body
  body="$(curl -s --max-time 15 "$web/assets/assets/config.json")"
  echo "GET $web/assets/assets/config.json -> ${body:-(nothing)}"
  api="$(printf '%s' "$body" | sed -n 's/.*"apiUrl": *"\([^"]*\)".*/\1/p')"
  api="${api%/}"
  [ -n "$api" ] || { echo "no apiUrl"; return 1; }
  printf '%s' "$body" | grep -q '"signUp": *false' || { echo "sign-up is open"; return 1; }
  echo "API: $api; sign-up closed"
}

api_answers() {
  local code
  for _ in $(seq 1 12); do
    code="$(status "$api/")"
    echo "GET $api/ -> $code"
    [ "$code" = 200 ] && return 0
    sleep 5
  done
  return 1
}

# Endpoints that return sealed details, a person's own records, or who has
# an account (admin/people); all read-only, so a broken sign-in check could
# leak but never change data. list_current keeps this list honest against
# the checkout.
sealed=(admin/evidencePacket admin/item admin/claimPhotos items/getById
  search/myLossReports claim/myClaims staffAgent/items notices/mine
  admin/people)
endpoints=lost_and_found_server/lib/src/generated/endpoints.dart

list_current() {
  local p e m bad=0
  [ -f "$endpoints" ] || { echo "no $endpoints in this checkout"; return 1; }
  for p in "${sealed[@]}"; do
    e="${p%%/*}" m="${p#*/}"
    if awk -v e="$e" -v m="$m" '
      index($0, "connectors['\''" e "'\''] = ") { inside = 1; next }
      index($0, "connectors['\''") { inside = 0 }
      inside && $1 == "'\''" m "'\'':" { found = 1 }
      END { exit !found }' "$endpoints"; then
      echo "$p: in $endpoints"
    else
      echo "$p: NOT in $endpoints (renamed or removed: fix the list)"
      bad=1
    fi
  done
  return "$bad"
}

post() { status -X POST -H 'Content-Type: application/json' "$@"; }

sealed_refused() {
  local p a b open none bad=0
  open="$(post -d '{}' "$api/desks/list")"
  none="$(post -d '{}' "$api/noSuchEndpoint/check")"
  echo "controls: open desks/list -> $open (want 200), made-up endpoint -> $none (want 404)"
  if [ "$open" != 200 ] || [ "$none" != 404 ]; then
    echo "the controls failed, so a 401 below would not show a real sign-in check"
    return 1
  fi
  for p in "${sealed[@]}"; do
    a="$(post -d '{"claimId":1,"itemId":1,"id":1}' "$api/$p")"
    b="$(post -H 'Authorization: Bearer not-a-real-token' \
      -d '{"claimId":1,"itemId":1,"id":1}' "$api/$p")"
    echo "POST $p: not signed in -> $a, forged token -> $b"
    if [ "$a" != 401 ] || [ "$b" != 401 ]; then bad=1; fi
  done
  return "$bad"
}

check "the sealed endpoint list matches this checkout" list_current ||
  stop "the list of sealed endpoints is out of date (see the report)"
check "the web app answers" web_answers ||
  stop "the web app does not answer at $web (paused, or the address changed?)"
if [ "$check_commit" = yes ]; then
  check "it runs the expected commit" runs_commit ||
    stop "the hosted demo is not the expected commit: release it, or name the commit it should run"
fi
check "config.json names the API and keeps sign-up closed" config_ok ||
  stop "config.json is wrong (see the report)"
check "the API answers" api_answers ||
  stop "the API does not answer"
check "sealed endpoints refuse a caller who is not signed in" sealed_refused ||
  stop "a sealed endpoint answered without a valid sign-in, or a control failed (see the report)"

if [ "$check_commit" = yes ]; then
  finish 0 "PASSED: G6 (list, web, commit, config, API, sealed)"
else
  finish 0 "PASSED: G6 (list, web, config, API, sealed; commit not checked)"
fi
