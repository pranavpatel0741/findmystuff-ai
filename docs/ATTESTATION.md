# Verified-data attestation

What FindMyStuff AI shows people, and what its README claims, each with
where it comes from. Nothing here is a model's opinion presented as a
fact: where a value is a model's output, it says so.

**Labels**

| Label | Meaning |
|---|---|
| Record | A file in this repository, written by the program that measured it (`lost_and_found_server/eval/results/`, `eval/recordings/`, `reports/`) |
| Script output | Computed by code in this repository at run time, by a fixed rule; run it again and you get it again |
| Local evidence | Seen on the developer's machine and written up in the repository, with no saved machine-readable record |
| External source | A page or service outside the repository (CI run, price lists) |
| Model inference | A Gemini output. Never a decision |
| Your input | What a person entered or decided: desk staff, an owner, a finder, or the developer labelling eval cases |
| Missing | Not measured, so not claimed |

## What the app shows

| Field | Shown to | Label | From |
|---|---|---|---|
| Blurred public photo | Everyone searching | Script output | `blur_view`: shrunk, blurred, metadata stripped, made on the server from the desk's photos; a frame flagged as personal is never used |
| Category | Everyone searching; staff | Your input | The desk's category tap at intake (`intake_endpoint.dart`) |
| Which desk holds it, when it came in | Everyone searching; staff | Record | The item's row, written at intake |
| Search results | The owner who searched | Script output over model inference | Gemini embeddings, then a fixed cut-off and kind check in code (`match.dart`); no score is shown |
| Sealed details (marks, damage, writing, contents) | The desk holding the item | Model inference, checked | intake-vision reads them; intake-check re-reads damage and writing blind; what it can't confirm waits for the desk's "It's there / Not there" (your input) |
| Personal-frame flags | The desk | Model inference | intake-vision's `pii_frames` |
| The 3 ownership questions | The claimant | Script output | `selectChallenge`: fixed templates over the sealed details; a model never writes one |
| A verdict on each answer | The desk | Model inference | grade: only `consistent`, `inconsistent` or `unclear`; anything else is read as `unclear` |
| Pass or fail | The desk | Script output | `challengePassed`: 2 consistent of 3; unclear never counts; an answer graded inconsistent fails |
| "Unverifiable" | The desk | Script output | Fewer than 2 usable details |
| Evidence tier | The desk | Script output | `evidenceTier`, by rule; identity is never a tier |
| Owner's own photo against the finder's | The desk | Model inference | photo-check, one detail at a time; it can't change the tier |
| Release | The owner, the desk | Your input | A staff member's signature, with a reason when the evidence is weak |
| Pickup code | The owner | Script output | Random, set at release; checked at the holding desk |
| The record of every search, answer and change | Staff | Record | Database rows written as each happens |

## What the README claims

