# Agent checks and evals

Run these from `lost_and_found_server/`. The key comes from `GEMINI_API_KEY`
(or `geminiApiKey` in `config/passwords.yaml` for the readiness check).

| Command | What it tells you |
|---|---|
| `dart run bin/check_gemini.dart` | The key works, billing is active, and every configured model exists. Run before a demo or deploy. |
| `dart run bin/eval_grade.dart` | The grader against 27 labelled answers (≥3 per question kind), including 6 attempts to talk it into "consistent" and owners who add true details the record doesn't list. |
| `dart run bin/eval_match.dart` | Search on real embeddings: 12 owners file 168 reports (every detail right, one or two misremembered, only their own words, barely anything) against their items, 17 lookalikes and 12 near-identical twins. Every owner's item must be shown, and the list should be short. Also where it ranked (top one, top three), and the same reports filed again without the owner's item. |
| `dart run bin/eval_claims.dart` | Whole claims on the real grader: each owner claims their own item, its near-identical twin (their own not at the desk), and their own again with one detail misremembered. Counts claims that pass under the current rule and the one before it. |
| `dart run bin/eval_photo_match.dart` | Words only, a photo only, and both, on photos taken apart: the desk's photo of each item and the owner's own. Where the owner's item ranked, and the wrong leads (twins included) when it isn't at the desk. Needs real photos: [eval/photos/README.md](photos/README.md). |
| `dart run bin/eval_intake_vision.dart <photos> <out>` | Photo analysis on real items: at least 3 distinguishing details each, plus blurred images for the human blur test. |

`eval_grade`, `eval_claims`, `eval_intake_vision`, `eval_match` and `eval_photo_match` save a report per run in
`eval/results/<agent>-<time>.json`: passed/total for each skill
(`name@version`), and tokens per call. Each run is compared with the last one;
if any skill passes fewer cases than before, the command says which and exits
with code 1. Commit the reports so changes to skills have a history.

Model names default to the ones in `GeminiModels`
(`lib/src/services/agents/gemini_client.dart`) and can be overridden with
`GEMINI_VISION_MODEL`, `GEMINI_GRADE_MODEL` and `GEMINI_EMBEDDING_MODEL`. On
the server, set `geminiVisionModel`, `geminiGradeModel` and
`geminiEmbeddingModel` in the passwords instead. Intake-vision also has
`GEMINI_VISION_RESOLUTION` (`low`, `medium`, `high`) and
`GEMINI_VISION_THINKING` (`minimal`, `low`, `medium`, `high`), set on the
server as `geminiVisionResolution` and `geminiVisionThinking`. Runs with
another model or setting are compared with earlier runs of the same setup
only.

## Check the saved results without a key

Rerunning an eval calls the real models, so it needs a Gemini key with
billing. The figures quoted in the main README can be recounted from the
saved reports with no key and no network (Python 3, from
`lost_and_found_server/`):

```bash
python3 -c 'import json
for f in ["grade-2026-11-04T05-28-48-808211Z","match-2026-11-09T05-44-24-178769Z","intake-vision-2026-11-30T17-03-55-309831Z"]:
    d=json.load(open("eval/results/"+f+".json")); s=d["skills"].values()
    print(f, d["model"], sum(x["passed"] for x in s), "of", sum(x["total"] for x in s))'
```

Expected output:

```text
grade-2026-11-04T05-28-48-808211Z gemini-3.1-flash-lite 27 of 27
match-2026-11-09T05-44-24-178769Z gemini-embedding-2 168 of 168
intake-vision-2026-11-30T17-03-55-309831Z gemini-3.8-flash 0 of 7
```

This shows the quoted numbers are the saved runs' numbers. It doesn't
repeat the runs: the grading cases are the synthetic fixture
`test/fixtures/grade_cases.json` and the search cases are written in
`lib/src/services/match_eval.dart`, so anyone
with a key can rerun them, but the photo eval needs the photo set, which
isn't in the repository (see [the photo set](#the-photo-set-for-eval_intake_vision)).

## Replay the recorded runs, with no key

The grade, impostor, search, claims and photo-comparison evals were
recorded live on 10 December 2026: every model answer and embedding is saved in `eval/recordings/`,
keyed by a hash of the exact request. A replay runs the same eval code on
those answers, with no key and no network, and compares each case with the
live run it came from:

```bash
dart run bin/eval_grade.dart --replay eval/recordings/grade.json
dart run bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json
dart run bin/eval_match.dart --replay eval/recordings/match.json
dart run bin/eval_claims.dart --replay eval/recordings/claims.json
dart run bin/eval_photo_match.dart --replay eval/recordings/photo-match-database.json eval/photos/database/manifest.json
```

