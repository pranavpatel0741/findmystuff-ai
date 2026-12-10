# Design decisions

Why the system is built the way it is. Each entry follows one form: what
was chosen, over what, because of which constraint, and what it costs. The
main trade-offs are also in the README's
[Decisions and trade-offs](../README.md#decisions-and-trade-offs) table;
these are the smaller rules behind it. "Checked by" names the test that
enforces a rule; it does not show the rule is the best choice.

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

**Changed on 10 December 2026 (draft, for the project's owner to
confirm):** an answer graded inconsistent now fails the questions, however
many others agree. I chose that over 2 of 3 whatever the third says
because owners whose own item wasn't at the desk passed on its
near-identical twin in 5 of 10 claims, each on the shared brand and one
vague answer, and in 4 of the 5 another answer had contradicted the
record; with the change, 1 of 10 (`bin/eval_claims.dart`). The trade-off:
an owner who misremembers one detail no longer passes the questions (0 of
10 in the same eval, from 10 of 10) and reaches staff as "could not be
verified"; staff can still release with a reason, or after a possession
check. A wrong release can't be undone; a conversation at the desk can.

- Code: `lost_and_found_server/lib/src/services/challenge.dart` (`selectChallenge`, `challengePassed`)
- Checked by: `lost_and_found_server/test/unit/challenge_test.dart`, tests "2 of 3 passes; unclear never counts", "an answer that contradicts the record fails the challenge" and "2 of 2 when there are only two; nothing passes with none"; measured by `lost_and_found_server/bin/eval_claims.dart` (replayed in gate G4)

## D-02: Search vectors stay sealed with the item

I chose to keep each item's search vectors in the sealed store and match
only inside the server over a public search index because a vector made
from the finder's description can be probed (search until something
matches) or partly turned back into the details the questions ask about.
The trade-off is that search can't use a hosted vector database, and every
search goes through the seal library.

- Code: `lost_and_found_server/lib/src/seal/seal.dart` (`matchCandidates`)
- Checked by: `lost_and_found_server/test/integration/seal_test.dart` (needs the test database)

## D-03: An item whose every photo shows personal details is listed without a photo

I chose to list such an item **with no picture** over **holding it back
for staff** because an owner who can't find their item is worse off than
one who can't see it; the category and the desk are still shown. The
trade-off is a less recognisable listing until staff add a safe photo.

- Code: `lost_and_found_server/lib/src/services/intake_vision_call.dart` (frames flagged in `piiFrames` are never published)
- Checked by: `lost_and_found_server/test/integration/publish_test.dart`, test "personal details in every frame: listed without a photo" (needs the test database); `lost_and_found_server/test/unit/intake_vision_test.dart`, test "PII frames stay in range; PII with no frame blocks every frame"

## D-04: Text counts 0.7 and photos 0.3 in search; a "not sure" detail counts 0.4

> **Draft, needs your reason.** I chose to weight the owner's words over
> their photo because most reports have no photo and words carry the
> identifying details; the trade-off is that a good photo match with vague
> words can be missed.

These weights were set in M4 (`70bb2ba`) and haven't changed since. The
search eval ran with them fixed, so they have not been tuned or compared
with other values.

- Code: `lost_and_found_server/lib/src/services/match.dart` (`textWeight`, `imageWeight`, `unsureWeight`)

## D-05: At most 5 loss reports per account per day

I chose a **daily cap of 5** over **no cap** because each report runs a paid
embedding and a search that shows which desks hold similar items, so
unlimited reports would let someone map what's in lost and found. The
trade-off is that a person who lost more than five things in a day must
wait or go to a desk.

- Code: `lost_and_found_server/lib/src/services/loss_search.dart` (`maxReportsPerDay`)
- Checked by: `lost_and_found_server/test/integration/search_test.dart`, test "reports per day are capped; searching again is not" (needs the test database)

## D-06: How long things are kept

> **Draft, needs your reason.** I chose short, fixed periods over keeping
> everything because photos and sealed details identify people and items;
> the trade-off is that a dispute raised after 30 days has the record of
> what happened but not the photos.

The periods: found items held 90 days before staff dispose of them; 7 days
to collect after a release, with a reminder 2 days before; photos and
sealed details deleted 30 days after a release or hand-over; closed loss
reports purged after 30 days and unclosed ones after 180. The system only
lists items as due for disposal; a person confirms it.

- Code: `lost_and_found_server/lib/src/services/retention.dart`

## D-07: The public photo is at most 800 px with a 2% blur

> **Draft, needs your reason.** I chose a blur strong enough that writing
> and serial numbers can't be read, over a light blur, because those are
> exactly the details the questions ask about; the trade-off is that owners
> recognise items by shape and colour only.

The public copy is shrunk to at most 800 px on its long edge and blurred
with a radius of 2% of the image, with metadata stripped. The photo eval
saves blurred copies for a person to check by eye; no result of that check
is recorded in the repository.

- Code: `lost_and_found_server/lib/src/services/blur_view.dart` (`maxPublicEdge`, `blurRadiusFraction`)
- Checked by: `lost_and_found_server/test/unit/blur_view_test.dart`: the copy is at most 800 px, EXIF is stripped, and on a synthetic image 6 px bars (about the stroke of small text) are erased while a large shape survives. That is a proxy for unreadable writing, not a test on real photos.

## D-08: Demo accounts take their password from the setting at each start

I chose to **reset each listed demo account's password from the setting**
over **creating accounts once and leaving them** because the demo sheet and
the server must always agree before a class demo; accounts not in the
setting are never touched. The trade-off is that a password changed in the
app is overwritten at the next restart, which is acceptable only for demo
accounts.

- Code: `lost_and_found_server/lib/src/services/demo_accounts.dart` (`syncDemoAccounts`)
- Checked by: `lost_and_found_server/test/integration/demo_accounts_test.dart` (needs the test database)

## D-09: A second claimant gets different questions

I chose to give each new claimant a **different set of questions** where the
item has enough details over **the same three for everyone** because one
person's attempt should teach the next nothing. The trade-off: an item with
exactly three details has only one set, so later claimants get the same
questions.

- Code: `lost_and_found_server/lib/src/services/challenge.dart` (`selectChallenge`, `previous`)
- Checked by: `lost_and_found_server/test/unit/challenge_test.dart`, test "a second claimant gets a different selection"

## D-10: The evidence tiers

I chose tiers by fixed rule over a score: 4 possession proven in person,
3 named what the finder photographed inside a closed item, 2 passed the
questions, 1 reported lost before the item was listed, 0 nothing beyond the
public view. Naming what's inside a closed bag ranks above the questions
because an impostor can't see inside it. Identity is never a tier. The
trade-off is that tiers are coarse; staff still weigh the answers.

- Code: `lost_and_found_server/lib/src/services/challenge.dart` (`evidenceTier`)
- Checked by: `lost_and_found_server/test/unit/challenge_test.dart`, group "evidence tier, by rule"

## D-11: Items of another kind don't set the cut-off for the kind the owner named

**Added on 10 December 2026 (draft, for the project's owner to
confirm).** I chose a cut-off that is **the lower of two**, one set by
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

- Code: `lost_and_found_server/lib/src/services/match.dart` (`cutoffOf`, `matchRule`)
- Checked by: `lost_and_found_server/test/unit/match_test.dart`, tests "items of another kind never set the cut-off, so the named kind still shows", "it never shows less than relative/3 did" and "the closest item of the named kind always shows"; measured by `lost_and_found_server/bin/eval_match.dart` and `bin/eval_photo_match.dart`, which print `relative/3` on the same scores (both replayed in gate G4)
