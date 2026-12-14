# Video script: FindMyStuff AI (about 5 minutes 40 seconds)

The brief asks for 3–6 minutes with an uncut live terminal run. Part 4 is
that run: one take, no edits, at a readable font size (about 18 pt) in a
terminal at the repository root. Parts 1–3 and 5 are slides made from the
screenshots of the hosted demo in
[`docs/screenshots/azure-2026-12-14/`](screenshots/azure-2026-12-14/), taken
on 14 December 2026 on Azure with a desk and two students signed in on
three screens. Each slide below names its screenshots by number; read the
narration over it, or show the same steps live on the hosted demo instead.

Before recording: fetch the packages once (README, "Tests and evals"),
switch to `main` and pull, close anything showing keys or personal files,
and clear the terminal.

## 1. The problem (0:00–0:30)

**Slide 1** (01, home). *FindMyStuff AI: lost and found you can check.*

> This is FindMyStuff AI, running live on Azure.

**Slide 2** (02, the desks). *Anyone can say "that's mine".*

> A campus has several lost-and-found desks, and anyone can walk up and
> say "that's mine." Post a sharp photo of every item and you've published
> the proof of ownership. Judge by eye and nothing records why an item went
> to whoever asked.

## 2. One claim, three screens (0:30–2:10)

The Marino Center desk on one screen, the student Priya on another.

**Slide 3** (06 and 44). *A desk logs a found item.*

> The Marino desk photographs what's handed in. Gemini reads the brand,
> the writing and the marks into sealed details only staff see, and a
> second model checks each one against the photos.

**Slide 4** (23 and 24). *Priya reports her watch.*

> Priya describes her watch once, in her own words. Every desk is
> searched now, and new items are checked against it later.

**Slide 5** (25 and 26). *Blurred photos, newest first.*

> She sees blurred photos, newest first, with no scores, so nobody can
> work out what makes an item match. The watch is one of three.

**Slide 6** (27). *The desk sees who may own it.*

> On the desk's side, the item lists every open report that may be for
> it: Priya's, and one from earlier.

**Slide 7** (29 and 28). *Three questions, one try.*

> To claim it, she answers three questions that code picks from fixed
> templates, each tied to one sealed detail. One try.

**Slide 8** (32). *Her words against the record.*

> The desk sees her report against the record, field by field. Five are
> the same; one is for staff to check on the item.

**Slide 9** (33 and 34). *Gemini grades each answer alone.*

> Gemini grades each answer against one sealed detail: consistent,
> inconsistent or unclear. Three of three are consistent. Two are needed,
> and none may contradict the record.

**Slide 10** (35 and 36). *A person decides.*

> Only a person releases it, and a weak claim needs a written reason. No
> model output ever hands an item over.

**Slide 11** (37 and 38). *Priya collects it.*

> Priya follows it step by step and gets a pickup code to show with her
> student ID.

**Slide 12** (21 and 19). *Today counts what needs action.*

> The inbox keeps every notice. Today counts only what the desk has to
> do, and counts again as soon as the desk acts.

## 3. The agents (2:10–2:50)

**Slide 13** (40 and 41). *Eight agents, one job each.*

> Behind this are eight agents. Four use Gemini and four are rules in
> code. Each has a list of things it must never do, and every result
> records the model, prompt and skill that made it.

**Slide 14** (42). *Code asks; the model only grades.*

> A model never writes the questions. The grader can only say consistent,
> inconsistent or unclear: no score, no summary, no decision.

**Slide 15** (43 and 39). *Assistants for staff and students.*

> Staff can connect an assistant over MCP: eight tools, and none can
> release an item. Students can let a campus agent search for them over
> A2A, and claiming stays in the app. Both were checked end to end on
> Azure.

The end-to-end check's report is
[`reports/e2e-2026-12-14T16-13-38Z.md`](../reports/e2e-2026-12-14T16-13-38Z.md).

## 4. The uncut terminal run (2:50–4:50)

Say before starting: "This is one take. No key, no database, and no
network except for the hosted check."

```bash
scripts/verify.sh --quick
```

About 30 seconds. Point out each gate as it scrolls: G0 privacy (nothing
secret tracked, gitleaks over the history), G1 (every figure in the docs
checked against its record), the server's 217 unit tests, G4 (five evals
replayed from recorded Gemini answers and embeddings). It ends `PASSED: G0, G1, G3
(server only), G4`.

```bash
scripts/check_hosted.sh https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io --commit "$(git rev-parse HEAD)"
```

About 5 seconds.

> That's the live site. It is running this exact commit, its sign-up is
> closed, and every sealed endpoint refuses a request with no sign-in or
> a forged token. Every merge to main releases it, and in the three
> releases I watched, not one request failed.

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

## 5. Why you can believe it, and what it can't know (4:50–5:30)

**Slide 16.** *Why you can believe it.*

> The grader got 27 of 27 labelled cases, with no false accepts and no
> false rejects. Search kept the owner's item in 168 of 168 reports and
> ranked it in the top three in 166, and that's counted apart from wrong
> leads and mistaken releases, because a lead isn't proof. Every one of
> those figures is a saved run that this repository replays, and gate G1
> failed when I planted a wrong one.

**Slide 17.** *What it can't know.*

> What it can't know: whether the person at the desk is the owner. A
> lucky guess about a common thing, like "a phone charger", is a right
> answer. That's why one question is never enough, and why a person signs.

## 6. Close (5:30–5:40)

**Slide 18.** *The repository and the live demo.*

> The decisions behind each rule are in docs/DECISIONS.md, and the rules
> for AI agents working on this code are in AGENTS.md. Thanks for
> watching.