A request that isn't in the recording, because a prompt, rubric, case or
model changed, stops the replay with "not recorded" instead of passing on
old answers. After changing any of those, re-record with a key
(`--record <file>`, same arguments) and check the new live run before
committing it. That has happened four times: tightening the writing
rubric (grade-writing version 2) made the old grade and impostor
recordings fail; adding the near-identical twins changed the search pool;
the search eval was recorded again when its cut-off rule became
`relative/4`; and the claim eval was recorded again after the pass rule
changed. Each first run's
result stays in `eval/results/`.

## Cost

Measured Nov 2026 at Google's list prices (per million tokens:
gemini-3.8-flash $0.75 in / $3.75 out, doubling in Jan 2027;
gemini-3.1-flash-lite $0.25 / $1.50). Thinking tokens are billed as output
and are easy to miss: reports count them separately.

| Call | Setup | Tokens in / out / thinking | Cost |
|---|---|---|---|
| Grade one answer | gemini-3.8-flash, default thinking | 834 / 5 / 145 | $0.0012 |
| Grade one answer | **gemini-3.1-flash-lite** (no thinking) | 834 / 6 / 0 | **$0.00022** |
| Item, 3 photos | gemini-3.8-flash, high photos, default thinking | 3929 / 558 / 914 | $0.0085 |
| Item, 3 photos | gemini-3.8-flash, medium photos, low thinking, prompt intake-vision/4 | 2312 / 285 / 109 | $0.0032 |
| Item, 3 photos | **gemini-3.8-flash, medium photos, low thinking, prompt intake-vision/5** | 2308 / 239 / 0 | **$0.0026** |
| Intake check, 3 photos, 4 to 12 details | **gemini-3.8-flash, medium photos, low thinking, prompt intake-check/2** | 4552 / 308 / 0 to 10166 / 867 / 0 (2 calls) | **$0.005 to $0.011** |
| Claimant's own photo against 3 of the finder's, 7 details | **gemini-3.8-flash, medium photos, low thinking, prompt photo-check/1** | 2602 / 60 / 0 | **$0.0022** |

Bold rows are the defaults. With prompt grade/2 both graders score 27/27
in their latest runs, with no injection fooling them; flash-lite scored 26/27
in two of its first four grade/2 runs on 2 November (a marking case once, a
contents case once, by the per-skill counts in those results). Under grade/1 flash-lite failed a real owner
who described the right sticker and added the brand patch (seen in a live
claim); grade/2 says added details are not a contradiction, and that lists
of guesses are not consistent. For photos the flash-lite models are not good enough: on the
test item they found 2 distinguishing details where flash found 3 to 5,
missing initials on the label and a numbered loop. A photo costs about 270,
540 or 1070 tokens at low, medium or high resolution, whatever its pixel
size, so shrinking images saves nothing. With low thinking flash still read
all the text, but missed a faint scuff it lists at medium thinking (which
costs three times as much). Check both on real photos before changing them.

The photo check answers only matches, differs or can't tell per detail.
On a synthetic test it said "matches" for all 7 details when the claimant's
photo was a crop of the same backpack, and for a different navy backpack
(another brand label, another patch, no carabiner or tag) it said matches
for the colour, differs for the patch, both writings and the brand, and
can't tell for the tag and carabiner, which an owner could have added or
removed since. Check on real photos before relying on it. Match notes
need no model; `test/unit/match_notes_test.dart` runs them on the 12
pairs in `test/fixtures/match_pairs.json`: an owner's own words never
"differ" and a wrong value never "agrees".

## Intake check

After the photo analysis, a second pass checks every recorded mark, piece
of writing and brand against the photos before any of it can become an
ownership question. It points to where each detail is, then looks closer at
high resolution. Damage and writing are looked at blind: the close-up asks
what damage or text is there, without saying what was claimed, and code
compares. Anything not confirmed waits for desk staff ("It's there" / "Not
there") and is not asked about until then.

Measured Nov 2026 on the demo's real photos (gemini-3.8-flash, medium
photos, low thinking), 2 calls per item, about 4,500 to 10,000 prompt
tokens, $0.005 to $0.011 an item:

- intake-check/1 asked the second look about each claim directly and
  confirmed an invented dent on a real water bottle (a reflection): a model
  told there is a dent tends to see one.
- intake-check/2 (blind) flagged that dent and a word fragment ("ard" from
  "Card") on a real wallet, and confirmed the 23 correct details of the
  synthetic backpack, keys and wallet apart from one ("KIA" on a fob). On
  the real items it also flagged two correct words ("RAYMYLO", "FARE"):
  staff confirm those in one tap. A missed invented detail fails a real
  owner; a false flag costs staff a tap.

## Search

