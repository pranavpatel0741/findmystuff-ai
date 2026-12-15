#!/usr/bin/env bash
# The project's phase gates, in order. The first gate that fails stops the
# run. Needs no Gemini key, no network and no database, except --with-db.
#
#   scripts/verify.sh            G0 to G4
#   scripts/verify.sh --quick    G0, G1, the server's unit tests, G4
#   scripts/verify.sh --with-db  G0 to G5 (G5 starts the test database in Docker)
#
# Gates: G0 privacy, G1 honesty, G2 static, G3 offline tests, G4 eval replay, G5 integration, G6 hosted demo
#
# G6 checks the hosted demo, not this checkout: scripts/check_hosted.sh,
# after a release.
#
# Each run writes reports/verify-<UTC time>.md (every command, its exit
# code, how long it took and the end of its output) and appends one row to
# RUN_LOG.md, whether it passes or stops. Run the setup in README.md
# ("Tests and evals") first.

set -u
cd "$(dirname "$0")/.." || exit 2

mode=full
case "${1:-}" in
  "") ;;
  --quick) mode=quick ;;
  --with-db) mode=with-db ;;
  -h | --help)
    sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'
    exit 0
    ;;
  *)
    echo "Unknown option: $1 (see --help)" >&2
    exit 64
    ;;
esac
args="${1:-}"

when="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
report="reports/verify-$(date -u +%Y-%m-%dT%H-%M-%SZ).md"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
: >"$work/body.md"
passed=()

if git rev-parse --git-dir >/dev/null 2>&1; then
  in_git=yes
  commit="$(git rev-parse --short HEAD)"
  [ -n "$(git status --porcelain)" ] && commit="$commit + uncommitted"
else
  in_git=no
  commit="not a git checkout"
fi

# Output without colours or progress redraws, for the report.
plain() {
  # Paths are written from the repository root, so a report never carries
  # the home directory (or the account name in it).
  if command -v perl >/dev/null 2>&1; then
    ROOT="$PWD/" perl -pe 's/\e\[[0-9;?]*[A-Za-z]//g; s/\r/\n/g; s/\Q$ENV{ROOT}\E//g; s/\Q$ENV{HOME}\E/~/g'
  else
    sed "s#$PWD/##g"
  fi
}

# step <gate> <what> <command>: runs the command in bash, shows its output
# as it goes and keeps the end of it for the report. Returns its exit code.
step() {
  local gate="$1" what="$2" cmd="$3" start code
  printf '\n--- %s %s\n$ %s\n' "$gate" "$what" "$cmd"
  start=$(date +%s)
  bash -c "$cmd" 2>&1 | tee "$work/out.txt"
  code=${PIPESTATUS[0]}
  {
    # shellcheck disable=SC2016 # the backticks are Markdown
    printf '#### %s %s\n\n`%s` exited %s after %s s\n\n```text\n' \
      "$gate" "$what" "$cmd" "$code" "$(($(date +%s) - start))"
    plain <"$work/out.txt" | grep -v '^[[:space:]]*$' >"$work/kept.txt"
    local lines
    lines=$(wc -l <"$work/kept.txt" | tr -d ' ')
    if [ "$lines" -gt 25 ]; then
      # A failure printed early must not be lost to the tail: keep every
      # FAIL, STOPPED or failed-test line from before it.
      head -n "$((lines - 25))" "$work/kept.txt" |
        grep -E '^[[:space:]]*(FAIL|STOPPED)|\[E\]' | head -n 40 \
          >"$work/fails.txt" || true
      if [ -s "$work/fails.txt" ]; then
        echo "(failure lines from earlier in the output)"
        cat "$work/fails.txt"
      fi
      echo "(the last 25 of $lines lines; run the command for the rest)"
    fi
    tail -n 25 "$work/kept.txt" >"$work/tail.txt"
    if [ -s "$work/tail.txt" ]; then cat "$work/tail.txt"; else echo '(no output)'; fi
    printf '```\n\n'
  } >>"$work/body.md"
  return "$code"
}

# The number of tests the last step's output says passed.
tests_passed() {
  plain <"$work/out.txt" | grep -oE '\+[0-9]+( ~[0-9]+)?: All tests passed!' |
    tail -n 1 | grep -oE '^\+[0-9]+' | tr -d +
}

