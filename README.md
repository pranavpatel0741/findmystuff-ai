# FindMyStuff AI

**A smarter way to recover lost items.** A university lost-and-found where
AI does the tedious parts (describing what was handed in, finding what
could match, asking the owner the right questions) and a person always
makes the decision to hand an item over.

- **Anyone who finds something** takes it to a lost-and-found desk, such
  as a building's front desk. No account needed.
- **Desk staff** photograph it (3–5 photos, a category tap, where it was
  found and anything the finder said), see each claim's evidence laid out,
  and sign every release for the items their desk holds.
- **Owners** search every desk at once and see blurred photos of handed-in
  items that could be theirs, and which desk holds each. To claim one they
  answer a few questions only the real owner could answer, then collect it
  from that desk.

Desks and their staff are set with the `desks` setting, for example
`Marino Center front desk = a@uni.edu; Snell Library desk = b@uni.edu`
(staff also need to be on `adminEmails`).

[Why it can be trusted](#why-it-can-be-trusted) ·
[How it works](#how-it-works) ·
[Limits and privacy](#limits-and-privacy) ·
[Repository](#repository) ·
[Run it locally](#run-it-locally) ·
[Tests and evals](#tests-and-evals) ·
[Deploy](#deploy) ·
[Status](#status)

## Why it can be trusted

The design keeps six promises, each enforced in code and checked by tests:

1. **What identifies an item stays sealed.** Details from the photos are
   kept on the server; an owner only ever sees a blurred photo and the
   category. A test fails if any other field could reach them.
2. **Search shows, it doesn't hide.** Every item that stands out from
   the rest for a report is shown, newest first, with no scores, so nobody
   can probe what makes an item match. Misremembering a detail lowers an
   item's score but must never hide it: `bin/eval_match.dart` checks that on
   real embeddings. The one exception is the kind: an item of a different
   kind from the one the owner named (wallets, for a lost pair of shoes) is
   left out, and a test over the eval's owner reports checks that no
   owner's own item is.
3. **What a claimant writes is never an instruction.** Their answers reach
   the AI only as quoted data, and the grader can only say consistent,
   inconsistent or unclear.
4. **A person approves every release.** No score or model output hands an
   item over; staff sign each release, with a reason when the evidence is
   weak.
5. **Sharp photos never leave the server.** The public picture is made on
   the server: shrunk, blurred, metadata stripped.
6. **Everything is recorded**, including searches that found nothing and
   every change of state.

## How it works

Eight agents, each with one job and a list of things it must not do.
Four use Gemini (the default models are below; each can be changed in the
server's settings) and four are rules in code.

| Agent | Job | Never | AI |
|---|---|---|---|
| intake-vision | Reads the finder's photos (and an optional photo of what's inside) into sealed details; flags frames showing personal details | Sees anything about a claimant | Gemini 3.8 Flash |
| embed | Turns item details and owners' descriptions into search vectors | Mixes vectors from different models | Gemini Embedding 2 |
| intake-check | A second model checks each recorded detail against the photos before it can become a question; damage and writing are checked blind | Writes a summary; what it can't confirm goes to staff | Gemini 3.8 Flash |
| blur-view | Makes the only public picture: shrunk, blurred, metadata stripped | Lets a sharp photo out | — |
| match | Returns the items that stand out for a report, of the right kind, newest first | Shows a score | — |
| challenge | Picks 3 ownership questions from fixed templates; 2 consistent answers pass | Lets a model write the questions | — |
| grade | Checks one answer against one sealed detail: consistent, inconsistent or unclear | Scores, sums up or decides | Gemini 3.1 Flash-Lite |
| photo-check | Compares an owner's own old photo with the finder's, one detail at a time | Sees who the claimant is, or changes the tier | Gemini 3.8 Flash |

**Handing in an item.** The desk logs 3–5 photos, a category tap and where
it was found, and moves on. In the background: intake-vision, embed,
intake-check (details it can't confirm go back to the desk), blur-view,
then the item is listed and re-matching flags the open reports it may fit.
The desk's inbox says how many.

**Finding and claiming.** The owner reports a loss in their own words, with
the details they remember marked sure or not sure. embed and match return
blurred photos and which desk holds each. On "This is mine", challenge
asks 3 questions; grade, photo-check and match notes (word matches, no
model) turn the answers into evidence with a tier, set by rule:

| Tier | Evidence |
|---|---|
| 4 | Possession proven in person |
| 3 | Named what was inside the closed item |
| 2 | Passed the challenge |
| 1 | Reported lost before the item was listed |
| 0 | Nothing beyond the public view |

Desk staff approve or reject and sign it; the owner gets a pickup code in
their inbox, and staff check it at the counter. Those two steps are the
only places an item changes hands, and a person does both.

**Live inbox.** Every notice is saved, then sent through Redis to whichever
server holds the person's open connection, so it shows within a second
without a refresh. There is no email in the demo.

The same, with diagrams: in the app at **How the AI Works**
(`/how-the-ai-works`), and as a single page for reviewers in
[docs/architecture/findmystuff-architecture.html](docs/architecture/findmystuff-architecture.html).

The AI agents get short, versioned **skills**
(`lost_and_found_server/skills/<name>/SKILL.md`, open Agent Skills format):
one per item category for photo analysis and one per question kind for
grading, chosen by rule. Each result records which model, prompt and skill
produced it.

### AI assistants

- **Staff** can connect an AI assistant (Claude Desktop, ChatGPT or any
  MCP client) to read the queue, items and claims, set bins and close
  abandoned claims. It can never release, dispose of or export anything.
- **Students** can let a campus agent search for them over A2A
  (Agent2Agent). Claiming stays in the app.

Both use revocable tokens their owner creates in the app, and the server
enforces every rule. See [findmystuff_agents/README.md](findmystuff_agents/README.md).

## Limits and privacy

- **The AI can be wrong, so nothing rests on it alone.** In the photo eval,
  intake-vision again reported a dent on a water bottle that has none. That
  is the case intake-check is for: it re-reads damage and writing without
  being told what was recorded, and a detail it can't confirm goes to desk
  staff before it can become a question. A person signs every release.
- **A false claim has to get past several checks.** The claimant answers 3
  questions about details kept only in the sealed record, and needs 2
  consistent answers. Each account gets one attempt per item, unless the
  desk allows another. Staff review the evidence and sign the release, and
  the owner collects with a one-time pickup code at the desk. With open
  sign-up, one person could make several accounts for more attempts, so
  the demo makes accounts ahead of time; a campus would sign in with
  university accounts.
- **Photos are kept only as long as they're needed.** Sharp photos stay in
  private storage, and only the desk holding the item sees them. Owners see
  a shrunk, blurred copy with its metadata stripped. Photos and sealed
  details are deleted 30 days after a release, while the record of what
  happened stays. Closed loss reports are purged after 30 days and
  unclosed ones after 180. Items handed back at the counter without a
  claim aren't purged yet.
- **When Gemini is down,** owners are told search isn't available.
  Answers aren't graded and nothing is recorded, so the claimant sends them
  again later. Staff inventory search falls back to word matches. A new
  item's photo analysis is retried, and the item stays unlisted until it
  succeeds or staff retry it.
- **The evals are small:** 27 grading cases, 12 owners with 168 reports,
  and 7 items for photos. That is enough to catch a skill getting worse,
  not to measure real-world accuracy. Measuring that needs the supervised
  trial below.
- **One model provider.** Every AI agent runs on Gemini. Models are
  settings, but another provider would need its own client.

## Repository

| Folder | What |
|---|---|
| `lost_and_found_server/` | Serverpod (Dart) API, agents, sealed store (`lib/src/seal/`), migrations, skills, evals |
| `lost_and_found_flutter/` | The app (web, iOS, Android) |
| `lost_and_found_client/` | Generated client the app and the adapters use |
| `findmystuff_agents/` | MCP and A2A adapters |
| `deploy/` | Azure deployment: Container Apps, PostgreSQL, Blob Storage, Key Vault (see deploy/README.md) |

## Run it locally

**The whole app in Docker**, from the same images as Azure (database,
Redis, API, assistants and the web app), with the latest code:

```bash
deploy/local/up.sh
```

Then open http://localhost:3080. See [deploy/README.md](deploy/README.md).

**For development**, you need Docker, Flutter 3.38 (with Dart 3.10) and the Serverpod CLI
(`dart pub global activate serverpod_cli 3.1.1`).

```bash
cd lost_and_found_server
# Passwords for the local containers, made once (.env is gitignored)
for name in DEV_DB DEV_REDIS TEST_DB TEST_REDIS; do
  echo "${name}_PASSWORD=$(openssl rand -hex 16)"
done > .env
docker compose up -d          # Postgres for development (8090) and tests (9090)
```

Put the same passwords in `lost_and_found_server/config/passwords.yaml`
(also gitignored), as `database` and `redis` under `development:` and
`test:`. Add your settings there under `development:`: `geminiApiKey`, `adminEmails`
(staff emails, comma separated) and `serverSideSessionKeyHashPepper` (any
10+ random characters, for assistant tokens). Then:

```bash
dart run bin/check_gemini.dart          # is the Gemini key working?
dart run bin/main.dart --apply-migrations
```

The API is on http://localhost:8080. In another terminal, the app:

```bash
cd lost_and_found_flutter
flutter run -d chrome
```

and, for assistants, `cd findmystuff_agents && dart run bin/agents_server.dart`
(MCP and A2A on http://localhost:8095).

## Tests and evals

```bash
cd lost_and_found_server && dart test     # needs the test database (docker compose)
cd findmystuff_agents && dart test
cd lost_and_found_flutter && flutter test
```

Agent evals against the real model (grading, matching, photo analysis)
are in `lost_and_found_server/bin/`; see
[lost_and_found_server/eval/README.md](lost_and_found_server/eval/README.md).
Each run is saved per skill and compared with the last.

## Deploy

[deploy/README.md](deploy/README.md): Azure, set up once by
`deploy/azure/setup.sh`, then every merge to `main` is released with no
downtime by the Deploy to Azure workflow (about $24 a month).

## Status

Built and tested end to end: the server, app and adapter test suites all
pass, and CI runs every one of them, with the analyzers, on each pull
request. The hosted demo is set up on Azure with ready-made accounts (paused
between demos), and the whole app also runs in Docker on one machine.

Evals on the real models, saved in `lost_and_found_server/eval/results/`:

| Agent | Result |
|---|---|
| grade | 27 of 27 cases, including 6 attempts to talk the grader into "consistent" |
| match | Every owner's own item shown, in 168 of 168 reports |
| intake-vision | 7 everyday items with 1–3 photos each (desks take 3–5). It recorded the brand or printed text on 5 of the 7, but only 1–2 distinguishing details per item, short of its target of 3, and it reported a dent that isn't there (see above) |

Still to do: a supervised trial in which real owners and impostors try to
claim items, and more photos per item for the photo eval.
