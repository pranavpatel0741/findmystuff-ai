# FindMyStuff AI: AI does the legwork, a person decides

*A case study. INFO7375 final project, December 2026.*

## The problem

A campus has several lost-and-found desks, and two bad ways of handling a
claim. Post a sharp photo of every item, and the sticker, the scratch and
the keychain that would prove ownership are public, so an impostor can
recite them. Or let a busy person judge by eye, with no record of what was
asked or why the item went to whoever asked for it.

For example: a grey laptop with a NASA sticker reaches the library desk,
and two students each describe a grey laptop. With a sharp public photo,
either could describe the sticker. Judged by eye, it may go to whoever
came first, and the owner loses the laptop and whatever was on it, with
nobody able to say afterwards why it went to someone else.

## What I built

A lost-and-found where Gemini does the slow parts and never the deciding
one:

- **Hand-in.** Desk staff take 3–5 photos. Gemini reads them into
  *sealed* details (marks, damage, writing, contents) that only that desk
  can see; a second model re-reads damage and writing blind before any of
  them can become a question. The public sees a shrunk, blurred photo made
  on the server.
- **Search.** An owner describes what they lost. Embeddings and a cut-off
  computed from each search's own scores show every item that stands out
  for it, newest first, with no scores, so nobody can probe what makes an
  item match.
- **Claim.** Code picks 3 questions from fixed templates, each about one
  sealed detail. Gemini grades each answer on its own: consistent,
  inconsistent or unclear, and nothing else. Code applies the rule (2
  consistent of 3 and none inconsistent; unclear never counts), and **a staff member signs every
  release**, with a reason when the evidence is weak.

```mermaid
flowchart LR
  F[Finder hands item in] --> D[Desk photographs it]
  D --> V[Gemini reads photos<br/>into sealed details]
  V --> C[Second model re-reads<br/>damage and writing blind]
  D --> B[Server blurs the<br/>public photo]
  O[Owner describes the loss] --> M[Search: embeddings +<br/>per-search cut-off]
  B --> M
  M --> Q[Code picks 3 questions<br/>from templates]
  Q --> G[Gemini grades each answer:<br/>consistent / inconsistent / unclear]
  G --> R[Code applies the rule:<br/>2 of 3, none contradicting]
  R --> S[A person signs the release]
```

Server in Dart (Serverpod) with PostgreSQL and Redis; app in Flutter
(web, iOS, Android); MCP and A2A adapters for AI assistants, which can
never release an item; hosted on Azure Container Apps.

Built with Claude Code, which wrote almost all of the code, tests and
docs. I set the spec and the desk model, tested the app by hand, wrote
the eval cases, made the calls marked mine in
[DECISIONS.md](../DECISIONS.md) and signed the attestation
([CONTRIBUTIONS.md](../../CONTRIBUTIONS.md)).

## One honest metric

**5 of 10, then 1 of 10: near-identical items passing as someone's lost
one.** For each of 12 test items I wrote a near-identical twin: the same
kind, colour, brand and material, told apart only by a sticker, a dent or
what's inside. Then the owner of each item claimed the twin, as if their
own had never been handed in, answering from memory in the words of their
loss report. The key ring and the umbrella have too few sealed details to
ask about, so their claims go straight to staff; that leaves 10.
In the first run, 5 of 10 of those claims passed the questions ([result](../../lost_and_found_server/eval/results/claims-2026-12-10T22-43-43-392054Z.json)).
The twin shares the brand, so that answer was always right, and one vague
answer ("the corner is peeling") fitted both. In 4 of the 5, another
answer had contradicted the record, and the rule ignored it. The rule
was changed so a contradicting answer fails the questions (Claude's
change, which I accepted: [D-01](../DECISIONS.md)), and the claims were
rerun live and recorded.
Now 1 of 10 twin claims pass: a laptop where every vague answer fits both, which only a possession check can settle ([result](../../lost_and_found_server/eval/results/claims-2026-12-10T22-50-07-600313Z.json)).
The cost is measured too: owners who misremember one detail no longer
pass the questions (0 of 10, where 10 of 10 did) and go to staff instead.
A wrong release can't be undone; a conversation at the desk can.

Search was measured apart from that, as the brief asked.
With the twins in the pool, the owner's item ranked in the top three in 166 of 168 reports ([result](../../lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json)).
Filed again without the owner's item, every report still showed someone else's: the twin in 168 of 168 ([result](../../lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json)).
A lead is not proof, which is why claims are counted separately.