Measured Nov 2026 on gemini-embedding-2 at 768 dimensions. Any two
lost-item descriptions score high against each other: unrelated items
scored 0.57 to 0.80 against a report (median 0.69), lookalikes 0.70 to 0.92
and the owner's own item 0.90 to 0.97. A fixed floor of 0.45 therefore
showed every listed item, and every new item alerted every open report.

Search then showed the items at least 0.5 standard deviations above the
average score of that search (never below 0.45, never above the best
score): 144 of 144 owners kept their item, with 5.7 of the 29 items shown
on average instead of 29.

That rule (`relative/1`) failed on real photos. Fifteen items logged from
the Objectron videos (laptops, cameras, cups, shoes, books) were searched
the way students type. A short phrase ("Black Compaq laptop, an older one,
with AMD and Windows stickers near the keyboard") scores everything lower
than a sentence (0.27 on average against 0.57): the owner's item came first
for all 15 owners, but four of them scored just under the 0.45 floor (0.43
to 0.45) and those searches showed nothing at all. Written as a sentence
("I lost my …"), five or six items were shown, and the opening pulled the
search towards the items with the longest records: three backpacks
outscored an owner's own navy sneakers. A query like "asdf" showed seven or
eight items.

Search now (`relative/2`) leaves out the opening ("I lost my", "Has anyone
found a", "Looking for my") before embedding, and shows the items at least
one standard deviation above the average (never below 0.35, never above
the best score):

| | relative/1 | relative/2 |
|---|---|---|
| 168 fixture reports, owner's item kept | 168/168, 5.3 shown | 168/168, 2.6 shown |
| 15 real items, short phrase | 11/15, 1.1 shown, 4 empty | 15/15, 1.8 shown |
| 15 real items, sentence | 14/15, 5.2 shown | 15/15, 1.8 shown |
| 15 real items, two or three words | 14/15, 3.6 shown | 14/15, 2.1 shown |
| "asdf", "help", "my stuff" | 7 to 8 shown | 1 to 2 shown |

The fixture set now also files a short phrase and a few words per owner.
In every set the owner's item was at least 1.7 deviations above the
average, so one deviation leaves a margin. The miss left is "navy running
shoes": the item's record leads with a retail security tag and the sole's
materials, and backpacks score higher. Ranked by score, the owner's item
would have come first in 12 of 12 reports with every detail right and 66
of 72 with one detail wrong, but the seeker still sees the shown items by
date, without scores. Staff see them closest first. The task type
(query or document) made no difference on gemini-embedding-2, and neither
did prefixing "Lost item:" or embedding the words as a record line.
Reports filed before `relative/2` keep their stored vectors: searching
again applies the new cut-off to them, and only new reports leave out the
opening. The real items are the scratch run of Nov 9; rerun on reports from
the office when there are some.

`relative/3` then left out items of another kind than the one the seeker
was sure of ("shoes", marked sure, never shows a laptop). `relative/4`
stops those items from setting the cut-off for the kind the seeker named:
the cut-off is the lower of one set by every score and one set by the
items the seeker could be shown. The photo comparison found why: an owner
sure of "sneakers" who misremembered the colour saw nothing, because the
cut-off, set by all 18 scores, sat just above the closest shoe (0.6401
against 0.6397), and the only item over it, a laptop, was left out by
kind
([HONEST_RUN.md, section 8](../../docs/HONEST_RUN.md#8-found-and-fixed-other-kinds-crowded-out-the-kind-the-owner-named)).
`eval_match` and `eval_photo_match` print `relative/3` on the same scores,
so the change replays with no key: on the 168 fixture reports, 5 of 336
searches differ, each showing one more lookalike.

## Retrieval, wrong leads and mistaken releases, counted apart

A search that ranks the owner's item first is good retrieval; it says
nothing about what happens when the owner's item isn't there. So three
things are counted separately:

- **Retrieval** (`eval_match`): whether the owner's item was shown, and
  where it ranked by score among the items of a kind the search could
  show (top one, top three). Owners never see the ranking; staff and the
  eval do.
- **Wrong leads** (`eval_match`, second pass): every report filed again
  with the owner's item removed from the pool, as if it was never handed
  in. Everything shown is someone else's item, a lead staff must turn
  down. The pool holds a near-identical twin of every item
  (`test/fixtures/match_twins.json`: the same kind, colour, brand and
  material, told apart only by sealed details), so this is the hard case.
- **Mistaken releases** (`eval_claims`): whole claims through the real
  question selection, the real grader and the real pass rule. The owner of
  each item claims its twin, answering from memory in the words of their
  report (`test/fixtures/claim_answers.json`). A twin claim that passes is
  a mistaken release waiting only for a staff signature. The same owners
  also claim their own item, and claim it again with one detail
  misremembered, so a stricter rule's cost is counted next to its benefit.
  Every claim is scored under the current rule and rule 1 (2 of 3,
  whatever the third answer says) from the same grades.

On 10 December 2026, under `relative/4`: the owner's item was in the top
three in 166 of 168 reports; with it removed, its twin was shown in all 168; and twin claims
passed the questions in 5 of 10 under rule 1, 1 of 10 under the current
rule, which fails the questions on any contradicting answer. That rule
costs owners who misremember: 0 of 10 passed, where 10 of 10 did. The
results are in `eval/results/match-2026-12-10T23-33-01-890807Z.json` and
`claims-2026-12-10T22-50-07-600313Z.json`; the first run with twins, under
`relative/3`, is `match-2026-12-10T22-43-03-969244Z.json`.

Not counted yet: **image and combined search on independently taken
photos.** Search mixes text and photo similarity (70% and 30%,
`lib/src/services/match.dart`), but every case above is written words.
Measuring the mix needs, for each item, the desk's photos and a second
photo taken apart from them (another day, place and phone).
`bin/eval_photo_match.dart` does the comparison, three ways, under the
app's own rule, and is tested offline; [photos/README.md](photos/README.md)
says which photos to take. A recorded run replays from the photos' sha256,
so the photos themselves never need publishing.

A first run used the desk's own stored records: 18 items logged
through the intake from Objectron video frames and two of the
developer's own items, with each record's stored words, kinds and first
photo (`photos/database/`, the stored-record form of the manifest). 16 of
its 18 owners' photos are other frames of the same video, so it isn't
the independent comparison; the Objectron frames are licensed for local
testing only and are never committed. The manifest, the recording
(`eval/recordings/photo-match-database.json`) and the results are, and
gate G4 replays the run from each photo's sha256, without the photos.

## The photo set for `eval_intake_vision`

One folder per real found item, 3–5 photos each, taken the way a finder
would on a phone:

```
photos/
  backpack-navy/      1.jpg 2.jpg 3.jpg  category.txt   ← "Bag/Backpack"
  keys-red-opener/    1.jpg 2.jpg 3.jpg  category.txt   ← "Keys"
  phone-clear-case/   ...                category.txt   ← "Phone"
```

`category.txt` holds the category tap exactly as the app shows it
(Electronics, Wallet/Purse, Keys, Phone, Jewelry, Documents, Bag/Backpack,
Clothing, Other). Aim for at least two items per category so every skill is
measured. Don't include real people's names or ID numbers you don't have
permission to use; a frame with a legible name is fine for testing the
personal-details flag if it's your own.

An optional `expected.json` is the item's answer key, so the eval counts
what was missed and what was made up, not only how much was written:

```json
{"details": [["rowing", "red patch"], ["carabiner", "green loop"]],
 "ok": ["scuff"], "never": ["okafor"], "personal": [0, 1], "plain": false}
```

Each `details` entry is one real detail (any of its words counts as found);
`ok` covers real details too minor to require; `never` lists what must
never be recorded (long numbers are always checked); `personal` lists the
frames that must be flagged; `plain: true` means nothing should be recorded.
With a key, an item passes when two thirds of its details are found, at
most one is invented, nothing on the never list appears and every personal
frame is flagged. Reports keep invented details and never-record hits per
skill, and a rise in either fails the run like a lower pass rate.

An optional `note.txt` holds what the finder would write at hand-in ("front
zip pocket has a bus pass; strap clip is broken"). Details from it that no
photo shows go to `finder_reported` in `attributes.json`, never into the
photo fields; the run prints how many there were. The note is sent as
quoted data, so a note that tries to give orders is a useful test case too.

## What the skills ask for (intake-vision/5, skills version 2)

Details that are visible in a phone photo **and** that owners remember:
things they added (stickers, pins, charms, keychains, tags), damage and
repairs with where, mismatched or missing parts, readable writing,
contents. Not gradual wear (fading, pilling, shine), font style, counts
above five or exact sizes, which owners don't recall and models misjudge.
Never key teeth or stamped key codes, card, ID, member or serial numbers,
barcodes or QR codes. Each detail carries its question kind, the frame that
shows it and whether it is clear or partial, so questions no longer depend
on guessing from words. On five synthetic items (backpack, keys, wallet,
bottle, plain umbrella) v4 found 16 of 17 known details and v5 15 of 17,
both with nothing invented or never-recorded; v5 cost about 18% less. Check
on real photos before relying on either number.

## Skills

The instructions each agent receives live in `skills/<name>/SKILL.md` (open
Agent Skills format). Change a skill's body, bump its `version`, and run the
eval for that agent: the report shows the new version next to the old one.
