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

## Why it can be trusted

The design keeps six promises, each enforced in code and checked by tests:

1. **What identifies an item stays sealed.** Details from the photos are
   kept on the server; an owner only ever sees a blurred photo and the
   category. A test fails if any other field could reach them.
2. **Search shows, it doesn't filter.** Every item that stands out from
   the rest for a report is shown, newest first, with no scores, so nobody
   can probe what makes an item match. Misremembering a detail lowers an
   item's score but must never hide it: `bin/eval_match.dart` checks that on
   real embeddings.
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

Six agents, each with one job and a list of things it must not do:

| Agent | Job | AI |
|---|---|---|
| intake-vision | Reads the finder's photos (and an optional photo of what's inside) into sealed details; flags frames showing personal details | Gemini |
| blur-view | Makes the only public picture | — |
| embed | Turns item details and owners' descriptions into search vectors | Gemini embeddings |
| match | Returns the items that stand out for a report, newest first, no scores | — |
| challenge | Picks ownership questions from fixed templates | — |
| grade | Checks one answer against one sealed detail | Gemini |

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

## Repository

| Folder | What |
|---|---|
| `lost_and_found_server/` | Serverpod (Dart) API, agents, sealed store (`lib/src/seal/`), migrations, skills, evals |
| `lost_and_found_flutter/` | The app (web, iOS, Android) |
| `lost_and_found_client/` | Generated client the app and the adapters use |
| `findmystuff_agents/` | MCP and A2A adapters |
| `deploy/` | Azure deployment: Container Apps, PostgreSQL, Blob Storage, Static Web Apps (see deploy/README.md) |

## Run it locally

You need Docker, Flutter 3.38 (with Dart 3.10) and the Serverpod CLI
(`dart pub global activate serverpod_cli 3.1.1`).

```bash
cd lost_and_found_server
docker compose up -d          # Postgres for development (8090) and tests (9090)
```

Add your settings to `lost_and_found_server/config/passwords.yaml` under
`development:` (the file is gitignored): `geminiApiKey`, `adminEmails`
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
downtime by the Deploy to Azure workflow (about $20 a month).

## Status

Built and tested end to end with an offline model. Still to do with live
Gemini credits: the photo-analysis, grading and matching evals, and a
supervised trial in which real owners and impostors try to claim items.
