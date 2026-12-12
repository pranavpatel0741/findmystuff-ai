# Responses to the first Frictional review

The first review is Frictional 0.2.0 in student mode, run on 10 December
2026 against commit `56f3ed2` (the report and its project review are kept
outside the repository, in `~/frictional-report-1/`). It listed three next
steps, ten design questions (D-01 to D-10) and eight verification
questions (V-01 to V-08), all open. This file answers each one with a link
to the change. Written by Claude Code (`claude-opus-5-5`) at my request on
12 December 2026; the statuses are checked against the repository at the
time of writing, and the rerun is recorded at the end.

Status words: **Answered** (the reason is written down where the question
asked), **Addressed** (the change it asked for is made and can be checked),
**Narrowed** (the claim was cut down to what a record supports), **Stated
limit** (it can't be done here, and the docs say so).

## Next steps from the report

| Priority | Step | Response | Status |
|---|---|---|---|
| P1 | No run spec: add `frictional-run.json` with the README's commands and their lines | [frictional-run.json](frictional-run.json): the image, three `pub get` steps, the offline tests and the five replays, each with its README line; gate G1 fails if a line no longer holds its command | Addressed |
| P1 | Add `FRICTIONAL.md` with dated entries | [FRICTIONAL.md](FRICTIONAL.md): 12 dated entries from 31 October to 12 December 2026, written from the session record; every entry before 12 December is marked retrospective | Addressed |
| P2 | README Install section with exact commands | [README.md](README.md#why-you-can-believe-it): install, run and test commands from a fresh clone, plus a table of which steps need a key or the internet | Addressed |

## Design rationale (D-xx)

Each answer is in [docs/DECISIONS.md](docs/DECISIONS.md), which also says
whose decision it was: my spec, my answer in a session, or Claude's
choice that I accepted.

| ID | Question | Response | Status |
|---|---|---|---|
| D-01 | Why 2 consistent answers of 3, and why "unclear" never counts | [D-01](docs/DECISIONS.md#d-01-two-consistent-answers-out-of-three-release-a-claim): from my spec; honest owners misremember one detail, one lucky guess must not be enough. Changed on 10 December: a contradicting answer now fails (twin claims passed 5 of 10, then 1 of 10, `bin/eval_claims.dart`) | Answered |
| D-02 | Why search vectors are sealed with the item | [D-02](docs/DECISIONS.md#d-02-search-vectors-stay-sealed-with-the-item): my spec's rule I1; a vector can be probed or partly turned back into the sealed details | Answered |
| D-03 | Why an item with personal details in every frame is listed with no photo | [D-03](docs/DECISIONS.md#d-03-an-item-whose-every-photo-shows-personal-details-is-listed-without-a-photo): moved out of the code comment; Claude's choice, with its test linked | Answered |
| D-04 | Why 0.7 / 0.3, and 0.4 for "not sure" | [D-04](docs/DECISIONS.md#d-04-text-counts-07-and-photos-03-in-search-a-not-sure-detail-counts-04): the rule is from my spec, the numbers are Claude's and say plainly they were never tuned or compared | Answered; the weights are unevaluated |
| D-05 | Why 5 loss reports a day | [D-05](docs/DECISIONS.md#d-05-at-most-5-loss-reports-per-account-per-day): each report runs a paid embedding and a search that shows which desks hold similar items; the cost to an owner is stated | Answered |
| D-06 | Why these retention periods | [D-06](docs/DECISIONS.md#d-06-how-long-things-are-kept): privacy minimisation; the periods are Claude's choice and not taken from any university's policy | Answered |
| D-07 | Why 800 px and a 2% blur, and the blur test's result | [D-07](docs/DECISIONS.md#d-07-the-public-photo-is-at-most-800-px-with-a-2-blur): from my spec, with its reason; the human blur test's result was never recorded, and the entry says so | Answered; the blur test is a stated limit |
| D-08 | Why demo passwords reset from the setting at each start | [D-08](docs/DECISIONS.md#d-08-demo-accounts-take-their-password-from-the-setting-at-each-start): one source of truth before a class demo; only accounts in the setting are touched | Answered |
| D-09 | Why a second claimant gets different questions | [D-09](docs/DECISIONS.md#d-09-a-second-claimant-gets-different-questions): my spec; the limit (an item with 3 details has one set) is stated | Answered |
| D-10 | Why the evidence tiers are ordered as they are | [D-10](docs/DECISIONS.md#d-10-the-evidence-tiers): my spec's tier table; naming what's inside a closed bag ranks above the questions because an impostor can't see inside it | Answered |

A new decision since the review, D-11 (other kinds no longer set the
cut-off for the kind the owner named), is
[in the same file](docs/DECISIONS.md#d-11-items-of-another-kind-dont-set-the-cut-off-for-the-kind-the-owner-named).

## Verification (V-xx)

| ID | Question | Response | Status |
|---|---|---|---|
| V-01 | Can a stranger install and test from the README alone? | The README gives the three `pub get` steps, `dart test test/unit` and `flutter test --no-pub`; `frictional-run.json` lists them. A clean clone from GitHub passed them in a container with the network off on 12 December ([VERIFICATION.md](VERIFICATION.md)). Frictional's own `--run` still stops on this Mac before the tests (`network-not-off`), so that check was done by hand | Addressed, by hand |
| V-02 | Can the eval figures be checked without a key? | Every eval is recorded and replays with no key or network: `scripts/verify.sh --quick` (gate G4), and the commands in [the README](README.md#tests-and-evals). A changed prompt, case or model fails with "not recorded". Gate G1 checks every cited figure against its result file | Addressed |
| V-03 | Can the photo-reading result (0 of 7) be reproduced? | The photos are of real items and aren't published; [the eval README](lost_and_found_server/eval/README.md#the-photo-set-for-eval_intake_vision) says the result needs that set and describes how to make one | Stated limit |
| V-04 | Where do the coverage figures come from? | The README names the command and commit for the app (89%, `8a4e57e`) and says the server figure was measured with the test database and no report was saved | Narrowed |
| V-05 | Is "all suites pass" backed by a record? | The README links the CI run on the pull request's commit, [run 49016950732](https://github.com/pranavpatel0741/findmystuff-ai/actions/runs/49016950732) (1,548 tests, 12 December), and every local gate run writes a report in `reports/` | Addressed |
| V-06 | How does a reader run the integration tests? | [The README](README.md#tests-and-evals): `docker compose up -d` with the test passwords, then `dart test`, or `scripts/verify.sh --with-db`, which starts the database itself (gate G5) | Addressed |
| V-07 | The code cites a spec and invariants I1 to I6 that aren't in the repository | The README lists I1 to I6, and the code comments that cited "spec §" now point at docs in the repository; the last one, in `export_columns_test.dart`, was reworded on 12 December, so no "spec §" is left in the Dart code. The spec itself stays outside the repository; DECISIONS.md quotes the lines it relies on | Addressed |
| V-08 | Is the Azure cost measured or estimated? | Labelled an estimate from Azure's prices (November 2026), not a bill, in the README and [deploy/README.md](deploy/README.md#what-runs-where) | Narrowed |

## Course files

| File | Response |
|---|---|
| `FRICTIONAL.md` | Filled: 12 dated entries, retrospective ones marked |
| `PREDICTIONS.md` | 4 predictions written on 10 December before the runs, each with a numeric confidence; outcomes added after |
| `VERIFICATION.md` | The first check (10 December) and the recheck (12 December) |
| `CONTRIBUTIONS.md` | Filled: sources and licences, what I did, what Claude did (with its model), suggestions accepted, changed or rejected |

## Recheck: the second Frictional review, 12 December 2026

Frictional 0.2.0 in student mode, on a fresh clone of
`contrib/pranavp-validation` at `b77b17b`, with the deadline
`2026-12-20T23:59:00-05:00` (report in `~/frictional-report-2/`, outside
the repository, like the first). Like the first, it was a static audit
without `--run`; the container run was done by hand
([VERIFICATION.md](VERIFICATION.md)).

| Check | First review (`56f3ed2`) | Second review (`b77b17b`) |
|---|---|---|
| Next steps | 2 P1, 1 P2 | 0 P1, 2 P2 |
| process-log, log-rubric-rows, log-commit-consistency | No evidence | Reported |
| prediction-log, verification-notes, contributions-log | No evidence | Reported |
| install-test, run-check | Blocked (no run spec) | No evidence (the spec is found; no `--run` in this audit) |
| The ten project checks (purpose to documentation) | 5 reported, 5 need a reader | The same |

The two P2 items it listed, and what was done:

| Item | Response | Status |
|---|---|---|
| "Learning and uncertainty" missing in 1 of 12 entries (the 4 December entry) | Added to that entry, marked as added on 12 December after this review | Addressed after the run |
| The after-run sections of 2 predictions (3 and 4) were empty | Filled: prediction 3 held partly (that row was 11 of 12), prediction 4 held (no P1 items) | Addressed after the run |

Both were fixed after the review ran. A third run on the working folder
with those two fixes (20:00 UTC, `~/frictional-report-3/`, outside the
repository) listed no next steps: every rubric row 12 of 12, and outcomes
for all 4 predictions.
