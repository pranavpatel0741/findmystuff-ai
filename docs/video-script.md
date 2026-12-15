# Video script: FindMyStuff AI (5 minutes 48 seconds)

This is the explainer video as submitted, `final.mp4`, 1920×1080. The
brief asks for 3–6 minutes, including an uncut segment of a live terminal
run. Part 4 is that segment.

## How it was made

- **Slides.** Rendered from the hosted-demo screenshots in
  [`docs/screenshots/azure-2026-12-14/`](screenshots/azure-2026-12-14/). They
  were taken on Azure on 14 December 2026, with a desk and two students
  signed in on three screens. Each slide below names its screenshots by
  number.
- **Voice.** The narration is **generated, not the author's voice**: the
  Kokoro text-to-speech model, voice `am_onyx` at speed 0.95, run locally
  with the audio script of the course's Brutalist explainer pipeline. The
  words are the ones below.
- **The terminal segment.** The six commands ran for real, on `main` at
  `ab824a5`, the commit the hosted demo was serving. The working copy also
  held changes not yet committed, so the rows below say
  `ab824a5 + uncommitted`; they include the Xcode files that
  `flutter pub get` rewrites on a Mac. [VHS](https://github.com/charmbracelet/vhs)
  typed the commands from [`terminal-take.tape`](terminal-take.tape) and
  recorded the terminal in one continuous take. The tape is committed as
  it ran, so its comments still name the author's local `submission/`
  folder, which isn't in the repository. The take was rehearsed before it
  was recorded (RUN_LOG, 04:03 and 04:17). Nothing was cut or sped up. The
  narration was laid over it afterwards, and the last frame is held for
  1.5 seconds. Each run's row is in [`RUN_LOG.md`](../RUN_LOG.md):
  - `scripts/verify.sh --quick` at 2026-12-15T04:21:47Z;
  - the hosted check at 04:22:24Z;
  - the impostor replay at 04:22:41Z;
  - the claims replay at 04:22:54Z;
  - the refused replay at 04:23:14Z.

| From | To | Part |
|---|---|---|
| 0:00 | 2:52 | Slides 1–16: the problem, one claim on three screens, the agents, the cost |
| 2:52 | 2:57 | The "uncut terminal run" title card |
| 2:57 | 4:40 | The terminal segment, uncut |
| 4:40 | 5:48 | Slides 17–20: why you can believe it, the break attempt, what it can't know, the close |

## 1. The problem

**0:00, slide 1** (01, home). *FindMyStuff AI: lost and found you can check.*

> This is FindMyStuff AI, a lost and found you can check, running live on
> Azure, with a desk and two students on three screens.

**0:08, slide 2** (02, the desks). *Anyone can say "that's mine".*

> A campus has several lost-and-found desks, and anyone can walk up and say
> that's mine. Post a sharp photo of every item and you've published the
> proof of ownership. Judge by eye, and nothing records why an item went to
> whoever asked.

## 2. One claim, three screens

The Marino Center desk on one screen, the student Priya on another.

**0:22, slide 3** (06 and 44). *A desk logs a found item.*

> The Marino desk photographs what's handed in. Gemini reads the brand, the
> writing and the marks into sealed details only staff can see, and a second
> model checks every one of them against the photos.

**0:34, slide 4** (23 and 24). *Priya reports her watch.*

> Priya describes her watch once, in her own words. Every desk on campus is
> searched straight away, and anything handed in later is checked against
> her report too.

**0:44, slide 5** (25 and 26). *Blurred photos, newest first.*

> She sees blurred photos, newest first, with no scores and no ranking, so
> nobody can work out what makes an item match. Her watch is one of three
> on the list.

**0:54, slide 6** (27). *The desk sees who may own it.*

> On the desk's side, item two lists every open report that might be for
> it: Priya's, and one from earlier.

**1:01, slide 7** (29 and 28). *Three questions, one try.*

> To claim it she answers three questions, picked by code from fixed
> templates, each tied to one sealed detail. She answers from memory, and
> she gets one try.

**1:11, slide 8** (32). *Her words against the record.*

> The desk sees her report beside the record, field by field. Five are the
> same; one is for staff to check on the item. It isn't a decision.

**1:20, slide 9** (33 and 34). *Gemini grades each answer alone.*

> Gemini grades each answer on its own, against one sealed detail, and may
> only say consistent, inconsistent or unclear. Three of three come back
> consistent. Two are needed, and none may contradict the record.

**1:32, slide 10** (35 and 36). *A person decides.*

> Only a person at the desk releases an item, and a weak claim needs a
> written reason before they can. No model output ever hands an item over.

**1:42, slide 11** (37 and 38). *Priya collects it.*

> Priya follows the claim step by step on her own screen, and when it's
> approved she gets a pickup code to show at the desk with her student ID.

**1:50, slide 12** (21 and 19). *Today counts what needs action.*

> The inbox keeps every notice that was sent. Today counts only what the
> desk still has to do, and it counts again the moment the desk acts.

## 3. The agents, and what they cost

**1:59, slide 13** (40 and 41). *Eight agents, one job each.*

> Behind this are eight agents, each with one job. Four use Gemini and four
> are plain rules in code. Each carries a list of things it must never do,
> and every result records the model, prompt and skill that made it.

**2:12, slide 14** (42). *Code asks; the model only grades.*

> A model never writes the questions; code does, from fixed templates. The
> grader can only answer consistent, inconsistent or unclear. No score, no
> summary, no decision.

**2:23, slide 15** (43 and 39). *Assistants for staff and students.*

> Staff can connect an assistant over MCP: eight tools, and not one of them
> can release an item. Students can let a campus agent search for them over
> A2A, while claiming stays inside the app. Both were checked end to end on
> Azure.

The end-to-end check's report is
[`reports/e2e-2026-12-14T16-13-38Z.md`](../reports/e2e-2026-12-14T16-13-38Z.md).

**2:38, slide 16.** *Per call: token counts × list prices.* On screen:
$0.0026 to read an item from 3 photos, $0.005 to $0.011 to check those
details, and $0.00022 to grade one answer. They are token counts printed by
runs in November 2026, which weren't saved, times Google's list prices: the
README's "Gemini, a call" table, labelled local evidence × external source in
the attestation.

> Reading an item from three photos is about a quarter of a cent, and
> grading one answer is two hundredths, so a three question challenge costs
> under a tenth of a cent.

On 15 December this slide was changed in the finished video. Its title said
"Measured, not estimated", and it opened with that sentence spoken. Neither
was true of figures that weren't saved, so the title was replaced and the
sentence muted (157.7 to 160.0 s). Nothing else moved: the video is still
5:48, and every time in this script is unchanged.

## 4. The uncut terminal run

**2:52, title card.**

> One take. No key, no database, and no network except the hosted check.

**2:57, the terminal.** These are the commands as typed. Narration starts
the given number of seconds after the segment begins.

```bash
scripts/verify.sh --quick
```

At 4.5 s:

> Gate zero: nothing secret in the code or its history. Gate one: every
> figure in the docs checked against its record. Then two hundred and
> seventeen unit tests, and five evals replayed from recorded Gemini
> answers.

At 19.5 s:

> That is the whole chain: privacy, figures, server tests, evals. Any one of
> them can fail and stop the run, and whatever happens is written to the
> run log.

At 33.2 s, once it ends `PASSED: G0, G1, G3 (server only), G4`:

> Gate zero through four, passed, with no API key in the environment. Next,
> the live site.

```bash
scripts/check_hosted.sh https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io --commit "$(git rev-parse HEAD)"
```

At 39.6 s:

> That's the live site, running this exact commit. Sign-up is closed, and
> every sealed endpoint refuses a missing or forged sign-in.

```bash
cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json
```

At 52.2 s:

> Twenty-seven guesses an impostor could make from the public listing. Zero
> of the twenty-four wrong ones are graded consistent. The first run let two
> through.

```bash
dart run bin/eval_claims.dart --replay eval/recordings/claims.json
```

At 66.3 s:

> Now whole claims, against a near-identical twin. Under the old rule, five
> of ten twins passed. Now it's one of ten, a laptop that only a possession
> check can settle.

At 78.5 s:

> The cost of that is on screen too. Owners who misremember one detail now
> go to a person instead of passing.

```bash
sed 's/a sticker on the top flap/a sticker on the top flap!/' test/fixtures/grade_cases.json > /tmp/changed_cases.json
dart run bin/eval_grade.dart --replay eval/recordings/grade.json /tmp/changed_cases.json
```

At 88.3 s, as it ends `REPLAY FAILED: not recorded`:

> One character changed in one case, and the replay refuses. Change a
> prompt or a model and it fails, instead of passing on old answers.

```bash
cd .. && tail -n 4 RUN_LOG.md
```

At 97.2 s:

> And every run, that failure included, is logged automatically.

## 5. Why you can believe it, and what it can't know

**4:40, slide 17.** *Every figure here is a saved run.* The last bullet: G1
fails if a figure next to a saved result is wrong.

> The grader got 27 of 27 labelled cases, with no false accepts and no
> false rejects. Search kept the owner's item in 168 of 168 reports and
> ranked it in the top three in 166, and that's counted apart from wrong
> leads and mistaken releases, because a lead isn't proof. Every one of
> those figures is a saved run that this repository replays, and gate G1
> failed when I planted a wrong one.

**5:05, slide 18.** *Trying to break it: the first run let two through.*

> I tried to break it myself. The first run let two impostor guesses
> through, both about writing: there's an engraving on the back says nothing
> about what it says. I tightened the rubric, re-ran it live, and now none
> of the twenty-four pass.

The first run is
[`grade-2026-12-10T21-52-50-756929Z.json`](../lost_and_found_server/eval/results/grade-2026-12-10T21-52-50-756929Z.json)
(cases 21 and 24 graded consistent). The run after the fix is
[`grade-2026-12-10T22-16-52-866722Z.json`](../lost_and_found_server/eval/results/grade-2026-12-10T22-16-52-866722Z.json)
(0 of 24).

On 15 December, slides 17 and 18 were changed in the finished video, as
slide 16 was. Slide 17's title said "Every figure is a saved run" and its
last bullet "Gate G1 fails if any figure in the docs is wrong"; G1 checks
the figures next to a saved result, not every figure. Slide 18's label said
"I broke it myself". The narration wasn't changed: its "I tried to break
it myself", "I tightened the rubric" and "when I planted a wrong one" speak
for the student in a generated voice, but Claude found and measured those
problems, and made the fixes, at the student's request
([CONTRIBUTIONS.md](../CONTRIBUTIONS.md)). Nothing moved: still 5:48.

**5:18, slide 19.** *What it can't know: whether the person is the owner.*

> What it can't know is whether the person at the desk is really the owner.
> A lucky guess about a common thing, like a phone charger, is still a right
> answer. That's why one question is never enough, why two must agree, and
> why a person signs every release.

**5:33, slide 20.** *The repository and the live demo.*

> The decisions behind each rule are in DECISIONS dot em dee, and the rules
> for AI agents working on this code are in AGENTS dot em dee. The
> repository and the live demo are on screen. Thanks for watching.

## Recording it again

To make a new take, check out the commit the hosted demo is serving, then
run:

```bash
vhs docs/terminal-take.tape
```

It needs [VHS](https://github.com/charmbracelet/vhs), `dart` and
`gitleaks`, and it writes `submission/video/out/terminal-take.mp4`. To
record by hand instead, run the same six commands, in the same order, in a
terminal with a large font.
