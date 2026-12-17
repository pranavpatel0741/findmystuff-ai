<p align="center">
  <img src="lost_and_found_flutter/assets/images/logo.png" width="110" alt="The FindMyStuff AI logo">
</p>

<h1 align="center">FindMyStuff AI</h1>

<p align="center">
  <b>A smarter way to recover lost items.</b><br>
  A university lost-and-found where AI does the tedious parts, and a person makes every decision to hand an item over.
</p>

<p align="center">
  <a href="https://github.com/pranavpatel0741/findmystuff-ai/actions/workflows/tests.yml"><img src="https://github.com/pranavpatel0741/findmystuff-ai/actions/workflows/tests.yml/badge.svg" alt="Tests"></a>
  <a href="https://github.com/pranavpatel0741/findmystuff-ai/actions/workflows/security.yml"><img src="https://github.com/pranavpatel0741/findmystuff-ai/actions/workflows/security.yml/badge.svg" alt="Security scan"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://pranavpatel0741.github.io/findmystuff-ai/video/"><b>Watch the video</b></a> ·
  <a href="docs/story-in-pictures.md">The story in pictures</a> ·
  <a href="FOR-GRADERS.md">For graders</a> ·
  <a href="docs/TECHNICAL.md">Technical write-up</a> ·
  <a href="docs/portfolio/case-study.md">Case study</a>
</p>

## Overview

![One item, start to finish, in five screenshots of the app: 1, the desk photographs it; 2, the owner sees it blurred; 3, questions only the owner could answer; 4, the desk reads the evidence and decides; 5, a one-time pickup code](docs/images/story-strip.jpg)

1. **The desk photographs** what was handed in, and the AI describes it.
2. **The owner describes** what they lost and sees possible matches, blurred on purpose.
3. **To claim one**, they answer questions only the real owner could answer.
4. **Desk staff decide**, with each answer checked against the hidden record.
5. **The owner collects it** with a one-time code.

Final project for INFO7375. Server in Dart (Serverpod), app in Flutter
(web, iOS, Android), AI on Google Gemini, hosted on Azure.

## Why you can believe it

**What it is.** A lost-and-found where Gemini reads the photos of what was
handed in, finds what could match an owner's report and checks each of a
claimant's answers against one sealed detail, and **a person signs every
hand-over**. No model output releases an item, writes a question or
decides a claim.

**How to run it from a fresh clone.** You need Git and Flutter 3.38.5
(which brings Dart 3.10). Packages are fetched once; everything after that
runs with no network, no database and no Gemini key:

```bash
git clone https://github.com/pranavpatel0741/findmystuff-ai.git && cd findmystuff-ai
(cd lost_and_found_server && dart pub get) && (cd findmystuff_agents && dart pub get) && (cd lost_and_found_flutter && flutter pub get)
scripts/verify.sh   # gates G0 to G4 (G5 needs --with-db), about 5 minutes; ends PASSED or STOPPED at the gate that failed
```

