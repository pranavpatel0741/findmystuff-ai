# Design decisions

Why the system is built the way it is. Each entry follows one form: what
was chosen, over what, because of which constraint, and what it costs. The
main trade-offs are also in the README's
[Decisions and trade-offs](TECHNICAL.md#decisions-and-trade-offs) table;
these are the smaller rules behind it. "Checked by" names the test that
enforces a rule; it does not show the rule is the best choice.

Written up by Claude Code (`claude-opus-5-5`) at my request on 12 December
2026, from my build spec and the record of my sessions. Each entry ends
with a **Source** line saying whose decision it was:
- **my spec**: BUILD-SPEC.md, the build spec I handed over on 31 October
  2026 (kept outside this repository), quoted where it gives a reason;
- **my answer**: something I said in a session, quoted with its date (UTC);
- **Claude's choice**: proposed and built by Claude, which I accepted when
  the work was merged. Those entries say "Claude chose"; I have not
  compared them with other values unless the entry says so.

## D-01: Two consistent answers out of three release a claim

I chose **2 consistent answers out of 3** over **3 of 3** because an honest
owner often misremembers one detail (the search eval models this: 72 of its
168 reports get one detail wrong), and over **1 of 3** because one lucky
guess must not be enough. "Unclear" counts as not consistent, so a vague
answer never stands in for knowledge. An item with only two usable details
needs 2 of 2; the threshold never drops below two. The trade-off is that
someone who guesses two common details (a colour and a brand) can pass the
questions, which is why passing only proposes a release: a person signs it
and the owner shows a one-time code at the desk.

**Changed on 10 December 2026:** an answer graded inconsistent now fails the questions, however
many others agree. That was chosen over 2 of 3 whatever the third says
because owners whose own item wasn't at the desk passed on its
near-identical twin in 5 of 10 claims, each on the shared brand and one
vague answer, and in 4 of the 5 another answer had contradicted the
record; with the change, 1 of 10 (`bin/eval_claims.dart`). The trade-off:
an owner who misremembers one detail no longer passes the questions (0 of
10 in the same eval, from 10 of 10) and reaches staff as "could not be
verified"; staff can still release with a reason, or after a possession
check. A wrong release can't be undone; a conversation at the desk can.

- Source: my spec for 2 of 3 and 2 of 2 ("Release threshold is **2 of 3
  consistent**", "The threshold never relaxes to compensate for having
  fewer features"); its test has honest owners "deliberately misremember
  one detail". The 10 December change was Claude's, found while measuring
  under my "I want ace in this so do whatever it takes" (2026-12-10 22:38);
  I didn't choose it on its own.
- Code: `lost_and_found_server/lib/src/services/challenge.dart` (`selectChallenge`, `challengePassed`)
- Checked by: `lost_and_found_server/test/unit/challenge_test.dart`, tests "2 of 3 passes; unclear never counts", "an answer that contradicts the record fails the challenge" and "2 of 2 when there are only two; nothing passes with none"; measured by `lost_and_found_server/bin/eval_claims.dart` (replayed in gate G4)

## D-02: Search vectors stay sealed with the item

I chose to keep each item's search vectors in the sealed store and match
only inside the server over a public search index because a vector made
from the finder's description can be probed (search until something
matches) or partly turned back into the details the questions ask about.
The trade-off is that search can't use a hosted vector database, and every
search goes through the seal library.

- Source: my spec, rule I1 ("`SEALED` (sharp images, full attributes,
  embeddings)"; "No code path reachable from a claimant session returns a
  `SEALED` field").
- Code: `lost_and_found_server/lib/src/seal/seal.dart` (`matchCandidates`)
- Checked by: `lost_and_found_server/test/integration/seal_test.dart` (needs the test database)

## D-03: An item whose every photo shows personal details is listed without a photo

Claude chose to list such an item **with no picture** over **holding it back
for staff** because an owner who can't find their item is worse off than
one who can't see it; the category and the desk are still shown. The
trade-off is a less recognisable listing until staff add a safe photo.

- Source: my spec says a frame showing a legible name or address "is
  excluded from the blur source and flagged for the admin"; what to do
  when every frame is flagged was Claude's choice (M3, 31 October 2026).
- Code: `lost_and_found_server/lib/src/services/intake_vision_call.dart` (frames flagged in `piiFrames` are never published)
- Checked by: `lost_and_found_server/test/integration/publish_test.dart`, test "personal details in every frame: listed without a photo" (needs the test database); `lost_and_found_server/test/unit/intake_vision_test.dart`, test "PII frames stay in range; PII with no frame blocks every frame"

## D-04: Text counts 0.7 and photos 0.3 in search; a "not sure" detail counts 0.4

Claude chose to weight the owner's words over their photo because most
reports have no photo and words carry the identifying details. The
trade-off is that a good photo match with vague words can be missed.

These weights were set in M4 (`70bb2ba`) and haven't changed since. The
search eval ran with them fixed, so they have not been tuned or compared
with other values.

- Source: my spec sets the rules ("Weights are tunable"; a field marked
  *not sure* "is down-weighted, never used to exclude"). The numbers 0.7,
  0.3 and 0.4 were Claude's choice in M4 (31 October 2026).
- Code: `lost_and_found_server/lib/src/services/match.dart` (`textWeight`, `imageWeight`, `unsureWeight`)

## D-05: At most 5 loss reports per account per day

Claude chose a **daily cap of 5** over **no cap** because each report runs a paid
embedding and a search that shows which desks hold similar items, so
unlimited reports would let someone map what's in lost and found. The
trade-off is that a person who lost more than five things in a day must
wait or go to a desk.

- Source: Claude's choice (M6, `7f60320`, 1 November 2026); my spec
  doesn't set a cap.
- Code: `lost_and_found_server/lib/src/services/loss_search.dart` (`maxReportsPerDay`)
- Checked by: `lost_and_found_server/test/integration/search_test.dart`, test "reports per day are capped; searching again is not" (needs the test database)

## D-06: How long things are kept

Claude chose short, fixed periods over keeping everything because photos
and sealed details identify people and items. The trade-off is that a
dispute raised after 30 days has the record of what happened but not the
photos.

The periods: found items held 90 days before staff dispose of them; 7 days
to collect after a release, with a reminder 2 days before; photos and
sealed details deleted 30 days after a release or hand-over; closed loss
reports purged after 30 days and unclosed ones after 180. The system only
lists items as due for disposal; a person confirms it.

- Source: my spec asks for "retention and disposal" (milestone M6); the
  periods were Claude's choice in M6 (`7f60320`, 1 November 2026), not
  taken from any university's policy.
- Code: `lost_and_found_server/lib/src/services/retention.dart`

## D-07: The public photo is at most 800 px with a 2% blur

I chose a blur strong enough that writing and serial numbers can't be
read, over a light blur, because those are exactly the details the
questions ask about. The trade-off is that owners recognise items by shape
and colour only.

The public copy is shrunk to at most 800 px on its long edge and blurred
with a radius of 2% of the image, with metadata stripped. The photo eval
saves blurred copies for a person to check by eye; no result of that check
is recorded in the repository.

- Source: my spec ("Downscale to at most 800px long edge **before**
  blurring"; a radius "tuned so category and silhouette survive and text,
  logos and small marks do not. Start at ~2% of the image's long edge").
  The radius was never tuned past that starting point.
- Code: `lost_and_found_server/lib/src/services/blur_view.dart` (`maxPublicEdge`, `blurRadiusFraction`)
- Checked by: `lost_and_found_server/test/unit/blur_view_test.dart`: the copy is at most 800 px, EXIF is stripped, and on a synthetic image 6 px bars (about the stroke of small text) are erased while a large shape survives. That is a proxy for unreadable writing, not a test on real photos.

## D-08: Demo accounts take their password from the setting at each start

Claude chose to **reset each listed demo account's password from the setting**
over **creating accounts once and leaving them** because the demo sheet and
the server must always agree before a class demo; accounts not in the
setting are never touched. The trade-off is that a password changed in the
app is overwritten at the next restart, which is acceptable only for demo
accounts.

- Source: Claude's choice (`47a3435`, 3 December 2026, merged in pull
  request #21), made while preparing the class demo.
- Code: `lost_and_found_server/lib/src/services/demo_accounts.dart` (`syncDemoAccounts`)
- Checked by: `lost_and_found_server/test/integration/demo_accounts_test.dart` (needs the test database)

## D-09: A second claimant gets different questions

I chose to give each new claimant a **different set of questions** where the
item has enough details over **the same three for everyone** because one
person's attempt should teach the next nothing. The trade-off: an item with
exactly three details has only one set, so later claimants get the same
questions.

- Source: my spec ("Two claimants on one item get different feature
  selections").
- Code: `lost_and_found_server/lib/src/services/challenge.dart` (`selectChallenge`, `previous`)
- Checked by: `lost_and_found_server/test/unit/challenge_test.dart`, test "a second claimant gets a different selection"

## D-10: The evidence tiers

I chose tiers by fixed rule over a score: 4 possession proven in person,
3 named what the finder photographed inside a closed item, 2 passed the
questions, 1 reported lost before the item was listed, 0 nothing beyond the
public view. Naming what's inside a closed bag ranks above the questions
because an impostor can't see inside it. Identity is never a tier. The
trade-off is that tiers are coarse; staff still weigh the answers.

- Source: my spec's tier table, which also says identity "is **not a
  tier**".
- Code: `lost_and_found_server/lib/src/services/challenge.dart` (`evidenceTier`)
- Checked by: `lost_and_found_server/test/unit/challenge_test.dart`, group "evidence tier, by rule"

## D-11: Items of another kind don't set the cut-off for the kind the owner named

**Added on 10 December 2026.** I chose a cut-off that is **the lower of two**, one set by
every item's score and one set only by the items the owner could be shown,
over **a cut-off set by every item** (`relative/3`) because, in the photo
comparison, an owner sure of "sneakers" who misremembered the colour saw
nothing: the cut-off, set by all 18 scores, sat just above the closest
shoe (0.6401 against 0.6397), and the only item over it, a laptop, was
then left out by the kind check. I chose it over **a
cut-off set by the named kind alone** because that lost an owner's grey
laptop among other laptops, whose scores bunch near the top. The lower of
the two never shows less than `relative/3`. The trade-off: when the
owner's item isn't at the desk, a search shows the closest items of the
named kind instead of nothing (2.8 items on average where it was 1.5, in
the photo comparison's words-only searches), each a lead staff turn down;
with fewer than 5 items of that kind at the desk, every one above the
floor shows. On the 168 fixture reports, 5 of 336 searches changed.

- Source: my answer. Claude found the problem in the photo comparison and
  proposed the fix; I said "Yes, fix it" (2026-12-10 23:28).
- Code: `lost_and_found_server/lib/src/services/match.dart` (`cutoffOf`, `matchRule`)
- Checked by: `lost_and_found_server/test/unit/match_test.dart`, tests "items of another kind never set the cut-off, so the named kind still shows", "it never shows less than relative/3 did" and "the closest item of the named kind always shows"; measured by `lost_and_found_server/bin/eval_match.dart` and `bin/eval_photo_match.dart`, which print `relative/3` on the same scores (both replayed in gate G4)

## D-12: Gemini for the model calls, not `claude -p` or a local model

The server calls a model at run time in three places: reading a found
item's photos, embedding text for search, and grading one answer against
one sealed detail. All three go to Gemini through a paid key, kept in the
server's config locally and in Azure Key Vault on the hosted demo:
Gemini 3.8 Flash reads photos, Gemini 3.1 Flash-Lite grades, and
`gemini-embedding-2` embeds. I chose them over `claude -p` or a model run
locally because of cost and photos: they were the cheapest models that
still read the photos accurately, with the cheaper Flash-Lite kept to
grading, where it matched Flash on every labelled case in its later runs
(26 of 27 in two of its first four runs with the same prompt, on 2
November). The trade-off:
the live path needs a key, and a grader has none. So every eval was
recorded once live and is replayed with no key or network (gate G4), the
tests use stand-in models, and a model or prompt change means
re-recording, because a request that wasn't recorded fails the replay.

- Source: my answer (2026-12-15, "Cost and photos").
- Code: `lost_and_found_server/lib/src/services/agents/gemini_client.dart` (`JsonModel`), `lost_and_found_server/lib/src/services/agents/embedder.dart` (`Embedder`), `lost_and_found_server/lib/src/services/agents/replay.dart`
- Checked by: `lost_and_found_server/test/unit/replay_test.dart`; measured by the five `--replay` commands in the README's [Tests and evals](../README.md#tests-and-evals), all in gate G4

