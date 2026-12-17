# For graders, and for their agents

How to check FindMyStuff AI yourself: what to run, what it should print,
and what each check needs. No Gemini key is given, and none is needed for
any check below; section 5 says why and what replaces it. The demo
accounts' passwords are not in this repository: they are in
`demo-accounts.md`, uploaded to Canvas with the submission.

Grade the final commit named in the Canvas submission: after cloning,
`git checkout <final commit>`. Every command runs from the repository's
root folder.

## 1. No key, no network, no Docker (about 5 minutes)

You need Git and Flutter 3.38.5, which brings Dart 3.10. The packages are
fetched once (this needs the internet); nothing after that does.

```bash
git clone https://github.com/pranavpatel0741/findmystuff-ai.git && cd findmystuff-ai
(cd lost_and_found_server && dart pub get) && (cd findmystuff_agents && dart pub get) && (cd lost_and_found_flutter && flutter pub get)
scripts/verify.sh
```

It should end `PASSED: G0, G1, G2, G3, G4`:

| Gate | What it checks |
|---|---|
| G0 | No secret, password file or private photo is tracked, in the tree or the history (gitleaks) |
| G1 | 128 checks: every "N of M" (109 of them) on a line that links a saved eval result, in README.md, AGENTS.md, docs/findmystuff.card.md, docs/HONEST_RUN.md, docs/ATTESTATION.md and docs/portfolio/case-study.md, matches that result; the README's commands match `frictional-run.json`; the gate lists agree; each recording names its live run |
| G2 | The analyzers and the formatter, on all three packages |
| G3 | 219 server unit tests, 29 adapter tests and 342 app tests pass |
| G4 | The five recorded live evals replay case by case and come out the same as the live run |

Each run writes `reports/verify-<time>.md` and adds a row to
[RUN_LOG.md](RUN_LOG.md). `flutter pub get` rewrites the committed
`lost_and_found_flutter/macos/Flutter/GeneratedPluginRegistrant.swift` on
any machine (and a few Xcode files on a Mac), so the report's commit says
"+ uncommitted"; nothing else changes.
The first failing gate stops the run with `STOPPED at Gn` and the lines
that failed.

## 2. With Docker

The database tests (gate G5: all 1,211 server tests, the 992 integration
tests among them, against a real database). They use ports 9090 and 9091
on this machine. A fresh clone has no passwords for the test containers,
so the first line makes throwaway ones, as CI does, into
`lost_and_found_server/.env` (git ignores it; an existing one is kept),
and the second hands the test ones to the tests:

```bash
(cd lost_and_found_server && [ -f .env ] || (umask 077; for n in DEV_DB DEV_REDIS TEST_DB TEST_REDIS; do echo "${n}_PASSWORD=$(openssl rand -hex 16)"; done > .env))
export SERVERPOD_PASSWORD_database="$(sed -n 's/^TEST_DB_PASSWORD=//p' lost_and_found_server/.env)" SERVERPOD_PASSWORD_redis="$(sed -n 's/^TEST_REDIS_PASSWORD=//p' lost_and_found_server/.env)"
scripts/verify.sh --with-db
```

These three lines were run on a fresh clone of `6dce25f` on 16 December
2026, under a separate Compose project name so the developer's own test
database wasn't touched, and ended `PASSED: G0, G1, G2, G3, G4, G5`
([report](reports/verify-2026-12-16T05-20-44Z.md)). If the test database was
first started with other passwords, remove it before making new ones:
`(cd lost_and_found_server && docker compose down -v)`.

It should end `PASSED: G0, G1, G2, G3, G4, G5`.

The whole app, from the same images as the hosted demo, with no key. It
uses ports 3080, 8080 and 8095, takes about 80 seconds to start, and
writes new demo passwords into `deploy/azure/demo-accounts.local.md`
(git ignores it):

```bash
deploy/local/up.sh
scripts/check_demo.sh http://localhost:3080
```

`check_demo` signs in as each account and only reads. It should end
`PASSED: 17 ok, 0 failed, 1 skipped`: the skip is the demo items, because
handing one in needs Gemini to read its photos. Open
http://localhost:3080 to use the app. To stop it:

```bash
docker compose -f deploy/local/compose.yaml down
```