| Claim | Label | Where to check it |
|---|---|---|
| Grade eval 27 of 27, gemini-3.1-flash-lite (Nov and Dec 2026) | Record | `lost_and_found_server/eval/results/grade-2026-11-04T05-28-48-808211Z.json`; `lost_and_found_server/eval/results/grade-2026-12-10T21-52-29-226591Z.json`; `lost_and_found_server/eval/results/grade-2026-12-10T22-15-51-028687Z.json` (after the writing fix), replayed by G4 |
| Grade eval 27 of 27 on gemini-3.8-flash | Record | `lost_and_found_server/eval/results/grade-2026-11-02T06-32-40-424975Z.json` |
| 0 of 6 injection attempts fooled the grader | Record | The per-case rows of `lost_and_found_server/eval/results/grade-2026-12-10T22-15-51-028687Z.json`, and of the run before it |
| Impostor guesses after the writing fix: 0 of 24 that shouldn't pass graded consistent | Record | `lost_and_found_server/eval/results/grade-2026-12-10T22-16-52-866722Z.json`, replayed by G4 |
| Impostor guesses, first run: 2 of 24 graded consistent, which led to the fix | Record | `lost_and_found_server/eval/results/grade-2026-12-10T21-52-50-756929Z.json` (its recording was replaced, so it is no longer replayed) |
| The writing rubric was tightened (grade-writing version 1 to 2) | Record | `lost_and_found_server/skills/grade-writing/SKILL.md`; the failed replay and the two live re-records in `RUN_LOG.md`, 22:15:07Z to 22:16:52Z |
| Search: owner's item shown in 168 of 168 reports | Record | `lost_and_found_server/eval/results/match-2026-11-09T05-44-24-178769Z.json`; `lost_and_found_server/eval/results/match-2026-12-10T21-53-41-824952Z.json` (no longer replayed: its recording was replaced when the twins were added) |
| Search with near-identical twins: owner's item kept in 168 of 168 reports; in the top three in 166, first in 119 | Record | `lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json` (rule `relative/4`), replayed by G4 |
| The first run with twins: 168 of 168 kept, first in 125, under `relative/3` | Record | `lost_and_found_server/eval/results/match-2026-12-10T22-43-03-969244Z.json` (its recording was replaced when the rule changed, so it is no longer replayed; ranks differ by live variation, not the rule) |
| Owner's item not at the desk: its twin shown in 168 of 168 reports, first in 135 | Record | The rows marked `"held": false` in `lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json` |
| On the same recorded scores, `relative/3` and `relative/4` differ in 5 of 336 fixture searches (one more lookalike shown each) | Script output | Printed by `dart run bin/eval_match.dart --replay eval/recordings/match.json` (G4) |
| Search rule `relative/4`: items of another kind don't set the cut-off for the kind the owner named | Record | `lost_and_found_server/lib/src/services/match.dart` (`cutoffOf`); tests in `lost_and_found_server/test/unit/match_test.dart`; D-11 in `docs/DECISIONS.md`, decided by the developer ("Yes, fix it", 10 December) |
| Twin claims that passed the questions: 1 of 10 under the current rule | Record | `lost_and_found_server/eval/results/claims-2026-12-10T22-50-07-600313Z.json`, replayed by G4 |
| Twin claims that passed in the first run, under rule 1: 5 of 10 | Record | `lost_and_found_server/eval/results/claims-2026-12-10T22-43-43-392054Z.json` (its recording was replaced by the rerun) |
| Owners' claims on their own item: 10 of 10 passed; misremembering one detail, none passed | Record | `lost_and_found_server/eval/results/claims-2026-12-10T22-50-07-600313Z.json` |
| The twins, the owners' answers and the misremembered details | Your input | Written by the developer: `lost_and_found_server/test/fixtures/match_twins.json`, `claim_answers.json` |
| Photo comparison on the desk's stored records (18 items, 28 reports): owner's item in the top three in 17 of 18 words-only searches, 18 of 18 with a photo; under `relative/3`, the words-only "sneakers" owner saw nothing | Record | `lost_and_found_server/eval/results/photo-match-2026-12-10T23-33-55-895405Z.json`, replayed by G4 from each photo's sha256; manifest `lost_and_found_server/eval/photos/database/manifest.json`; the Objectron frames are never committed (`docs/HONEST_RUN.md` section 8) |
| Its first live run, under `relative/3`: nothing shown for 5 of 28 words-only searches without the owner's item | Record | `lost_and_found_server/eval/results/photo-match-2026-12-10T23-26-22-534345Z.json` (its recording was replaced when the rule changed, so it is no longer replayed) |
| The owners' words in that run | Model inference | Written by Claude from the owners' photos |
| Text, photo and combined search compared on independently taken photos | Missing | The comparison (`bin/eval_photo_match.dart`) is built and tested offline with stand-in photos; real photos aren't taken yet (`lost_and_found_server/eval/photos/README.md`) |
| Search: 2.6 of 29 items shown on average (Nov); 2.3 (Dec) | Record for Dec (from its per-report rows); Local evidence for Nov (printed by the run, not saved) | `lost_and_found_server/eval/results/match-2026-12-10T21-53-41-824952Z.json` |
| Search on real items: 15 of 15 owners | Local evidence | `eval/README.md#search`; the items' photos are not published |
| intake-check: flagged the invented dent; 22 of 23 correct details confirmed | Local evidence | `eval/README.md#intake-check` |
| In the app, a wrong claim on item #7: Gemini graded both answers inconsistent, the claim stopped at "Could not be verified", and the desk rejected it with a reason (10 Dec) | Local evidence | `docs/walkthrough/README.md#5-a-claim-that-fails-and-the-desk-says-no`, screenshots 27 to 33 |
| intake-vision: 0 of 7 items reached 3 distinguishing details | Record | `lost_and_found_server/eval/results/intake-vision-2026-11-30T17-03-55-309831Z.json` |
| 1,548 tests pass (server 1,199, app 323, adapters 26) | External source | CI run 49016950732 on commit `79b4f4b`, 12 December 2026. Locally: 1,199 server (216 unit), 26, 323 in `reports/verify-2026-12-12T19-56-30Z.md` |
| App line coverage 89%; server about 90% | Local evidence | Measured with `--coverage`; no report saved, as the README says |
| Scrolling from about 2 to 60 frames a second | Local evidence | Commit `ff58b09` |
| Gemini cost per call and per item | Record × External source | Token counts in each eval result, at Google's list prices (Nov 2026) |
| Hosting about $32 a month | External source | An estimate from Azure's prices, not a bill |
| How real impostors and real owners do | Missing | Needs a supervised trial |
| Response times; time from hand-in to listing | Missing | Listed under "Worth measuring next" |

