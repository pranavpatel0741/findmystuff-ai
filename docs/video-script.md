# Video script: FindMyStuff AI

The submitted video is **"Who Gets the Watch?"**, 5 minutes 54 seconds,
1920×1080 at 30 frames a second, with English subtitles. It is in the
repository: [docs/video/FindMyStuff-AI-Who-Gets-the-Watch.mp4](video/FindMyStuff-AI-Who-Gets-the-Watch.mp4)
(46.5 MB; SHA-256 `83f1b17ee0c80f29b3e6415072e9af82505b043e5d6e9a26f5e2b63bb1efb01f`).
It plays in the browser, with captions, at
https://pranavpatel0741.github.io/findmystuff-ai/video/ (GitHub Pages,
from [video/index.html](video/index.html); the captions are
[video/captions.vtt](video/captions.vtt), the same words as the subtitle
track). The brief asks for 3–6 minutes, including an uncut segment of a
live terminal run; the segment from 2:26 to 4:09 is that run.

Two earlier versions are described below it: the 5-minute-28 version in
the developer's own voice (16 December), and the first video (15 December).

## "Who Gets the Watch?" (16 December 2026)

### How it was made

- **Made with AI tools** on 16 December 2026, after the 5-minute-28
  version. The file's own description reads: "Hosted app captures and
  walkthrough reenactments. AI narration around the original terminal
  recording and audio."