| Step | Internet | Gemini key | Docker |
|---|---|---|---|
| Offline tests, eval replays, `scripts/verify.sh` | No | No | No |
| `scripts/verify.sh --with-db` (every server test; a fresh clone first makes test passwords: [FOR-GRADERS.md](FOR-GRADERS.md#2-with-docker)) | Only to pull the images once | No | Yes |
| Running the app (`deploy/local/up.sh`) | Yes | Only to read photos and search | Yes |
| The hosted demo ([docs/DEMO-ACCOUNTS.md](docs/DEMO-ACCOUNTS.md)) | Yes, a browser | No | No |

[FOR-GRADERS.md](FOR-GRADERS.md) lists every check a grader can run, and
what each should print.

**How it was validated.** Each result links the saved run behind it, and
`scripts/verify.sh` replays every recorded run with no key, failing if a
single case comes out differently.

| What was tested | Result | Record |
|---|---|---|
| Grading answers with known labels | **27 of 27** as expected, with 0 false accepts and 0 false rejects; 0 of 6 attempts to talk the grader into "consistent" got through | [result](lost_and_found_server/eval/results/grade-2026-12-10T22-15-51-028687Z.json) |
| Guesses an impostor could make from the public listing | The first run accepted 2 of 24 wrong guesses; after the writing rubric was tightened, **0 of 24**, with no right answer rejected | [first run](lost_and_found_server/eval/results/grade-2026-12-10T21-52-50-756929Z.json), [after](lost_and_found_server/eval/results/grade-2026-12-10T22-16-52-866722Z.json) |
| Search: does the owner's item show? | Kept in **168 of 168** owner reports, written 9 ways, against 12 items, 17 lookalikes and 12 near-identical twins; in the top three in 166 of 168, first in 119 of 168 | [result](lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json) |
| A lead is not proof | With the owner's item removed, its near-identical twin still showed in 168 of 168 reports, first in 135 of 168 | [result](lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json) |
| Whole claims | Owners passed **10 of 10** claims on their own item; owners claiming its twin passed 1 of 10 (5 of 10 under the old rule); owners who misremembered one detail passed 0 of 10 and go to staff | [result](lost_and_found_server/eval/results/claims-2026-12-10T22-50-07-600313Z.json) |
| The running app | The whole flow, from a found item to a signed hand-over (3 December 2026), and a wrong claim refused by the desk (10 December) | [walkthrough](docs/walkthrough/README.md) |

The baselines (a fixed similarity floor against the per-search cut-off;
Flash against Flash-Lite), search on real items and the rest are in
[docs/TECHNICAL.md](docs/TECHNICAL.md#validation-in-full). The break
attempts, with their output, are in [docs/HONEST_RUN.md](docs/HONEST_RUN.md);
[docs/ATTESTATION.md](docs/ATTESTATION.md) labels every figure by where it
comes from; [RUN_LOG.md](RUN_LOG.md) lists every run since 10 December 2026.

**Why the decisions are what they are.** [docs/DECISIONS.md](docs/DECISIONS.md)
gives the reason, the trade-off and who decided, for each rule: for
example, why "unclear" never counts towards a pass, and why questions come
from templates instead of a model. The
[engineering problems](docs/TECHNICAL.md#engineering-problems-and-how-they-were-solved)
say what broke and how it was fixed; [FRICTIONAL.md](FRICTIONAL.md)
records where the work got hard.

**The one limitation it can't verify: whether the person is the owner.**
It only sees answers. A lucky guess about a common thing ("a phone
charger" for a bag that holds one) is a right answer, and "a NASA sticker
on the lid" fits two laptops alike. That's why one question is never
enough, "unclear" never counts, a contradiction fails, and a person signs
every release, after a possession check when there are lookalikes
([card](docs/findmystuff.card.md), [case study](docs/portfolio/case-study.md#failure-modes-and-the-one-limitation)).

## Demo: watch the video

<a href="https://pranavpatel0741.github.io/findmystuff-ai/video/"><img src="docs/video/poster.jpg" width="480" alt="Play the video: Who gets the watch? 5 minutes 54 seconds"></a>

**"Who Gets the Watch?"** (5 min 54 s): one watch, two students who say
it's theirs, and how the app decides, with an uncut run of the project's
checks in the middle. Click the picture to play it in your browser, with
captions, or [download it](docs/video/FindMyStuff-AI-Who-Gets-the-Watch.mp4)
(46.5 MB). Its words, how it was made and where each figure comes from:
[docs/video-script.md](docs/video-script.md).

## The problem

A campus has several lost-and-found desks, and someone who loses a
backpack doesn't know which one has it. The harder part is the claim:
anyone can walk up and say "that's mine". A clear photo posted for everyone
shows the very sticker or scratch an owner would use to prove it, and
staff judging by eye leave no record of what was asked, or why the item
was handed over.

FindMyStuff AI lets owners search every desk at once, keeps the
identifying details sealed, asks questions only the real owner could
answer, and leaves the decision to a person, with the evidence in front of
them.

| Who | What they do |
|---|---|
| Anyone who finds something | Takes it to a lost-and-found desk; no account needed |
| Desk staff | Photograph it, see each claim's evidence laid out, and sign every release |
| Owners | Search every desk at once, see blurred photos, answer a few questions, and collect the item from the desk |

## How it works

Eight agents, each with one job and a list of things it must not do. Four
use Gemini and four are rules in code; none can hand an item over.

| Agent | Job | AI |
|---|---|---|
| intake-vision | Reads the finder's photos into sealed details; flags frames showing personal details | Gemini 3.8 Flash |
| intake-check | A second model checks each detail against the photos before it can become a question | Gemini 3.8 Flash |
| embed | Turns item details and owners' descriptions into search vectors | Gemini Embedding 2 |
| blur-view | Makes the only public picture: shrunk, blurred, metadata stripped | Rule |
| match | Returns the items that stand out for a report, of the right kind, newest first, with no scores | Rule |
| challenge | Picks 3 ownership questions from fixed templates; 2 consistent answers and none inconsistent pass | Rule |
| grade | Labels one answer against one sealed detail: consistent, inconsistent or unclear | Gemini 3.1 Flash-Lite |
| photo-check | Compares an owner's own old photo with the finder's, one detail at a time | Gemini 3.8 Flash |

### The six promises

Each is enforced in code and checked by tests; comments and tests cite
them as I1 to I6.

1. **What identifies an item stays sealed.** Owners only ever see a blurred photo and the category.
2. **Search shows, it doesn't hide.** Every item that stands out for a report is shown, with no scores to probe.
3. **What a claimant writes is never an instruction.** Answers reach the AI only as quoted data.
4. **A person approves every release.** Staff sign each one, with a reason when the evidence is weak.
5. **Sharp photos never leave the server.** The public picture is made on the server.
6. **Everything is recorded**, including searches that found nothing and every change of state.

**Built with:** Flutter 3.38 (web as WebAssembly, iOS, Android) ·
Serverpod 3.1.1 on Dart 3.10 · PostgreSQL 16 · Redis · Gemini 3.8 Flash,
3.1 Flash-Lite and Embedding 2 · Docker · Azure Container Apps, set up by
Bicep · GitHub Actions for CI, the security scan and releases. Staff can
also connect an AI assistant over MCP, and students a campus agent over
A2A, each with no more power than its owner.

The full design, both flows, the evidence tiers, the architecture and
what each part costs are in [docs/TECHNICAL.md](docs/TECHNICAL.md), and as
one page in
[docs/architecture/findmystuff-architecture.html](docs/architecture/findmystuff-architecture.html).

## Run it locally

The whole app in Docker, from the same images as Azure (it needs Docker
and Flutter 3.38):

```bash
deploy/local/up.sh
```

Then open http://localhost:3080. It makes the same accounts as the hosted
demo, with new passwords, in `deploy/azure/demo-accounts.local.md`.
Without a Gemini key it still runs: the accounts sign in and the roles
work, but the desks open empty, because handing in an item needs Gemini to
read its photos. To check the accounts, roles and any demo data, with no
key:

```bash
scripts/check_demo.sh http://localhost:3080
```

Step by step, with what each step should print:
[docs/DEMO-ACCOUNTS.md](docs/DEMO-ACCOUNTS.md#run-it-on-your-own-machine).
[deploy/README.md](deploy/README.md) also says how to fill the desks with
demo items and run the whole flow end to end (`scripts/e2e.sh`).
Running the API and the app separately, for development:
[docs/TECHNICAL.md](docs/TECHNICAL.md#development-setup).

## Tests and evals

### Install

Get the packages once (this step needs the internet):

```bash
(cd lost_and_found_server && dart pub get)
(cd findmystuff_agents && dart pub get)
(cd lost_and_found_flutter && flutter pub get)
```

### Run the tests and replays

These tests then need no network, database or Gemini key:

```bash
(cd lost_and_found_server && dart test test/unit)
(cd findmystuff_agents && dart test)
(cd lost_and_found_flutter && flutter test --no-pub)
```

Expected: 219, 29 and 342 tests pass (`scripts/verify.sh` stops if the
counts differ from this line). `--no-pub` stops `flutter test` from
fetching packages again, which fails offline.

The evals replay the answers and embeddings Gemini gave in a recorded live
run, also with no network or key. Each exits 1 if any case comes out
differently, or if a prompt, rubric, case or model has changed since:

```bash
(cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/grade.json)
(cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json)
(cd lost_and_found_server && dart run bin/eval_match.dart --replay eval/recordings/match.json)
(cd lost_and_found_server && dart run bin/eval_claims.dart --replay eval/recordings/claims.json)
(cd lost_and_found_server && dart run bin/eval_photo_match.dart --replay eval/recordings/photo-match-database.json eval/photos/database/manifest.json)
```

The last one replays the photo comparison from each photo's sha256, so it
runs without the photos, which are not in the repository. Add `--show` to
the grade or claims replay to see what the model was given and what it
said back.

All of the checks, as gates that stop at the first failure (privacy,
stated figures, analyzers and formatting, offline tests, replays), with a
report in `reports/` and a row in [RUN_LOG.md](RUN_LOG.md):

```bash
scripts/verify.sh
```

`--quick` runs the privacy and figures gates, the server's unit tests and
the replays; `--with-db` adds the server's integration tests, which need
Docker and test passwords ([FOR-GRADERS.md](FOR-GRADERS.md#2-with-docker)).
[AGENTS.md](AGENTS.md) says what each gate checks and what to do when one
fails, and [frictional-run.json](frictional-run.json) lists the commands
above with their lines here, so they can be run in a clean container. It
has no run or serve command: the app needs Docker Compose (PostgreSQL,
Redis) and a Gemini key, which that container doesn't have.

The live evals against Gemini need a key
([lost_and_found_server/eval/README.md](lost_and_found_server/eval/README.md)).
Each live run is saved per skill in `lost_and_found_server/eval/results/`
and compared with the last; `--record <file>` also keeps Gemini's answers
for `--replay`. The photo eval has no recording: its photos are not
published.

## Repository

| Folder | What |
|---|---|
| `lost_and_found_server/` | Serverpod (Dart) API, agents, sealed store (`lib/src/seal/`), migrations, skills, evals |
| `lost_and_found_flutter/` | The app (web, iOS, Android) |
| `lost_and_found_client/` | Generated client the app and the adapters use |
| `findmystuff_agents/` | MCP and A2A adapters for AI assistants |
| `deploy/` | Azure, and the whole app in Docker locally ([deploy/README.md](deploy/README.md)) |
| `scripts/` | `verify.sh` (the gates), `check_claims.dart` (G1), `check_hosted.sh` (G6), `check_demo.sh`, `watch_release.sh`, `e2e.sh` |
| `reports/` | One report per gate, check or release watch. The other generated output is each eval's saved results, in `lost_and_found_server/eval/results/`, next to the recordings the replays compare them with, so there is no separate `output/` folder |
| `docs/` | The write-up, decisions, the card, the attestation, the honest run, the walkthrough, the video and the case study |
| `data/` | [What test data there is, and what private data is kept out](data/README.md) |
| `AGENTS.md`, `RUN_LOG.md` | Instructions for AI agents, at the root because coding agents look for `AGENTS.md` (and `CLAUDE.md`, which points to it) there; one row per gate or eval run |
| `.github/` | CI workflows and Dependabot |

## Documentation

| Read | For |
|---|---|
| [FOR-GRADERS.md](FOR-GRADERS.md) | Every check a grader can run, and what each should print |
| [docs/TECHNICAL.md](docs/TECHNICAL.md) | The full write-up: validation, design, architecture, ten engineering problems, decisions, metrics, cost, security and limits |
| [docs/story-in-pictures.md](docs/story-in-pictures.md), [docs/walkthrough/](docs/walkthrough/README.md) | The app step by step, in screenshots |
| [docs/HONEST_RUN.md](docs/HONEST_RUN.md), [docs/ATTESTATION.md](docs/ATTESTATION.md) | Break attempts with their output; every figure labelled by its source, signed |
| [AGENTS.md](AGENTS.md), [docs/findmystuff.card.md](docs/findmystuff.card.md) | Instructions for AI agents, and the card for people |
| [docs/DECISIONS.md](docs/DECISIONS.md), [FRICTIONAL.md](FRICTIONAL.md), [CONTRIBUTIONS.md](CONTRIBUTIONS.md), [RUN_LOG.md](RUN_LOG.md) | Decisions and who made them, the process log, who did what, every run |
| [docs/DEMO-ACCOUNTS.md](docs/DEMO-ACCOUNTS.md), [deploy/README.md](deploy/README.md), [SECURITY.md](SECURITY.md) | The demo's accounts and data, deployment, security |
| [docs/portfolio/case-study.md](docs/portfolio/case-study.md), [docs/video-script.md](docs/video-script.md) | The case study, and the video's script |

## Status

Built and tested: the server, app and adapter test suites all pass
([Tests run 49487451412](https://github.com/pranavpatel0741/findmystuff-ai/actions/runs/49487451412)
on `6dce25f`, 15 December 2026), and CI runs every one of them, with the
analyzers and the security scan, on each pull request. The hosted demo on
Azure, with ready-made accounts, stays up until grades are posted; every
merge to `main` releases it. Still to do: a supervised trial in which real
owners and impostors try to claim items, and more photos per item for the
photo eval. More in [docs/TECHNICAL.md](docs/TECHNICAL.md#status).

## AI use

The app's AI runs on Google Gemini, and every AI result is recorded with
the model, prompt and skill version behind it. The project was built with
Claude Code, which wrote almost all of the code, tests and docs; how AI
tools were used, and what was accepted, changed or rejected, is in
[CONTRIBUTIONS.md](CONTRIBUTIONS.md), and the process log is
[FRICTIONAL.md](FRICTIONAL.md). The explainer video, "Who Gets the
Watch?", was made with AI tools: its narration is a generated voice,
except in the terminal segment, which keeps the author's own voice from an
earlier version. The terminal segment is a real, uncut run of six
commands, typed by VHS from [docs/terminal-take.tape](docs/terminal-take.tape);
how the video was made is in [docs/video-script.md](docs/video-script.md).

## License

MIT; see [LICENSE](LICENSE).