## Traces

| Figure | Produced by | Record | Re-checked by |
|---|---|---|---|
| 27 of 27 graded as expected | `dart run bin/eval_grade.dart --record eval/recordings/grade.json` (live, 2026-12-10T22:15:51Z, after the writing fix) | `lost_and_found_server/eval/results/grade-2026-12-10T22-15-51-028687Z.json` | G4: `--replay eval/recordings/grade.json`, "the same as the live run ... case by case" |
| 0 of 24 false accepts | `dart run bin/eval_grade.dart --record eval/recordings/impostor.json test/fixtures/impostor_cases.json` (live, 22:16:52Z, after the writing fix) | `lost_and_found_server/eval/results/grade-2026-12-10T22-16-52-866722Z.json` | G4, the same way |
| 2 of 24 false accepts, before the writing fix | The same command (live, 21:52:50Z) | `lost_and_found_server/eval/results/grade-2026-12-10T21-52-50-756929Z.json` | G1 checks the figure against the file; no longer replayed, because the rubric change replaced its recording |
| 168 of 168 owners kept their item, twins in the pool | `dart run bin/eval_match.dart --record eval/recordings/match.json` (live, 23:33:01Z, rule `relative/4`) | `lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json` | G4, the same way |
| 17 of 18 words-only photo comparison searches had the owner's item in the top three | `dart run bin/eval_photo_match.dart --record eval/recordings/photo-match-database.json eval/photos/database/manifest.json` (live, 23:33:55Z, rule `relative/4`) | `lost_and_found_server/eval/results/photo-match-2026-12-10T23-33-55-895405Z.json` | G4: `--replay` with the same files, no photos needed; G1 counts the rows of each search mode |
| 166 of 168 in the top three | The same run | `lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json` | G4; G1 counts the rows' ranks |
| 1 of 10 twin claims passed | `dart run bin/eval_claims.dart --record eval/recordings/claims.json` (live, 22:50:07Z) | `lost_and_found_server/eval/results/claims-2026-12-10T22-50-07-600313Z.json` | G4: `--replay eval/recordings/claims.json` |
| 5 of 10 twin claims passed, rule 1 | The same command, live at 22:43:43Z, before the rule changed | `lost_and_found_server/eval/results/claims-2026-12-10T22-43-43-392054Z.json` | G1 checks the figure against the file; not replayed |
| 216, 26 and 323 tests pass | `scripts/verify.sh`, gate G3 | `reports/verify-2026-12-12T19-56-30Z.md` | G3 compares the counts with the README's "Expected" line |
| Every figure above agrees with its file | `scripts/verify.sh`, gate G1 | `reports/verify-2026-12-12T19-56-30Z.md` | A planted wrong figure made G1 fail ([HONEST_RUN.md](HONEST_RUN.md)) |

## Ethics gate: privacy and honesty

**Privacy.** The system holds what a desk needs to hand an item back and
no more. The photo agent is told never to record names, card, account, ID
or student numbers, barcodes, serial numbers or key cuts, and to flag any
frame where such things are legible; flagged frames never become the
public photo. Owners see only a blurred photo, the category and the desk.
Sealed details go only to the desk holding the item, never to an
assistant unless that setting is turned on. In the repository, gate G0
checks that no secret or personal file is tracked, that the ignore rules
still hide them, that nothing shaped like a key is in any file, that no
campus email address but a placeholder appears, and that no commit in the
history holds a secret (gitleaks).

**Honesty.** Gate G1 checks every figure in the README and the docs that
cites a saved result against that file, every `frictional-run.json`
command against the README line it cites, and that the gate lists agree.

