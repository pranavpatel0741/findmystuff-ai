# Photo comparison: words, a photo, or both

The project's brief asks for text search, image matching and a combined
search compared on independently taken photos, including almost identical
items and items that were never handed in. `bin/eval_photo_match.dart`
does that comparison. The photos have to be real ones, taken apart from
the desk's, and they are still to be taken (below).

A first run searched the desk's own stored records (`database/`): 18
items logged through the app's intake, each as the server indexes it
(stored words, kinds, first photo), against 28 owner reports. Its photos
are Objectron video frames (C-UDA-1.0, local testing only) and two of
the developer's own items; they are gitignored and never committed. The
manifest holds each stored record, the owners' words and each photo's
sha256, so the recorded run replays without the photos (gate G4):

```bash
cd lost_and_found_server && dart run bin/eval_photo_match.dart --replay eval/recordings/photo-match-database.json eval/photos/database/manifest.json
```

16 of its 18 owners' photos are other frames of the video the desk photo
came from, so it isn't the independent comparison this folder is for. It
did find a bug in the search rule
([HONEST_RUN.md, section 8](../../../docs/HONEST_RUN.md#8-found-and-fixed-other-kinds-crowded-out-the-kind-the-owner-named)).

What it measures, for each of the three ways a seeker can search (words
only, photo only, words and photo), under the rule the app uses:

- **Retrieval:** the owner's item ranked first, in the top three, and shown
  at all.
- **Wrong leads:** each report is searched again without the owner's item
  (and the reports for items never handed in are searched once). How often
  nothing was shown, how many items were shown on average, and how often a
  near-identical twin was shown or ranked first.

A wrong lead isn't a release. Whoever claims it still has to answer
questions about sealed details, and a person signs every release
(`bin/eval_claims.dart` counts that part).

## The photos to take

About 27 photos, all taken by you or by someone helping you:

| Folder | How many | What |
|---|---|---|
| `desk/` | 10 | One photo each of 10 everyday items, taken as a desk would: the whole item on a plain counter or table, indoor light. If you can, have someone else take these. |
| `owner/` | 10 | The same 10 items, photographed as their owner might have: on another day, in another place and light, from another angle (in use, on a bed, outdoors). A real older photo from your camera roll is even better. |
| `desk/` | 3 | Near-identical twins: someone else's item of the same kind, colour and, if possible, model as 3 of your 10 (a friend's matching bottle, a second black charger, the same earbuds case). |
| `owner/` | 4 | Items that are **not** in `desk/`, photographed as an owner would: these are reports for items never handed in. |

Good items are the kinds a campus desk sees: water bottle, backpack, keys,
wallet, earbuds case, umbrella, phone in its case, charger, notebook, hat
or jacket.

Keep out of every photo: faces, ID or bank cards, screens showing anything
personal, names, addresses. No photos from the web, and no Objectron
images.

## The manifest

Copy `manifest.example.json` to `manifest.json` and add one entry per
photo:

- **items** (the desk's side): `id`, `photo` (path from this folder), and
  `found`, the record as intake-vision would write it: `category`,
  `colour`, `brand` (or `null`), `material`, `features` (each starting
  with its kind, like `"sticker NASA logo on the lid"`) and `place`. A twin
  also has `"twin_of": "<the item's id>"`.
- **reports** (the owner's side): `id`, `owner_of` (the item's id, or
  `null` for an item never handed in), `photo`, `words` as the owner would
  type them, and optionally `details` (`category`, `colour`, `brand`,
  `material`, `marks`, `place`) and `not_sure` (the detail names they
  aren't sure of).

Write each owner's words before you look at the desk's record, as a real
owner would.

## Running it

From `lost_and_found_server/`:

```bash
GEMINI_API_KEY=... dart run bin/eval_photo_match.dart --record eval/recordings/photo-match.json
```

This makes about 27 photo and 30 text embedding calls, which costs a few
cents. It saves the results in `eval/results/photo-match-<time>.json`,
writes each photo's sha256 into `manifest.json`, and records every vector.

Then anyone can rerun it with no key, no network and no photos:

```bash
dart run bin/eval_photo_match.dart --replay eval/recordings/photo-match.json
```

The photos in `desk/` and `owner/` are gitignored: commit `manifest.json`,
the recording and the result, not the photos. A replay fails, rather than
passing quietly, if a photo has changed since it was recorded or if any
search comes out differently.
