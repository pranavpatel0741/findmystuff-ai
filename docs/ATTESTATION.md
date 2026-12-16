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
| Model inference | A model's output: Gemini's at run time, or, where a row says so, Claude's when it wrote test inputs. Never a decision |
| Your input | What a person entered or decided: desk staff, an owner, a finder, or the developer labelling eval cases |
| Missing | Not measured, so not claimed |

## What the app shows

| Field | Shown to | Label | From |
|---|---|---|---|
| Blurred public photo | Everyone searching | Script output | `blur_view`: shrunk, blurred, metadata stripped, made on the server from the desk's photos; a frame flagged as personal is never used |
| Category | Everyone searching; staff | Your input | The desk's category tap at intake (`intake_endpoint.dart`) |
| Where it was found, and what the finder told the desk | The desk holding the item | Your input | Typed by staff at intake; the finder's note is also given to intake-vision, which may turn a detail no photo shows into a sealed detail (`finder_reported`) |
| The desks: names, where they are, opening hours | Everyone | Record | The desk rows, set up by an admin (`docs/DEMO-ACCOUNTS.md` for the demo's three) |
| Which desk holds it, when it came in | Everyone searching; staff | Record | The item's row, written at intake |
| Search results | The owner who searched | Script output over model inference | Gemini embeddings, then a fixed cut-off and kind check in code (`match.dart`); no score is shown |
| Sealed details (marks, damage, writing, contents) | The desk holding the item | Model inference, checked | intake-vision reads them; intake-check re-reads damage and writing blind; what it can't confirm waits for the desk's "It's there / Not there" (your input) |
| Personal-frame flags | The desk | Model inference | intake-vision's `pii_frames` |
| An owner's loss report: their words, and each detail marked sure or not sure | The owner; the desk holding an item they claim | Your input | Typed by the owner; a "not sure" detail counts for less in search (`unsureWeight`, 0.4, in `match.dart`), a kind they aren't sure of doesn't filter by kind, and the mark goes with the detail into the desk's match notes |
| The 3 ownership questions | The claimant | Script output | `selectChallenge`: fixed templates over the sealed details; a model never writes one |
| The claimant's answers, and their own photo if they add one | The desk holding the item | Your input | Typed or picked by the claimant, from memory; they go only to that desk |
| A verdict on each answer | The desk | Model inference | grade: only `consistent`, `inconsistent` or `unclear`; anything else is read as `unclear` |
| Pass or fail | The desk | Script output | `challengePassed`: 2 consistent of 3; unclear never counts; an answer graded inconsistent fails |
| "Unverifiable" | The desk | Script output | Fewer than 2 usable details |
| Evidence tier | The desk | Script output | `evidenceTier`, by rule; identity is never a tier |
| Owner's own photo against the finder's | The desk | Model inference | photo-check, one detail at a time; it can't change the tier |
| Release | The owner, the desk | Your input | A staff member's signature, with a reason when the evidence is weak |
| Status words: for the owner Answered, Not verified ("Could not be verified"), Ready for pickup, Collected; for the desk Listed, Needs a check, Needs a decision | The owner; the desk | Script output | Each item's and claim's state, set by rule as it moves; a failed challenge and a desk's no read the same to the owner |
| Pickup code | The owner | Script output | Random, set at release; checked at the holding desk |
| The record of every search, answer and change | Staff | Record | Database rows written as each happens |
| Re-match alert ("Report #10 may be for item #3") | The owner; the desk holding the item | Script output over model inference | When a desk logs an item, each open report is searched again with the same embeddings, cut-off and kind check as search; `seal/operations.dart` writes a `report_alert` row. No score is shown |
| The claimant's report against the record, field by field (Same, Different, Check) | The desk | Script output | Match notes (`match_notes.dart`, `compareText`): word matches by rule, no model |
| Each sealed detail's status: confirmed, doubtful, "It's there", "Not there" | The desk | Model inference, then your input | intake-check's blind re-read marks a detail confirmed or doubtful; the desk's tap settles a doubtful one, and until then it stays out of the questions |
| Today tiles and inbox counts, including items due for disposal | The desk | Script output | Counts of database rows (`console.dart`); "due for disposal" is a date rule, `dueForDisposal` in `retention.dart` |
| What the assistants return: staff MCP (8 tools) and the campus agent over A2A | A staff member's assistant; a student's agent | Script output | The same endpoints and seal as the app (`findmystuff_agents/lib/src/staff_mcp.dart`, `campus_a2a.dart`). No tool can release an item; the campus agent only searches, and claiming stays in the app |

## Given to Gemini, and kept from it

| Agent | Given to Gemini | Kept from it |
|---|---|---|
| intake-vision | The desk's photos, the category tapped, and the finder's note if there is one | Who found it, who may own it, any report |
| intake-check | The photos and the details recorded from them, damage and writing re-read without what the first read found | The same |
| embed | An item's stored words (kind, colours, brand, material, marks, writing, where found) and its first photo; an owner's report words | Who the owner is, and who handed the item in |
| grade | One question, one sealed detail, one answer, as values in JSON | The other details and answers, the photos, who is claiming, the item's history |
| photo-check | The claimant's own photo, 3 of the finder's photos, one detail at a time | Who is claiming, the answers, the evidence tier |

No model is given a password, a pickup code, a decision to make or the record of who signed a release. The model, prompt and skill of each call are stored with its result.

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
| The twins, the owners' answers and the misremembered details | Your input | Written by the developer, like every eval case; Claude typed them into the fixture files, so those commits carry its co-author line: `lost_and_found_server/test/fixtures/match_twins.json`, `claim_answers.json` |
| Photo comparison on the desk's stored records (18 items, 28 reports): owner's item in the top three in 17 of 18 words-only searches, 18 of 18 with a photo; under `relative/3`, the words-only "sneakers" owner saw nothing | Record | `lost_and_found_server/eval/results/photo-match-2026-12-10T23-33-55-895405Z.json`, replayed by G4 from each photo's sha256; manifest `lost_and_found_server/eval/photos/database/manifest.json`; the Objectron frames are never committed (`docs/HONEST_RUN.md` section 8) |
| Its first live run, under `relative/3`: nothing shown for 5 of 28 words-only searches without the owner's item | Record | `lost_and_found_server/eval/results/photo-match-2026-12-10T23-26-22-534345Z.json` (its recording was replaced when the rule changed, so it is no longer replayed) |
| The owners' words in that run | Model inference | Written by Claude from the owners' photos |
| Text, photo and combined search compared on independently taken photos | Missing | The comparison (`bin/eval_photo_match.dart`) is built and tested offline with stand-in photos; real photos aren't taken yet (`lost_and_found_server/eval/photos/README.md`) |
| Search: 2.6 of 29 items shown on average (Nov); 2.3 (Dec) | Record for Dec (from its per-report rows); Local evidence for Nov (printed by the run, not saved) | `lost_and_found_server/eval/results/match-2026-12-10T21-53-41-824952Z.json` |
| Search on real items: the owner's item shown for 15 of 15 with a short phrase or a sentence, 14 of 15 with two or three words | Local evidence | `eval/README.md#search`; the items' photos are not published |
| intake-check: flagged the invented dent; 22 of 23 correct details confirmed | Local evidence | `eval/README.md#intake-check` |
| In the app, a wrong claim on item #7: Gemini graded both answers inconsistent, the claim stopped at "Could not be verified", and the desk rejected it with a reason (10 Dec) | Local evidence | `docs/walkthrough/README.md#5-a-claim-that-fails-and-the-desk-says-no`, screenshots 27 to 33 |
| intake-vision: 0 of 7 items reached 3 distinguishing details | Record | `lost_and_found_server/eval/results/intake-vision-2026-11-30T17-03-55-309831Z.json` |
| intake-vision, the same run: 1–2 details per item, brand or printed text on five of the seven, one invented dent | Local evidence | Printed by that run; the saved result holds only the pass count and token totals |
| Section 3 of "Engineering problems": scores of 0.57–0.80 (unrelated), 0.70–0.92 (lookalikes) and 0.90–0.97 (the owner's item); 5.3 and 2.6 items shown; 11/15 with 4 searches empty, and 14/15 for two or three words; 7 to 8 and 1 to 2 shown for nonsense; every owner's item at least 1.7 deviations above the average | Local evidence | Printed by the November search runs and written up in `lost_and_found_server/eval/README.md#search`; of these, only 168 of 168 is in a saved file (`match-2026-11-09T05-44-24-178769Z.json`) |
| Section 4 of "Engineering problems": 145 thinking tokens for a 5-token answer; 914 thinking tokens on 3,929 in; lite models found 2 details where Flash found 3 to 5 | Local evidence | Measured in November, written up in `lost_and_found_server/eval/README.md#cost` |
| 1,582 tests pass (server 1,211: 219 unit and 992 integration; app 342; adapters 29) | Record | `reports/verify-2026-12-16T05-30-56Z.md` (every gate, G0 to G5, on this machine, 16 December 2026, at `3d9eb9e` with nothing uncommitted). CI runs the same suites on every pull request (External source) |
| App line coverage 89%; server about 90% | Local evidence | Measured with `--coverage`; no report saved, as the README says |
| Scrolling from about 2 to 60 frames a second | Local evidence | Commit `ff58b09` |
| Gemini cost per call and per item: grading $0.00022 (Flash $0.0012); an item's photos $0.0026 (before: $0.0085); intake check $0.005 to $0.011; photo check $0.0022 | Local evidence × External source | Token counts measured per call in November and written up in `lost_and_found_server/eval/README.md#cost`, at Google's list prices (Nov 2026). The saved eval results hold token totals for their own runs, not these per-call figures |
| The local security scanners (Semgrep, zizmor, actionlint, hadolint, Trivy, Checkov, OSV-Scanner, gitleaks) report clean | Local evidence | Run on 30 November 2026; their output wasn't saved. gitleaks, Semgrep and zizmor also run in CI on every pull request (External source) |
| Rendering: 0–3% of frames over 20 ms on phone and tablet (0–2.7% on the WebAssembly build), down from 40–80% | Local evidence | Measured on the developer's devices at commit `ff58b09` (README, "Engineering problems"); the frame timings weren't saved |
| The card's search row: 168 of 168 kept, 1.3 other people's items per report, 123 of 168 reports showed a lookalike | Record | `lost_and_found_server/eval/results/match-2026-12-10T21-53-41-824952Z.json`, the run before the twins were added (G1 checks the card's line) |
| D-11's cost: 2.8 items shown on average where it was 1.5, in words-only searches without the owner's item | Record | The mean of `shown` over those 28 rows: 1.5 in `lost_and_found_server/eval/results/photo-match-2026-12-10T23-26-22-534345Z.json` (`relative/3`), 2.8 in `lost_and_found_server/eval/results/photo-match-2026-12-10T23-33-55-895405Z.json` (`relative/4`) |
| FRICTIONAL.md: M8 cut Gemini cost by about 70% | Local evidence | The developer's figure from the token counts in the M8 work (PR #5, 2 November 2026); no saved record |
| A Gemini outage: search says "not available" and saves nothing; grading records nothing and the claim keeps its try | Script output | Two integration tests (G5 and CI): `search_test.dart` and `claims_test.dart`; with the handling removed, the search test fails (`docs/HONEST_RUN.md`, section 9) |
| The hosted demo's accounts, desks, items, reports and claims are as `docs/DEMO-ACCOUNTS.md` says | Record | `reports/demo-2026-12-15T05-37-04Z.md`: 33 ok, 0 failed, run by the developer with the hosted passwords |
| Hosting about $32 a month | External source | An estimate from Azure's prices, not a bill |
| Releases: 0 of 5,514 requests failed across the 4 watched | Record | `reports/release-watch-2026-12-14T15-45-16Z.md` (570), `…15-52-24Z.md` (2,130), `…16-34-18Z.md` (1,431), `…18-40-20Z.md` (1,383) |
| Gate G6 passed on the hosted demo | Record | `reports/hosted-*.md`; the latest in the repository is `reports/hosted-2026-12-15T04-22-24Z.md`. The run on the final commit is in the Canvas submission, because committing its report would start another release |
| The whole flow end to end on the hosted demo: 35 checks passed | Record | `reports/e2e-2026-12-14T16-13-38Z.md` |
| A notice shows within a second, without a refresh | Missing | Not timed: it is how the inbox is built (saved, then published through Redis), not a measurement |
| The staff console was one 3,180-line file | Record | `git show 8a4e57e~1:lost_and_found_flutter/lib/screens/admin_claims_page.dart \| wc -l` |
| The app had 93 tests before the split | Local evidence | The test runner's count then; that commit declares 58 tests, some run in loops; the run's output wasn't saved |
| The "sneakers" cut-off: 0.6401, the closest shoe 0.6397 | Local evidence | Printed by the first live photo comparison (23:26:22Z); its saved result keeps what each search showed, not the cut-off |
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
| 219, 29 and 342 tests pass | `scripts/verify.sh`, gate G3 | `reports/verify-2026-12-16T05-30-56Z.md` | G3 compares the counts with the README's "Expected" line |
| Every "N of M" next to a saved result agrees with it (at `3d9eb9e`, 128 checks, 109 of them "N of M" figures) | `scripts/verify.sh`, gate G1 | `reports/verify-2026-12-16T05-30-56Z.md` | A planted wrong figure made G1 stop the run, twice (`reports/verify-2026-12-15T06-02-59Z.md`, `reports/verify-2026-12-15T07-05-17Z.md`; [HONEST_RUN.md](HONEST_RUN.md), section 3) |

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

**Honesty.** Gate G1 checks every "N of M" figure on a line that links a
saved result, in README.md, AGENTS.md, the card, HONEST_RUN.md, this file
and the case study, against the results linked on that line; every
`frictional-run.json` command against the README line it cites; that the
gate lists agree; and that each recording names its live run (at
`3d9eb9e`, 128 checks, 109 of them figures). A figure
with no saved result behind it is labelled in the tables above instead
(local evidence, an outside source, or missing). A wrong figure planted in
the README on 15 December made G1 stop the run
([report](../reports/verify-2026-12-15T06-02-59Z.md)); planted again after
the report was made to keep every FAIL line, it stopped again and named the
line ([report](../reports/verify-2026-12-15T07-05-17Z.md)). `verify.sh`
runs G0 and then G1 before any test or replay, and stops at the first
failure, so a run with a leaked secret or a wrong figure goes no further.

What the app itself outputs is held to the same rule by tests that fail
if it breaks: a grade outside the three labels is read as unclear
(`grade_agent_test.dart`, "only three labels come back; anything else is
unclear"); search records its scores and cut-off but never shows them
(`search_test.dart`, "the scores and cut-off are recorded, never
shown"); a Gemini outage reads "not available", never "nothing found"
(`search_test.dart`, `claims_test.dart`); fewer than two kinds of sealed
detail reads as unverifiable, never as a pass (`challenge_test.dart`,
"one feature or none: unverifiable by challenge"); and nothing is
released without a signed decision.

Output of both gates, copied from the run with every gate including the
database tests ([report](../reports/verify-2026-12-16T05-30-56Z.md),
2026-12-16T05:30:56Z, at commit `3d9eb9e` with nothing uncommitted). Only the report's code fences were taken out. "(no
output)" means the check printed nothing, which for G0 means nothing was
found. The report keeps the last 25 lines of each step, and every FAIL line
before them;
`dart scripts/check_claims.dart` prints every claim it checks.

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

`gitleaks git . --redact --no-banner --log-level warn` exited 0 after 4 s

(no output)

#### G1 claims match their records

`dart scripts/check_claims.dart` exited 0 after 0 s

(the last 25 of 129 lines; run the command for the rest)
ok    docs/portfolio/case-study.md:79 "1 of 10" from claims-2026-12-10T22-50-07-600313Z.json
ok    docs/portfolio/case-study.md:85 "166 of 168" from match-2026-12-10T23-33-01-890807Z.json
ok    docs/portfolio/case-study.md:86 "168 of 168" from match-2026-12-10T23-33-01-890807Z.json
ok    docs/portfolio/case-study.md:93 "0 of 24" from grade-2026-12-10T22-16-52-866722Z.json
ok    docs/portfolio/case-study.md:94 "27 of 27" from grade-2026-12-10T22-15-51-028687Z.json
ok    frictional-run.json setup "(cd lost_and_found_server && dart pub get)" cites README.md:902
ok    frictional-run.json setup "(cd findmystuff_agents && dart pub get)" cites README.md:903
ok    frictional-run.json setup "(cd lost_and_found_flutter && flutter pub get)" cites README.md:904
ok    frictional-run.json test "(cd lost_and_found_server && dart test test/unit)" cites README.md:910
ok    frictional-run.json test "(cd findmystuff_agents && dart test)" cites README.md:911
ok    frictional-run.json test "(cd lost_and_found_flutter && flutter test --no-pub)" cites README.md:912
ok    frictional-run.json test "(cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/grade.json)" cites README.md:923
ok    frictional-run.json test "(cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json)" cites README.md:924
ok    frictional-run.json test "(cd lost_and_found_server && dart run bin/eval_match.dart --replay eval/recordings/match.json)" cites README.md:925
ok    frictional-run.json test "(cd lost_and_found_server && dart run bin/eval_claims.dart --replay eval/recordings/claims.json)" cites README.md:926
ok    frictional-run.json test "(cd lost_and_found_server && dart run bin/eval_photo_match.dart --replay eval/recordings/photo-match-database.json eval/photos/database/manifest.json)" cites README.md:927
ok    frictional-run.json test "scripts/verify.sh" cites README.md:946
ok    docs/findmystuff.card.md lists the same gates as AGENTS.md
ok    scripts/verify.sh lists the same gates as AGENTS.md
ok    lost_and_found_server/eval/recordings/impostor.json names its live run
ok    lost_and_found_server/eval/recordings/grade.json names its live run
ok    lost_and_found_server/eval/recordings/photo-match-database.json names its live run
ok    lost_and_found_server/eval/recordings/match.json names its live run
ok    lost_and_found_server/eval/recordings/claims.json names its live run
128 claims checked, 0 wrong.
```

Result: PASSED: G0, G1, G2, G3, G4, G5

## Signature

I have read this attestation, checked that the labelled sources say what
it says they do, and confirm that the gate output above comes from a run
on my machine.

Name: Pranav Patel

Signature: P.P

Date:12/16/2026