**Also found and fixed.** Of the 24 guesses an impostor could make from
the public listing that should fail, the grader first accepted 2: writing questions where the
guess said only that writing was there ("there's an engraving on the
back").
After tightening the writing rubric, 0 of 24 were graded consistent ([result](../../lost_and_found_server/eval/results/grade-2026-12-10T22-16-52-866722Z.json)).
On the labelled cases the grader stayed 27 of 27, with no false accepts, no false rejects, and none of 6 injection attempts getting through ([result](../../lost_and_found_server/eval/results/grade-2026-12-10T22-15-51-028687Z.json)).

A third fix came from searching the desk's own stored records with
owners' words and photos, in a run on licensed video frames that
replays with no key and without the frames. An
owner sure of "sneakers" who misremembered the colour saw nothing: the
cut-off, set by every item's score, landed just above the closest shoe,
and the only item over it was a laptop, left out because it wasn't a
shoe. Now items of
another kind can't raise the cut-off for the kind the owner named. On the
same scores, the 168 fixture searches barely changed (5 of 336 show one
more lookalike), while in that run no search came back empty any more.
The cost is more wrong leads when the owner's item isn't at the desk, for
staff to turn down; a hidden owner's item is worse
([HONEST_RUN, section 8](../HONEST_RUN.md#8-found-and-fixed-other-kinds-crowded-out-the-kind-the-owner-named)).

## Verified and inferred

| Verified (a record anyone can rerun) | Inferred, or not known |
|---|---|
| The eval counts above: live runs saved per case. The current ones are replayed with no key by `scripts/verify.sh`, which fails if a single case differs; the first runs (5 of 10, and the 2 accepted guesses) are saved but not replayed | How real impostors and real owners do: the cases were written by me, not collected in a trial |
| No model output releases an item: tests fail if anything is released without a signed decision | Whether staff read the evidence before signing |
| Sealed details never reach owners: only the seal library reads item records, and a test fails if any other file does | Whether the photo reader finds enough details: on 7 everyday items, none reached the target of 3 |
| Every "N of M" next to a saved result in the README and the docs matches it: gate G1 checks them (128 checks at `3d9eb9e`, 109 of them figures, in six files: README, AGENTS, the card, this case study, the honest run and the attestation), and stopped the run when a wrong one was planted ([report](../../reports/verify-2026-12-15T06-02-59Z.md)) | Whether tomorrow's Gemini gives today's answers: a recording proves the code, not the model |

The README's figures are labelled by where each comes from in
[docs/ATTESTATION.md](../ATTESTATION.md): a saved record, script output,
local evidence or an outside source.

## Failure modes, and the one limitation

The system's card ([docs/findmystuff.card.md](../findmystuff.card.md))
lists ten: drift (a model or prompt changes), contract violation (a
model output treated as a decision), prompt injection, impostor guessing,
a near-identical item mistaken for the owner's, personal details in a
photo, Gemini being down (tested: an outage says "not available", never
"nothing found"), an owner's item hidden, the docs drifting from their
records, and the hosted demo drifting from the commit it should run. Each has the check that catches it.

**The one limitation:** it can't tell a lucky guess, or a near-identical
item, from a memory. "A phone charger" is a right answer for a bag that
holds one, and most bags do; "a NASA sticker on the lid" fits two laptops
alike. Nothing in an answer's text separates the owner from someone who
guessed well. That's why one question is never enough, why "unclear"
never counts, why a contradiction fails, and why a person, not the model,
signs the release, after a possession check when there are lookalikes.

## What I'd do next

Compare text, photo and combined search on photos taken apart from the
desk's (the search mixes them, 70% and 30%, but that mix has never been
measured; the comparison is built and tested, and waits on the photos); run a supervised trial with real owners and impostors; give
the photo reader 3–5 photos per item, as desks take.

## See it

- [Walkthrough](../walkthrough/README.md): one real item from hand-in to
  hand-over, and one wrong claim the desk refused, with screenshots.
- [The honest run](../HONEST_RUN.md): every break attempt, with its
  output.
- Run it yourself: clone the repository, fetch the packages, then
  `scripts/verify.sh` (no key, network or database).
- The hosted demo, up until grades are posted: https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io
  (sign-up is closed; [DEMO-ACCOUNTS.md](../DEMO-ACCOUNTS.md) lists the
  accounts' roles and what each holds, and graders get the passwords with
  the submission).
- The code: https://github.com/pranavpatel0741/findmystuff-ai, and the
  pull requests that added the validation:
  [#26](https://github.com/pranavpatel0741/findmystuff-ai/pull/26) and
  [#33](https://github.com/pranavpatel0741/findmystuff-ai/pull/33).
- The video, "Who Gets the Watch?" (5 min 54 s), is in the repository
  ([docs/video/](../video/FindMyStuff-AI-Who-Gets-the-Watch.mp4)) and
  submitted with the course work;
  [docs/video-script.md](../video-script.md) says what is in it, how it
  was made, and where each figure comes from.