finish() {
  local code="$1" result="$2"
  mkdir -p reports
  {
    printf '# scripts/verify.sh%s\n\n' "${args:+ $args}"
    printf -- '- When: %s\n- Commit: %s\n- Machine: %s\n' \
      "$when" "$commit" "$(uname -sm)"
    printf -- '- Dart: %s\n' "$(dart --version 2>&1 | head -n 1)"
    if command -v flutter >/dev/null 2>&1; then
      printf -- '- Flutter: %s\n' "$(flutter --version 2>/dev/null | head -n 1)"
    fi
    printf -- '- Result: **%s**\n\n' "$result"
    printf 'Gates: G0 privacy, G1 honesty, G2 static, G3 offline tests, '
    printf 'G4 eval replay, G5 integration; G6 hosted demo is '
    printf 'scripts/check_hosted.sh, after a release. See AGENTS.md for what each '
    printf 'checks and what to do when one fails.\n\n## Commands\n\n'
    cat "$work/body.md"
  } >"$report"
  if [ ! -f RUN_LOG.md ]; then
    printf '# Run log\n\n| When (UTC) | Command | Commit | Result | Report |\n|---|---|---|---|---|\n' >RUN_LOG.md
  fi
  # shellcheck disable=SC2016 # the backticks are Markdown
  printf '| %s | `scripts/verify.sh%s` | %s | %s | [%s](%s) |\n' \
    "$when" "${args:+ $args}" "$commit" "$result" "$report" "$report" >>RUN_LOG.md
  printf '\n%s\nReport: %s (and a row in RUN_LOG.md)\n' "$result" "$report"
  exit "$code"
}

stop() { finish 1 "STOPPED at $1: $2"; }

# G0, privacy: nothing secret or personal is, or is about to be, in the
# repository.
never='(^|/)passwords\.yaml$|(^|/)\.env$|(^|/)\.env\.(local|development|production|test)$|\.local\.md$|(^|/)settings\.local\.json$|\.(pem|p12|pfx|jks|keystore)$|(^|/)id_(rsa|ed25519)$|objectron'
keys='AIza[0-9A-Za-z_-]{35}|sk-ant-[A-Za-z0-9_-]{20,}|-----BEGIN ([A-Z]+ )?PRIVATE KEY-----|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{36}|xox[baprs]-[A-Za-z0-9-]{10,}'
campus='[A-Za-z0-9._%+-]+@(northeastern\.edu|husky\.neu\.edu)'
if [ "$in_git" = yes ]; then
  step G0 "no secret file is tracked or about to be added" \
    "! git ls-files -co --exclude-standard | grep -iE '$never'" ||
    stop G0 "a file that must never be committed is tracked or not ignored (listed above)"
  step G0 "the ignore rules still hide the secret files" \
    "for f in lost_and_found_server/config/passwords.yaml lost_and_found_server/.env deploy/azure/demo-accounts.local.md; do git check-ignore -q --no-index \"\$f\" && echo \"ignored: \$f\" || { echo \"NOT ignored: \$f\"; exit 1; }; done" ||
    stop G0 ".gitignore no longer hides a secret file"
  step G0 "no key or private key in the files (locations only)" \
    "! git grep --untracked -nIE '$keys' | cut -d: -f1,2 | grep ." ||
    stop G0 "something shaped like a key is in the files listed above"
  step G0 "no campus email address but the placeholder" \
    "! git grep --untracked -nIE '$campus' | grep -v 'you@northeastern\.edu' | cut -d: -f1,2 | grep ." ||
    stop G0 "a personal address is in the files listed above"
  if command -v gitleaks >/dev/null 2>&1; then
    step G0 "gitleaks: every commit in the history" \
      "gitleaks git . --redact --no-banner --log-level warn" ||
      stop G0 "gitleaks found a secret in the history"
  else
    printf '\n--- G0 gitleaks is not installed: the history scan runs in CI (Security workflow) on every pull request\n'
    printf '#### G0 gitleaks\n\nNot installed here, so the history was not scanned in this run. CI runs it on every pull request.\n\n' >>"$work/body.md"
  fi
else
  step G0 "no key or private key in the files (not a git checkout: every file)" \
    "! grep -rnIE --exclude-dir=.git --exclude-dir=.dart_tool --exclude-dir=build '$keys' . | cut -d: -f1,2 | grep ." ||
    stop G0 "something shaped like a key is in the files listed above"
fi
passed+=(G0)

# G1, honesty: the figures and commands the docs state match their records.
step G1 "claims match their records" "dart scripts/check_claims.dart" ||
  stop G1 "a stated figure, command or gate list does not match its source (FAIL lines above)"