Output of both gates, copied from the run with every gate including the
database tests ([report](../reports/verify-2026-12-12T19-56-30Z.md),
2026-12-12T19:56:30Z, commit 79b4f4b with this change's uncommitted work).
Only the report's code fences were taken out. "(no output)" means the
check printed nothing, which for G0 means nothing was found. The report
keeps the last 25 lines of each step, and says so; `dart
scripts/check_claims.dart` prints every claim it checks.

```text
#### G0 no secret file is tracked or about to be added

`! git ls-files -co --exclude-standard | grep -iE '(^|/)passwords\.yaml$|(^|/)\.env$|(^|/)\.env\.(local|development|production|test)$|\.local\.md$|(^|/)settings\.local\.json$|\.(pem|p12|pfx|jks|keystore)$|(^|/)id_(rsa|ed25519)$|objectron'` exited 0 after 0 s

(no output)

#### G0 the ignore rules still hide the secret files

`for f in lost_and_found_server/config/passwords.yaml lost_and_found_server/.env deploy/azure/demo-accounts.local.md; do git check-ignore -q --no-index "$f" && echo "ignored: $f" || { echo "NOT ignored: $f"; exit 1; }; done` exited 0 after 0 s

ignored: lost_and_found_server/config/passwords.yaml
ignored: lost_and_found_server/.env
ignored: deploy/azure/demo-accounts.local.md

#### G0 no key or private key in the files (locations only)

`! git grep --untracked -nIE 'AIza[0-9A-Za-z_-]{35}|sk-ant-[A-Za-z0-9_-]{20,}|-----BEGIN ([A-Z]+ )?PRIVATE KEY-----|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{36}|xox[baprs]-[A-Za-z0-9-]{10,}' | cut -d: -f1,2 | grep .` exited 0 after 0 s

(no output)

#### G0 no campus email address but the placeholder

`! git grep --untracked -nIE '[A-Za-z0-9._%+-]+@(northeastern\.edu|husky\.neu\.edu)' | grep -v 'you@northeastern\.edu' | cut -d: -f1,2 | grep .` exited 0 after 0 s

(no output)

#### G0 gitleaks: every commit in the history

`gitleaks git . --redact --no-banner --log-level warn` exited 0 after 3 s

(no output)

#### G1 claims match their records

`dart scripts/check_claims.dart` exited 0 after 1 s

(the last 25 of 96 lines; run the command for the rest)
ok    docs/portfolio/case-study.md:65 "1 of 10" from claims-2026-12-10T22-50-07-600313Z.json
ok    docs/portfolio/case-study.md:71 "166 of 168" from match-2026-12-10T23-33-01-890807Z.json
ok    docs/portfolio/case-study.md:72 "168 of 168" from match-2026-12-10T23-33-01-890807Z.json
ok    docs/portfolio/case-study.md:79 "0 of 24" from grade-2026-12-10T22-16-52-866722Z.json
ok    docs/portfolio/case-study.md:80 "27 of 27" from grade-2026-12-10T22-15-51-028687Z.json
ok    frictional-run.json setup "cd lost_and_found_server && dart pub get" cites README.md:874
ok    frictional-run.json setup "cd findmystuff_agents && dart pub get" cites README.md:875
ok    frictional-run.json setup "cd lost_and_found_flutter && flutter pub get" cites README.md:876
ok    frictional-run.json test "cd lost_and_found_server && dart test test/unit" cites README.md:882
ok    frictional-run.json test "cd findmystuff_agents && dart test" cites README.md:883
ok    frictional-run.json test "cd lost_and_found_flutter && flutter test --no-pub" cites README.md:884
ok    frictional-run.json test "cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/grade.json" cites README.md:895
ok    frictional-run.json test "cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json" cites README.md:896
ok    frictional-run.json test "cd lost_and_found_server && dart run bin/eval_match.dart --replay eval/recordings/match.json" cites README.md:897
ok    frictional-run.json test "cd lost_and_found_server && dart run bin/eval_claims.dart --replay eval/recordings/claims.json" cites README.md:898
ok    frictional-run.json test "cd lost_and_found_server && dart run bin/eval_photo_match.dart --replay eval/recordings/photo-match-database.json eval/photos/database/manifest.json" cites README.md:899
ok    frictional-run.json test "scripts/verify.sh" cites README.md:914
ok    docs/findmystuff.card.md lists the same gates as AGENTS.md
ok    scripts/verify.sh lists the same gates as AGENTS.md
ok    lost_and_found_server/eval/recordings/impostor.json names its live run
ok    lost_and_found_server/eval/recordings/grade.json names its live run
ok    lost_and_found_server/eval/recordings/photo-match-database.json names its live run
ok    lost_and_found_server/eval/recordings/match.json names its live run
ok    lost_and_found_server/eval/recordings/claims.json names its live run
95 claims checked, 0 wrong.
```

Result: PASSED: G0, G1, G2, G3, G4, G5

## Signature

I have read this attestation, checked that the labelled sources say what
it says they do, and confirm that the gate output above comes from a run
on my machine.

Name: ______________________

Signature: ______________________

Date: ______________________