- **Pictures.** Screen captures of the hosted demo on Azure: the steel
  watch (item #2 at the Marino Center desk, in the developer's own photos),
  Priya's report, answers, claim and pickup code, all on the demo's test
  accounts ([DEMO-ACCOUNTS.md](DEMO-ACCOUNTS.md)). The claim that fails is
  claim #15 from the local demo of 10 December
  ([walkthrough, section 5](walkthrough/README.md#5-a-claim-that-fails-and-the-desk-says-no)),
  labelled "local demo" on screen. The charts are drawn from the saved
  results listed under [Its figures](#its-figures-checked-against-the-records).
- **Voice.** A generated voice, except in the terminal segment, which
  keeps the developer's own voice from the 5-minute-28 version: there the
  two soundtracks match (correlation 0.92 between their loudness over time).
- **The terminal segment.** The same uncut take as the 5-minute-28
  version, 1 minute 43 seconds: its frames match that video's (47 to 51 dB
  PSNR, the same footage encoded again). How it was recorded, and the
  RUN_LOG rows of its six commands, are under
  [The terminal segment](#how-it-was-made-1) of that version.

### Timeline

| From | To | Part |
|---|---|---|
| 0:00 | 0:26 | The problem: one watch, two students, and why a clear photo gives the answer away |
| 0:26 | 1:25 | One watch on the hosted demo: the desk logs it, Gemini reads it and a second pass checks it, Priya finds it blurred, answers three questions, and collects it with a code |
| 1:25 | 1:41 | A claim that fails (local demo, claim #15) |
| 1:41 | 2:11 | How it is built: the Flutter app, the API on Azure, the eight agents |
| 2:11 | 2:26 | How it is checked: saved model answers, replayed |
| 2:26 | 4:09 | The terminal segment, uncut |
| 4:09 | 5:22 | What the saved runs show |
| 5:22 | 5:33 | What it costs |
| 5:33 | 5:54 | One lesson ("there's an engraving" no longer counts), one limitation (a perfect answer can be a lucky guess), the close |

### The narration

The words below are the video's subtitle track.

**0:00 · The problem.** It's closing time at the campus gym. Someone finds a silver watch by the sinks. Two students have reported a silver watch missing. Same building. Same metal band. Who gets the watch? The answer is hiding on the clasp. Post a clear photo, and you've just given it away. That's the problem FindMyStuff AI solves. Students search every campus desk at once, without seeing the details that prove ownership.

**0:26 · One watch, on the hosted demo.** At the Marino Center, staff open the inventory. Here's item number two. The desk took three photos, including the back of the watch. Gemini reads the dial and the engraving. A second pass checks the photos again. Six details are confirmed, including the word AlphaTauri. Now switch to Priya's side. She reports a silver Casio with a metal strap, lost in the locker room. One report searches by meaning, not just exact words. Priya recognizes the blurred watch and taps “This is mine.” That opens three questions, picked from fixed templates. Priya gets one try. What's engraved on the clasp? She remembers the AlphaTauri logo. Notice how specific that is. The public photo never showed it. Staff can compare every answer with the sealed record. Two answers have to agree, and none can contradict it. Priya gets all three. Only staff can approve the release. Priya gets a one-time pickup code to show with her student ID at the right desk.

**1:25 · A claim that fails, from the local demo.** Here's a different claim from the local demo. A student remembers a carabiner and a Hydro Flask logo. Both answers contradict the bottle on file. The desk rejects the claim with a reason. The student sees “Could not be verified.” No clues for a second guess.

**1:41 · How it is built: eight agents.** How does it work? The Flutter app talks to a Serverpod API on Azure. Only the server can reach the private photos, the database, and Gemini. There are eight agents. Four handle intake. One reads the photos, one checks the details, one creates search vectors, and one makes the blurred public copy. Four more handle matching and claims. They shortlist items, select questions, grade each answer, and optionally compare an old photo. None can authorize a handover.

**2:11 · How it is checked: record, then replay.** So how do we test it? Save the model responses, then replay the exact inputs. Change even one character and the replay should refuse. Here's the original terminal recording, in one continuous take. Watch for that deliberate failure at the end.

**2:26 · The terminal segment, uncut, in the developer's own voice.** This one script runs every check, in order. Gate zero: nothing secret in the code or its history. Gate one: every figure in the main docs that cites a saved result must match it. Then 217 unit tests, and five evaluations replayed from saved Gemini answers. If any step fails, the run stops, and the result goes in the run log. All passed, with no API key. Next, the live site. The live site is running this exact code. Sign-up is closed, and the private endpoints it checks refuse a missing or forged sign-in. 27 guesses an impostor could make from the public listing. None of the 24 wrong ones passes. The first version let two through, so the grading rules were tightened. Now whole claims, against a near-identical twin. Under the old rule, five of ten twins passed. Now it's one of ten. The cost is on screen too: an owner who misremembers one detail now goes to a person instead of passing. One character changed in one test, and the replay refuses. It can't pass on old answers. And every run, that failure included, is logged.

**4:09 · What the saved runs show.** Start with search. In 168 test reports, the right item appeared every time. It ranked in the top three in 166, and first in 119. Now remove the right item. A lookalike still appeared every time. That's why finding a match can never be enough to release it. On eighteen stored items, photo search ranked all eighteen first. But sixteen photo pairs came from the same videos. An independent comparison is still missing. Photo intake was the weak point. None of seven everyday items yielded three distinctive details. A second check caught an invented dent, and confirmed 22 of 23 correct details. The grader got all 27 labeled cases right. None of six attempts to manipulate it worked. Tightening the writing rule brought false accepts on wrong guesses from two to zero. On whole claims, all ten owners passed. Requiring no contradictions cut lookalike passes from five to one. But all ten owners who misremembered one detail now needed human review. The later full test run passed 1,582 tests across the server, app, and adapters. That's broader than the quick check in the recording.

**5:22 · What it costs.** At the project's recorded prices, processing a thousand found items costs about eight to fourteen dollars. Grading a thousand three-answer claims costs about seventy cents.

**5:33 · One lesson, one limitation, the close.** The most useful lesson came from a wrong answer. “There's an engraving” used to count. Now the claimant has to say what it reads. Even a perfect answer can be a lucky guess. The system can check what Priya remembers. Only a person can decide to hand her the watch. FindMyStuff AI. Keep the proof private, and the decision human.

### Its figures, checked against the records

| In the video | The record |
|---|---|
| 217 unit tests | [reports/verify-2026-12-15T04-21-47Z.md](../reports/verify-2026-12-15T04-21-47Z.md): `+217: All tests passed!` |
| 27 impostor guesses: none of the 24 wrong ones passes; the first version let two through | [after the fix](../lost_and_found_server/eval/results/grade-2026-12-10T22-16-52-866722Z.json), [the first run](../lost_and_found_server/eval/results/grade-2026-12-10T21-52-50-756929Z.json) |
| Twins: five of ten passed under the old rule, one of ten now; all ten owners pass; an owner who misremembers one detail goes to a person | [claims result](../lost_and_found_server/eval/results/claims-2026-12-10T22-50-07-600313Z.json) |
| 168 reports: the right item every time, top three in 166, first in 119; with it removed, a lookalike every time, first in 135; 3.3 of 41 items shown per report | [match result](../lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json) |
| "2.5 wrong leads per search" (on screen) | The same match result gives 2.55 on average, about 2.6: the video rounds down |
| Photo search put all 18 stored items first; 16 of the pairs came from the same videos | [photo comparison](../lost_and_found_server/eval/results/photo-match-2026-12-10T23-33-55-895405Z.json), [HONEST_RUN §8](HONEST_RUN.md#8-found-and-fixed-other-kinds-crowded-out-the-kind-the-owner-named) |
| None of seven everyday items gave three distinctive details; a second check caught an invented dent and confirmed 22 of 23 correct details | The technical write-up's [Metrics](TECHNICAL.md#metrics) (the photos are local evidence) |
| 27 labelled cases right; none of six manipulation attempts worked | [grade result](../lost_and_found_server/eval/results/grade-2026-12-10T22-15-51-028687Z.json) |
| 1,582 tests in the later full run | [reports/verify-2026-12-16T05-30-56Z.md](../reports/verify-2026-12-16T05-30-56Z.md): 1,211 server, 342 app, 29 adapters |
| $8 to $14 per 1,000 found items; about 70 cents per 1,000 claims | The technical write-up's [Cost](TECHNICAL.md#cost-of-running-it) |

## The 5-minute-28 version (16 December 2026)

This version, also made on 16 December, is the one before "Who Gets the
Watch?": the same story told over slides, in the developer's own voice.
Its terminal segment is the one the submitted video keeps.

### How it was made

- **The story.** Written on 16 December 2026 for someone who has never
  seen the app. It follows one watch from hand-in to pickup, shows a
  claim that fails, says how the system is built and checked, then
  runs the checks live, uncut, and ends with one lesson and one limit. It
  replaced the first video of 15 December, described at the end.
- **Slides.** Rendered from the hosted-demo screenshots in
  [`docs/screenshots/azure-2026-12-14/`](screenshots/azure-2026-12-14/),
  taken on Azure on 14 December 2026 with a desk and two students signed
  in on three screens. "Someone else tries" uses two screenshots from the
  local demo of 10 December, in [`docs/walkthrough/`](walkthrough/README.md#5-a-claim-that-fails-and-the-desk-says-no).
  Each slide below names its screenshots by number.
- **Voice.** The narration is **the developer's own voice**, read from the
  words below. The slides and the terminal take are timed to it.
- **The terminal segment.** The six commands ran for real, on `main` at
  `ab824a5`, the commit the hosted demo was serving then. The working
  copy also held changes not yet committed, so the rows below say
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
| 0:00 | 2:43 | Slides 1–12: the problem, the idea, one watch from hand-in to pickup, a claim that fails, the agents, how it is checked |
| 2:43 | 2:47 | The "live and uncut" card |
| 2:47 | 4:30 | The terminal segment, uncut |
| 4:30 | 5:28 | Slides 13–16: what the saved runs show, what I learned, what it can't know, the close |

### 1. The problem and the idea

**0:00, slide 1** (01 and 02). *A lost and found that checks who the owner is.*

> This is FindMyStuff AI, a lost and found that checks who an item really
> belongs to. Priya loses her watch at the campus gym, and has no idea
> which desk has it.

**0:12.9, slide 2**. *Anyone can say “that’s mine”.*

> The hard part: anyone can say that's mine. Two students describe the
> same grey laptop. If the desk posted a clear photo, the wrong one can
> copy every detail. If staff judge by eye, nobody can say why it went to
> them.

The example is the case study's ([the problem](portfolio/case-study.md#the-problem)).

**0:28.7, slide 3**. *Keep the proof sealed.*

> So, the idea: everyone sees only a blurred photo. Details that prove
> ownership, like an engraving, are sealed, and only staff see them. A
> claimant answers questions about them, AI grades the answers, and a
> person decides.

### 2. One watch, end to end

The Marino Center desk on one screen, the student Priya on another.

**0:45.0, slide 4** (44). *Gemini reads the watch.*

> Let's follow the watch. The gym desk photographs it, and Gemini,
> Google's AI, reads a Casio Edifice with AlphaTauri engraved on the
> clasp. A second check confirms each detail against the photos. Then
> they're sealed.

The record is item #2's "What the AI read": "EDIFICE CASIO" on the dial, "ALPHATAURI" on the clasp, each confirmed by the check.

**1:00.9, slide 5** (24 and 26). *Blurred photos, no scores.*

> Priya describes it in her own words, and every desk is searched. She
> sees blurred photos with no scores, so nobody learns what makes a match,
> and taps, this is mine.

**1:13.2, slide 6** (27). *Saying it’s yours isn’t enough.*

> At the desk, two students' reports might be for this watch. Saying it's
> yours isn't enough.

Two open reports may be for item #2: Priya's (report #10) and an earlier one from another demo student.

**1:20.8, slide 7** (29 and 28). *Three questions, one try.*

> She answers three questions, each about one sealed detail, like: is
> there any engraving, and what does it say? Code picks the questions, not
> AI, and she gets one try.

**1:33.1, slide 8** (33 and 34). *Consistent, inconsistent or unclear.*

> Gemini grades each answer against its detail: consistent, inconsistent,
> or unclear. Priya gets three of three. Two are needed, and none may
> contradict the record.

**1:45.9, slide 9** (35 and 38). *Only staff release an item.*

> But AI never hands anything over. Only a person at the desk can, and
> weak evidence needs a written reason. Priya gets a pickup code to show
> with her student ID.

### 3. When it isn't yours, and how it is built

**1:58.4, slide 10** (28 and 29, from the local demo). *Someone else tries.*

> And if it isn't yours? On my local test setup, a student with a similar
> bottle answers honestly, about their own. Both answers are inconsistent,
> the desk says no with a reason, and they only see, could not be
> verified.

Recorded on the local demo on 10 December, item #7 and claim #15: both answers graded inconsistent by `gemini-3.1-flash-lite`, 2 of 2 needed, and the desk rejected it with a reason ([walkthrough, section 5](walkthrough/README.md#5-a-claim-that-fails-and-the-desk-says-no)).

**2:14.2, slide 11** (40 and 41). *Eight agents, one job each.*

> Under the hood are eight agents, each with one job. Four use Gemini, to
> read photos, check details, search and grade. Four are rules in code.
> None can release an item.

On screen, not spoken: grading a whole claim costs under a tenth of a cent (the "Gemini, a call" table, now in [docs/TECHNICAL.md](TECHNICAL.md#gemini-a-call): token counts × Google's list prices).

**2:27.0, slide 12**. *Saved answers, replayed.*

> How do you know it works? Every answer Gemini gave in the tests is
> saved, so anyone can replay them without an API key and get the same
> result. Change one character, and the replay refuses. Here it is, live
> and uncut.

### 4. The uncut terminal run

**2:43, title card.**

> One take. No key, no database.

**2:47, the terminal.** These are the commands as typed. Narration starts
the given number of seconds after the segment begins.

```bash
scripts/verify.sh --quick
```

At 4.5 s:

> This one script runs every check, in order. Gate zero: nothing secret in
> the code or its history. Gate one: every figure in the main docs that
> cites a saved result must match it.

At 19.5 s:

> Then two hundred and seventeen unit tests, and five evaluations replayed
> from saved Gemini answers. If any step fails, the run stops, and the
> result goes in the run log.

At 33.2 s, once it ends `PASSED: G0, G1, G3 (server only), G4`:

> All passed, with no API key. Next, the live site.

```bash
scripts/check_hosted.sh https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io --commit "$(git rev-parse HEAD)"
```

At 39.6 s:

> The live site is running this exact code. Sign-up is closed, and the
> private endpoints it checks refuse a missing or forged sign-in.

```bash
cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json
```

At 52.2 s:

> Twenty-seven guesses an impostor could make from the public listing.
> None of the twenty-four wrong ones passes. The first version let two
> through, so the grading rules were tightened.

```bash
dart run bin/eval_claims.dart --replay eval/recordings/claims.json
```

At 66.3 s:

> Now whole claims, against a near-identical twin. Under the old rule,
> five of ten twins passed. Now it's one of ten.

At 78.5 s:

> The cost is on screen too: an owner who misremembers one detail now goes
> to a person instead of passing.

```bash
sed 's/a sticker on the top flap/a sticker on the top flap!/' test/fixtures/grade_cases.json > /tmp/changed_cases.json
dart run bin/eval_grade.dart --replay eval/recordings/grade.json /tmp/changed_cases.json
```

At 88.3 s, as it ends `REPLAY FAILED: not recorded`:

> One character changed in one test, and the replay refuses. It can't pass
> on old answers.

```bash
cd .. && tail -n 4 RUN_LOG.md
```

At 97.2 s:

> And every run, that failure included, is logged.

### 5. What the runs show, what I learned, what it can't know

**4:30.4, slide 13**. *Tested, and the numbers kept.*

> The saved runs show: the grader got all 27 test answers right, and none
> of the 24 wrong impostor guesses passed. Search showed the owner's item
> in all 168 reports. But for near-identical twins, one claim in ten
> passes, so a person decides.

The saved runs: grading [grade-2026-12-10T22-15-51…](../lost_and_found_server/eval/results/grade-2026-12-10T22-15-51-028687Z.json); impostor guesses [grade-2026-12-10T22-16-52…](../lost_and_found_server/eval/results/grade-2026-12-10T22-16-52-866722Z.json); search [match-2026-12-10T23-33-01…](../lost_and_found_server/eval/results/match-2026-12-10T23-33-01-890807Z.json); twin claims [claims-2026-12-10T22-50-07…](../lost_and_found_server/eval/results/claims-2026-12-10T22-50-07-600313Z.json). All four are replayed by gate G4.

**4:49.7, slide 14**. *My own machine isn’t the test.*

> What I learned: my own machine isn't the test. The app is meant to start
> without a Gemini key. On my Mac, which has one, it always did. A fresh
> copy, without one, stopped after one second. Now it's fixed, and starts
> in seventy-six seconds.

From the 15 December entry in [FRICTIONAL.md](../FRICTIONAL.md) and [VERIFICATION.md](../VERIFICATION.md): `deploy/local/up.sh` on `56952bf` exited after 1 second on a fresh clone with no passwords file; fixed in `0b0f703`, a second fresh clone started in 76 s and the demo check passed, 17 ok, 0 failed ([report](../reports/demo-2026-12-15T05-18-09Z.md)).

**5:05.7, slide 15**. *Whether the person is the owner.*

> What it can't know: whether the person is really the owner. A lucky
> guess about something common, like a phone charger, is still right. So
> one answer is never enough, and a person signs every release.

**5:19.2, slide 16** (01). *FindMyStuff AI.*

> The code, the tests, and the reason for every rule are in the repository
> on screen. Thanks for watching.

## The first video (15 December)

The first submitted video, 5 minutes 48 seconds, used the same terminal
take with a **generated voice** (the Kokoro text-to-speech model, voice
`am_onyx` at speed 0.95, run locally) over 20 slides that walked through
the hosted demo screen by screen. On 15 December three of its slides were
corrected in place: slide 16's title said "Measured, not estimated" for
cost figures that weren't saved, slide 17 said every figure was a saved
run, and slide 18 was labelled "I broke it myself", though Claude found
and measured those problems at the student's request. On 16 December it
was replaced by the 5-minute-28 version above: a story rewritten for a
first-time viewer, in the developer's own voice. The terminal take is the
same in all three.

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