passed+=(G1)

# G2, static checks.
if [ "$mode" != quick ]; then
  step G2 "analyze the server" "cd lost_and_found_server && dart analyze --fatal-infos" ||
    stop G2 "the server does not analyze cleanly"
  step G2 "analyze the assistant adapters" "cd findmystuff_agents && dart analyze --fatal-infos" ||
    stop G2 "the adapters do not analyze cleanly"
  step G2 "analyze the app" "cd lost_and_found_flutter && flutter analyze --fatal-infos --no-pub" ||
    stop G2 "the app does not analyze cleanly"
  step G2 "formatting" \
    "dart format --output=none --set-exit-if-changed lost_and_found_server findmystuff_agents lost_and_found_flutter scripts" ||
    stop G2 "files are not formatted (dart format lists them above)"
  passed+=(G2)
fi

# G3, the offline tests, and the counts the README promises.
step G3 "server unit tests" "cd lost_and_found_server && dart test test/unit -r failures-only --no-color" ||
  stop G3 "a server unit test failed"
counts="server=$(tests_passed)"
if [ "$mode" != quick ]; then
  step G3 "assistant adapter tests" "cd findmystuff_agents && dart test -r failures-only --no-color" ||
    stop G3 "an adapter test failed"
  counts="$counts,agents=$(tests_passed)"
  step G3 "app tests" "cd lost_and_found_flutter && flutter --no-color test --no-pub -r failures-only" ||
    stop G3 "an app test failed"
  counts="$counts,app=$(tests_passed)"
fi
step G3 "the README's expected test counts" "dart scripts/check_claims.dart --tests $counts" ||
  stop G3 "the README's expected test counts are out of date"
if [ "$mode" = quick ]; then passed+=("G3 (server only)"); else passed+=(G3); fi

# G4, the evals replayed from their recordings: same answers, case by case.
replay='cd lost_and_found_server && env -u GEMINI_API_KEY RUN_LOG=off dart run'
step G4 "grade eval, replayed" "$replay bin/eval_grade.dart --replay eval/recordings/grade.json" ||
  stop G4 "the grade replay differs from its live run, or a request was never recorded"
step G4 "impostor break test, replayed" \
  "$replay bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json" ||
  stop G4 "the impostor replay differs from its live run, or a request was never recorded"
step G4 "search eval, replayed" "$replay bin/eval_match.dart --replay eval/recordings/match.json" ||
  stop G4 "the search replay differs from its live run, or a text was never recorded"
step G4 "claim eval (owners, twins, misremembering), replayed" \
  "$replay bin/eval_claims.dart --replay eval/recordings/claims.json" ||
  stop G4 "the claim replay differs from its live run, or a request was never recorded"
# The photo comparison on the desk's stored records replays from each
# photo's sha256, so it runs without the photos (which are never committed).
step G4 "photo comparison on the desk's stored records, replayed" \
  "$replay bin/eval_photo_match.dart --replay eval/recordings/photo-match-database.json eval/photos/database/manifest.json" ||
  stop G4 "the photo comparison replay differs from its live run, or a photo or text was never recorded"
# The independent comparison needs real photos taken apart from the desk's;
# until they are taken there is no recording, and the report says so.
if [ -f lost_and_found_server/eval/recordings/photo-match.json ]; then
  step G4 "photo comparison on independent photos, replayed" \
    "$replay bin/eval_photo_match.dart --replay eval/recordings/photo-match.json" ||
    stop G4 "the photo comparison replay differs from its live run, or a photo or text was never recorded"
else
  step G4 "photo comparison on independent photos: not recorded yet" \
    "echo 'No eval/recordings/photo-match.json yet: the photos are not taken (lost_and_found_server/eval/photos/README.md), so nothing is replayed for it.'"
fi
passed+=(G4)

# G5, integration tests against a real database (Docker).
if [ "$mode" = with-db ]; then
  step G5 "start the test database" \
    "cd lost_and_found_server && docker compose up -d --wait postgres_test redis_test" ||
    stop G5 "the test database did not start (is Docker running? is lost_and_found_server/.env set up?)"
  step G5 "every server test" "cd lost_and_found_server && dart test -r failures-only --no-color" ||
    stop G5 "a server test failed"
  passed+=(G5)
fi

list=""
for gate in "${passed[@]}"; do list="${list:+$list, }$gate"; done
finish 0 "PASSED: $list"
