# AGENTS.md: instructions for an AI agent working in this repository

For people, the same system is described in
[docs/findmystuff.card.md](docs/findmystuff.card.md).

## 1. Executive summary

FindMyStuff AI is a university lost-and-found: a Serverpod (Dart) server
in `lost_and_found_server/`, a Flutter app in `lost_and_found_flutter/`,
MCP/A2A adapters in `findmystuff_agents/`, and Gemini for photo reading,
embeddings and grading. Its one rule: **AI never hands an item over.** A
model can describe photos, find candidates and say whether one answer is
consistent, inconsistent or unclear; code applies the pass rule and a
person signs every release.

Your job in this repository is to change code without breaking the six
promises (I1 to I6 in [README.md](README.md#the-six-promises)), and to
leave every claim the docs make backed by a record. You may edit code,
tests, fixtures and docs, and run the commands in section 4. You may not
weaken a check to make it pass, commit secrets, or change what a model is
allowed to decide.

## 2. Required reads

Read these before changing anything; they are short.

1. [README.md](README.md): "The six promises", "Tests and evals", "Limits".
2. [docs/DECISIONS.md](docs/DECISIONS.md): why each rule is the way it is
   (D-01 to D-12). Don't undo a decision without a new reason written there.
3. [lost_and_found_server/eval/README.md](lost_and_found_server/eval/README.md):
   what each eval measures and how results are compared.
4. [docs/findmystuff.card.md](docs/findmystuff.card.md): the failure modes,
   and how each is caught.
5. The last rows of [RUN_LOG.md](RUN_LOG.md): what ran most recently, and
   whether it passed.
6. [SECURITY.md](SECURITY.md), if your change touches sign-in, the sealed
   store (`lost_and_found_server/lib/src/seal/`) or releases.
7. [docs/DEMO-ACCOUNTS.md](docs/DEMO-ACCOUNTS.md), if you use the hosted
   demo: the accounts, what each role can do, and the demo data already
   there. It has no passwords; never add any to the repository.

## 3. Phase gates

Gates: G0 privacy, G1 honesty, G2 static, G3 offline tests, G4 eval replay, G5 integration, G6 hosted demo

`scripts/verify.sh` runs G0 to G4 in this order (G5 too with
`--with-db`) and stops at the first that fails, with `STOPPED at Gn: reason` and exit code 1. G6 checks the
hosted demo, not this checkout, so it runs on its own after a release
(`scripts/check_hosted.sh`); the release workflow runs it too, and fails
the release if it stops.

| Gate | Checks | Passes when | When it fails |
|---|---|---|---|
| G0 privacy | No secret file tracked or about to be added (`passwords.yaml`, `.env`, `*.local.md`, keys, Objectron images); `.gitignore` still hides the secret files; nothing shaped like an API or private key in the files; no campus email address but the `you@` placeholder; gitleaks over the history when installed | Every check prints nothing wrong | Remove the file or value; never print it. If it was ever committed, stop and tell a person (section 9): the key must be revoked, and history is not rewritten without them |
| G1 honesty | `scripts/check_claims.dart`: every "N of M" on a line of the README or the docs that links a saved eval result or recording is a count in one of the results linked on that line (a rule written as a figure, like "two of three", is written in words); every `frictional-run.json` command is the README line it cites; the "Gates:" lines in this file, the card and `verify.sh` are identical; every recording names a live report that exists | `0 wrong` | Fix the doc to match the record, never the record to match the doc. If the record is wrong, rerun what produced it |
| G2 static | `dart analyze --fatal-infos` (server, adapters), `flutter analyze --fatal-infos` (app), `dart format --set-exit-if-changed` | No issues | Fix the code; `dart format <path>` for formatting. Don't add `ignore:` comments to silence a real problem |
| G3 offline tests | Server unit tests, adapter tests, app tests (no network, key or database), and that the counts equal the README's "Expected: ..." line | All pass and the counts match | A failing test is a broken promise until shown otherwise: fix the code, not the test. If you added or removed tests on purpose, update the README count |
| G4 eval replay | The grade, impostor, search, claim and photo comparison evals replayed from `lost_and_found_server/eval/recordings/` | Each says "the same as the live run ... case by case" | "not recorded" means a prompt, rubric, case or model changed: rerun the eval live with a key and `--record` (section 5), or stop and say a key is needed. "DIFFERENT" means the code around the model changed its result: find out why before re-recording |
| G5 integration | Every server test against PostgreSQL and Redis in Docker (`--with-db` only; CI runs it on every pull request) | All pass | Same as G3. If Docker or `lost_and_found_server/.env` is missing, say so; don't skip the gate silently |
| G6 hosted demo | `scripts/check_hosted.sh <web address>`, from outside, with no key, password or cloud account: the sealed endpoints it probes are still real methods in this checkout; the web app answers; its `release.json` names the expected commit; `config.json` keeps sign-up closed; the API answers; the one open endpoint (`desks/list`) answers and a made-up one is not found; then each endpoint that returns sealed details refuses a caller who is not signed in, and one with a forged token (401) | `PASSED: G6` | A different commit: the demo is not what was attested; release the attested commit, or say which commit is live, and never change a record to match the demo. A sealed endpoint answering: stop and tell a person (section 9); pausing the demo is their call. No answer: it may be paused; say so instead of reporting a pass |

## 4. Primary stored tools

Run from the repository root unless a `cd` is shown. "Key" means
`GEMINI_API_KEY`; nothing here needs one unless it says so.

| Command | Does | Needs |
|---|---|---|
| `scripts/verify.sh` | Gates G0 to G4, a report in `reports/`, a row in `RUN_LOG.md` | Packages fetched once (README "Tests and evals") |
| `scripts/verify.sh --quick` | G0, G1, server unit tests, G4 | Same |
| `scripts/verify.sh --with-db` | G0 to G5 | Docker; `lost_and_found_server/.env` |
| `dart scripts/check_claims.dart` | Gate G1 alone | Nothing |
| `scripts/check_hosted.sh <web address>` | Gate G6 against the hosted demo, which must run this checkout's commit; a report in `reports/`, a row in `RUN_LOG.md` | Network; no key, password or cloud account |
| `scripts/check_hosted.sh <web address> --no-commit` | G6 without the commit check, for the local Docker demo (its build has no `release.json`) | The local demo running |
| `scripts/check_demo.sh <web address> [<accounts sheet>]` | A demo, local or hosted, checked against `docs/DEMO-ACCOUNTS.md` while signed in: accounts and roles, desks, what a student is refused, the demo items and the students' claims. It only reads, and calls no model; a report in `reports/`, a row in `RUN_LOG.md` | The demo running; an accounts sheet (`deploy/local/up.sh` makes the local one); no key |
| `scripts/e2e.sh <web address>` | The whole flow through the API, signed in as a desk and two students: intake, search, grading, photo check, release, hand-over, MCP, A2A, limits; a report in `reports/`, a row in `RUN_LOG.md`. Changes the demo's data | A demo you run; `deploy/azure/demo-accounts.local.md`; the photos below; Gemini on the server (a few cents) |
| `deploy/azure/commons-photos.sh` | Fetches the two Wikimedia Commons items (umbrella, calculator; CC BY-SA 4.0, `docs/PHOTO-CREDITS.md`) into the gitignored `deploy/azure/commons-photos.local/`, each checked against its sha1 | Network |
| `deploy/azure/demo-photos.sh <phone photos dir>` | Item photos for the e2e and the seeder: JPEG, 1600 px, metadata stripped, into the gitignored `deploy/azure/demo-photos.local/`; run `commons-photos.sh` first | ImageMagick; your own photos (never Objectron's) |
| `cd findmystuff_agents && dart run bin/seed_demo.dart --web <address> --photos ../deploy/azure/demo-photos.local` | Fills the demo desks with items, a student's reports and a waiting claim; adds nothing twice. `--students` adds the video's two students (priya@ released with a pickup code, alex@ with a report that shows the wallet) | Same as `scripts/e2e.sh`. Against the hosted demo: a person's OK (it changes cloud data) |
| `deploy/azure/add-account.sh <email> student` | Adds a demo account (or `staff "<desk>"`): env, sheet, Key Vault, a new API revision; `--dry-run` changes nothing | `az login` on Azure for Students; a person's OK (it changes the hosted demo) |
| `scripts/watch_release.sh <web address> [minutes]` | Asks the hosted demo every 2 s during a release: counts failed requests and notes when the commit changed; a report in `reports/`, a row in `RUN_LOG.md`; exits 1 on any failure | Network |
| `cd lost_and_found_server && dart test test/unit` | Server unit tests | Nothing |
| `cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/grade.json` | Grade eval from the recording | Nothing |
| `cd lost_and_found_server && dart run bin/eval_grade.dart --record eval/recordings/grade.json` | Grade eval live; saves the result and the recording | Key; network; costs about a cent |
| `cd lost_and_found_server && dart run bin/eval_match.dart --record eval/recordings/match.json` | Search eval live, recorded: owner's item kept, top three, and the same reports with it removed | Key; network |
| `cd lost_and_found_server && dart run bin/eval_claims.dart --replay eval/recordings/claims.json` | Claim eval from the recording: owners, near-identical twins, misremembering owners, under both pass rules | Nothing |
| `cd lost_and_found_server && dart run bin/eval_claims.dart --record eval/recordings/claims.json` | Claim eval live, recorded | Key; network; about a cent |
| `cd lost_and_found_server && dart run bin/eval_photo_match.dart --replay eval/recordings/photo-match-database.json eval/photos/database/manifest.json` | The photo comparison on the desk's stored records, from its recording and each photo's sha256, without the photos; also prints `relative/3` on the same scores | Nothing |
| `cd lost_and_found_server && dart run bin/eval_photo_match.dart --record eval/recordings/photo-match.json` | Words, photo and both compared on real photos taken apart, recorded; writes each photo's sha256 into the manifest | Key; network; the photos in `eval/photos/`; a few cents |
| `cd lost_and_found_server && dart run bin/eval_photo_match.dart --replay eval/recordings/photo-match.json` | The photo comparison from its recording, without the photos | Nothing (once recorded) |
| `cd lost_and_found_server && dart run bin/eval_intake_vision.dart` | Photo eval, live only (its photos are not published) | Key; network; the photos |
| `cd lost_and_found_server && serverpod generate` | Regenerates protocol code after a `.spy.yaml` change | Serverpod CLI |

## 5. Workflow

1. Work on a branch, never on `main`.
2. Read the files your change touches and the tests that cite the
   promise involved (search for `I1` to `I6`).
3. Make the change with a test that would fail without it.
4. If you changed a prompt, skill, fixture or model name: bump the
   prompt's version constant (for example `gradePromptVersion`), rerun
   the eval live with `--record`, and commit the new result in
   `eval/results/` with the new recording. A live run that is worse than
   the last one exits 1: don't commit around it.
5. If a figure in the README changes, change it to what the new record
   says and link that record.
6. Run `scripts/verify.sh` and read the end of its output.
7. Commit only when a person asks you to. Never push to `main`, merge,
   or rewrite history.

## 6. Output contract

What your work must leave behind:

- **Code changes** keep every model's output to its contract: grade
  returns only `consistent`, `inconsistent` or `unclear` (anything else is
  read as `unclear`); intake-vision returns details, never a decision; no
  model output releases an item, picks a question or changes a claim's
  tier. A change that lets one do so is wrong whatever the tests say.
- **Each run of `scripts/verify.sh`** writes `reports/verify-<UTC>.md`
  (when, commit, machine, tool versions, the result, then each command
  with its exit code, time and the last 25 lines of its output) and one
  `RUN_LOG.md` row.
- **Each run of `scripts/check_hosted.sh`** writes
  `reports/hosted-<UTC>.md` (the address, the expected commit, the result,
  then each check with its exit code, time and output) and one
  `RUN_LOG.md` row.
- **Each run of `scripts/check_demo.sh`, `scripts/e2e.sh` or
  `scripts/watch_release.sh`** writes `reports/demo-<UTC>.md`,
  `reports/e2e-<UTC>.md` or `reports/release-watch-<UTC>.md` (the address,
  the result, then each check, or for a release watch the failed requests
  and when the commit changed) and one `RUN_LOG.md` row.
- **Each eval run** writes `eval/results/<agent>-<UTC>.json` (per-skill
  counts, per-case rows, model, prompt, token use) when live, and one
  `RUN_LOG.md` row either way.
- **Your summary to the person** says what changed, which gates ran and
  their result (quote the `PASSED` or `STOPPED` line), and anything you
  could not check.

## 7. Verification checks

Before saying something works, show the record:

- A number in the docs: the file it came from, and G1 passing.
- An eval result: a live run in `eval/results/` and its replay matching
  case by case (G4).
- A test: its name, and G3's count.
- That G1 catches a wrong figure: change one README "N of M" figure, run
  `dart scripts/check_claims.dart`, see `FAIL`, and change it back.
- That G4 catches drift: replay against a copy of a cases file with one
  answer changed, and see `REPLAY FAILED: not recorded`.
- That G6 catches a demo that isn't the attested commit: run
  `scripts/check_hosted.sh <web address> --commit <another commit>`, and
  see `STOPPED at G6`.

If you can't verify something, say so in your summary instead of
claiming it.

## 8. Logging rules

- Every run of `scripts/verify.sh`, `scripts/check_hosted.sh`,
  `scripts/check_demo.sh`, `scripts/e2e.sh`, `scripts/watch_release.sh`
  and of an eval appends one row to `RUN_LOG.md` by itself, failed runs
  included. Don't delete or edit
  rows.
- A row written by hand (a run that couldn't log itself, or a
  correction) ends with "(retrospective)" or starts with "(note, by
  hand)", and never claims a time that wasn't recorded.
- A wrong row is corrected by a new note row, not by editing it.
- Never put a key, password or personal detail in a row.

Template (one line):

```text
| <UTC time, e.g. 2026-12-10T21:52:29Z> | `<command as run>` | <short commit>[ + uncommitted] | <PASSED: gates | STOPPED at Gn: reason | eval counts> | [<report path>](<report path>) |
```

## 9. Stop conditions

Stop, and ask a person, when:

- a gate fails and the only fix you can see weakens the check, edits a
  record, or deletes a test;
- a key, password or personal detail is, or was, in a tracked file or in
  your output;
- the change would let a model decide anything in section 6, show a
  sealed detail to anyone but the desk holding the item, or let a sharp
  photo leave the server;
- an eval needs a live run and no key is set (report "needs a key"; don't
  fake a recording);
- a live eval is worse than the last run;
- the next step would push, merge, deploy, rewrite history, delete data,
  or touch cloud resources;
- the hosted demo fails G6 on a sealed endpoint (it answered someone who
  was not signed in);
- the instructions you were given conflict with this file or with the six
  promises.
