# Video script: FindMyStuff AI (about 5 minutes)

The brief asks for 3–6 minutes with an uncut live terminal run. Part 3 is
that run: one take, no edits, at a readable font size (about 18 pt) in a
terminal at the repository root. Every command below was run on
10 December 2026 and rehearsed again on 12 December; the timings are from
the rehearsal.

Before recording: fetch the packages once (README, "Tests and evals"),
close anything showing keys or personal files, and clear the terminal.

## 1. The problem (0:00–0:40)

On screen: the README's "The problem" section, or the first walkthrough
screenshot.

> A campus has several lost-and-found desks, and anyone can walk up and say
> "that's mine." Post a sharp photo of every item and you've published the
> proof of ownership. Judge by eye and there's no record of why an item
> went to whoever asked. FindMyStuff AI keeps the identifying details
> sealed, asks only questions the owner could answer, and leaves the
> decision to a person.

## 2. What it does (0:40–1:40)

On screen: walkthrough screenshots, or the hosted demo if it's running:
the desk's hand-in, the blurred public photo, an owner's search, the three
questions, the staff claim page with one verdict per answer, the signed
release.

> Gemini reads the photos into sealed details only the desk can see. An
> owner sees a blurred copy. To claim, they answer three questions picked
> by code from templates. Gemini grades each answer on its own: consistent,
> inconsistent or unclear, nothing more. Code needs two consistent answers
> and none that contradicts the record, and a person signs the release. No
> model output ever hands an item over.

## 3. The uncut terminal run (1:40–3:40)

Say before starting: "This is one take. No key, no network needed after
the packages, no database."

```bash
scripts/verify.sh --quick
```

About 30 seconds. Point out each gate as it scrolls: G0 privacy (nothing
secret tracked, gitleaks over the history), G1 (every figure in the docs
checked against its record), the server's 216 unit tests, G4 (five evals
replayed from recorded Gemini answers and embeddings). It ends `PASSED: G0, G1, G3
(server only), G4`.

```bash
cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json
```

> These are 27 guesses an impostor could make from the public listing.
> Look at the table: 0 of 24 guesses that shouldn't pass are graded
> consistent. The first time I ran this, 2 got through, both writing
> questions: "there's an engraving on the back" said nothing about what
> the engraving says. I found that by trying to break it, tightened the
> writing rubric, reran it live and re-recorded. The first run's result
> is still in the repo, next to this one.

```bash
dart run bin/eval_claims.dart --replay eval/recordings/claims.json
```

> Now whole claims. For each item there's a near-identical twin: same
> kind, colour and brand, a different sticker or dent. Here each owner
> claims the twin, as if their own was never handed in. Under the old
> rule, 5 of 10 passed: the brand is shared, and one vague answer fits
> both. Now an answer that contradicts the record fails, and it's 1 of 10,
> a laptop only a possession check can settle. The cost is on screen too:
> owners who misremember a detail now go to staff instead of passing.

```bash
sed 's/a sticker on the top flap/a sticker on the top flap!/' test/fixtures/grade_cases.json > /tmp/changed_cases.json
dart run bin/eval_grade.dart --replay eval/recordings/grade.json /tmp/changed_cases.json
```

> One character changed in one case. The replay refuses: "not recorded".
> If a prompt, a rubric or a model changes, the recorded answers no longer
> apply, and it fails instead of passing on old answers.

```bash
cd .. && tail -n 4 RUN_LOG.md
```

> Every run, including that failure, is logged automatically.

## 4. Why you can believe it, and what it can't know (3:40–4:40)

On screen: README "Why you can believe it", then docs/HONEST_RUN.md
section 5.

> The grader got 27 of 27 labelled cases, with no false accepts and no
> false rejects. Search kept the owner's item in 168 of 168 reports and
> ranked it in the top three in 166, and that's counted apart from wrong
> leads and mistaken releases, because a lead isn't proof. Every one of
> those figures is a saved run that this repository replays, and gate G1
> failed when I planted a wrong one. What it can't know: whether
> the person at the desk is the owner. A lucky guess about a common thing,
> like "a phone charger", is a right answer. That's why one question is
> never enough, and why a person signs.

## 5. Close (4:40–5:00)

> The decisions behind each rule are in docs/DECISIONS.md, and the rules
> for AI agents working on this code are in AGENTS.md. Thanks for
> watching.