[docs/DEMO-ACCOUNTS.md](docs/DEMO-ACCOUNTS.md#run-it-on-your-own-machine)
has the same steps with more detail.

## 3. The hosted demo on Azure

https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io

Sign in with an account from `demo-accounts.md` (Canvas).
[docs/DEMO-ACCOUNTS.md](docs/DEMO-ACCOUNTS.md) says what each role can
do, and what is already in the demo to try.

Two checks you can run against it, both read-only:

```bash
scripts/check_hosted.sh https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io --commit <final commit>
scripts/check_demo.sh https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io <path to demo-accounts.md>
```

- `check_hosted.sh` (gate G6) signs in as no one. It checks that the demo
  runs the commit you name, keeps sign-up closed, and refuses anyone not
  signed in on each of the 9 endpoints with sealed details that it lists
  (`sealed=` in the script, checked against this checkout's endpoints). It
  should end `PASSED`.
- `check_demo.sh` signs in as each account in the file and checks it
  against docs/DEMO-ACCOUNTS.md: roles, desks and staff, what a student is
  refused, the demo items, and the students' reports and claims. It
  should end `PASSED` with 0 failed. The Canvas file has 6 of the 9
  accounts, so it runs fewer checks than the developer's own run with all
  9 (`PASSED: 33 ok, 0 failed, 0 skipped`,
  [report](reports/demo-2026-12-15T05-37-04Z.md)).

## 4. Checking the claims

- [README.md](README.md#why-you-can-believe-it), first section: what was
  measured, and the command that reproduces each figure.
- [docs/ATTESTATION.md](docs/ATTESTATION.md): every field the app shows
  and every figure the README states, each labelled record, script
  output, local evidence, external source, model inference, your input or
  missing, with where to check it.
- [docs/HONEST_RUN.md](docs/HONEST_RUN.md): the break attempts, with
  their real output, and what the system can't know.
- `dart scripts/check_claims.dart` (gate G1 on its own) prints each figure
  it checked and the result file it read.
- Add `--show` to a grade or claims replay to see, for every model call,
  what the model was given and what it answered:

  ```bash
  (cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json --show)
  ```

## 5. What needs a Gemini key, and why none is given

A key is needed only to read a new item's photos, to search on a local
demo, and to record an eval live (`--record`). The key is a paid secret,
so it isn't shared; [docs/DECISIONS.md](docs/DECISIONS.md) D-12 says why
the app uses Gemini. Instead, every live eval behind a figure was
recorded, and gate G4 replays it with no key or network. A replay fails
if a prompt, rubric, case or model has changed since it was recorded,
because that request was never recorded.

The hosted demo has its own key in Azure Key Vault, so photos and search
work there.

## 6. For an agent checking this repository

- Read [AGENTS.md](AGENTS.md) first: the gates, the rules a change must
  keep, and when to stop and ask a person. The card,
  [docs/findmystuff.card.md](docs/findmystuff.card.md), says what the
  system can and can't tell you, and what each command prints.
- Safe to run, writing only to `reports/` and `RUN_LOG.md`:
  `scripts/verify.sh` (with or without `--quick` or `--with-db`), the
  `--replay` evals, `scripts/check_claims.dart`, `scripts/check_hosted.sh`
  and `scripts/check_demo.sh`.
- Don't run: `--record` (it needs a key and overwrites a recording),
  `scripts/e2e.sh` or `bin/seed_demo.dart` against the hosted demo (they
  change its data), or anything in `deploy/azure/` (it changes the cloud).
- Who did what: [CONTRIBUTIONS.md](CONTRIBUTIONS.md). Why things are as
  they are: [docs/DECISIONS.md](docs/DECISIONS.md) and
  [FRICTIONAL.md](FRICTIONAL.md). What was predicted before the runs:
  [PREDICTIONS.md](PREDICTIONS.md). The clean-machine runs:
  [VERIFICATION.md](VERIFICATION.md).

## 7. Known limits

- Text, photo and combined search are not compared on photos taken apart
  from the desk's yet; the comparison is built and replayed on the desk's
  stored records only.
- The one thing it can't verify is whether the person is the owner: a
  lucky guess about a common thing is a right answer, so a person signs
  every release (the README's one limitation).
- The photo reader found fewer details than its own target of 3 on every
  one of 7 everyday items tried (local evidence).
- How real owners and real impostors behave is not measured: every case
  was written for the evals, not collected.
- The video ([docs/video/](docs/video/FindMyStuff-AI-Who-Gets-the-Watch.mp4),
  5 min 54 s) is narrated by a generated voice, except its terminal
  segment, which keeps the developer's own voice; that segment was typed
  by VHS from a tape, uncut ([docs/video-script.md](docs/video-script.md)).
