# Walkthrough: from a found bottle to a signed hand-over

One item, start to finish, on the running app: a desk logs a water bottle
someone handed in, the AI reads it, the owner reports it lost and finds it,
proves it's theirs, and collects it with a pickup code. Then the other side:
a student who lost a bottle like it claims the wrong one, fails the
questions, and the desk says no ([section 5](#5-a-claim-that-fails-and-the-desk-says-no)).

Recorded on 3 December 2026 on the local Docker demo
(`deploy/local/up.sh`): the same images, code and Gemini models as the hosted
demo. The bottle is a real one, photographed for this project. Desk staff
use a tablet held sideways; the owner uses a phone.

![The landing page](01-landing.jpg)

Each step says who does the work:
- **AI**: a Gemini model reads, compares or grades;
- **Rule**: plain code decides;
- **Person**: a human decides.

Claude drove the app in both roles, as the desk and as the owner, and
took the screenshots; "Person" marks the steps where the app waits for a
human's decision.

```mermaid
flowchart LR
  A[Desk logs 3 photos] --> B[intake-vision<br/>AI reads them]
  B --> C[intake-check<br/>AI re-reads blind]
  C --> D[blur-view<br/>Rule: public photo]
  D --> E[Listed]
  F[Owner reports a loss] --> G[embed + match<br/>AI + Rule]
  E --> G
  G --> H[This is mine:<br/>3 template questions]
  H --> I[grade<br/>AI, one label per answer]
  I --> J[Desk signs the release<br/>Person]
  J --> K[Pickup code at the counter<br/>Person]
```

[1. The desk logs the item](#1-the-desk-logs-the-item) ·
[2. The owner searches](#2-the-owner-searches) ·
[3. Proving it's theirs](#3-proving-its-theirs) ·
[4. Release and hand-over](#4-release-and-hand-over) ·
[5. A claim that fails](#5-a-claim-that-fails-and-the-desk-says-no) ·
[What's different](#whats-different) ·
[Demo script](#demo-script-for-class)

## 1. The desk logs the item

### Sign in as desk staff
![The desk's sign-in](02-desk-sign-in.jpg)

The demo makes accounts ahead of time: no sign-up, no email.

### The desk's home
![Today at the Marino Center desk](03-desk-today.jpg)

Everything waiting for this desk: details the AI couldn't confirm, claims
to decide, items ready for pickup. The panel lists the three places AI
helps, and says plainly that the desk decides every release.

### Photograph it from a few sides
![Three photos of the bottle](04-log-photos.jpg)

**Person.** 3 to 5 photos: the desk doesn't type a description, the AI
writes it.

### Category, where it was found, what the finder said
![The rest of the form](05-log-details.jpg)

**Person.** One tap for the category. The finder's note ("still half full of
water") is seen only by staff and can become a question only the real owner
could answer.

### Logged; the AI works in the background
![Not listed yet goes from 1 to 2](06-logged-not-listed-yet.jpg)

The desk moves on. **AI** reads the photos (intake-vision), **AI** checks
each detail again (intake-check), and a **rule** makes the public photo
(blur-view). The item was listed about 20 seconds later.

### Listed, and already matched
![Inbox: item #30 is listed and may match 2 open reports](07-inbox-item-listed.jpg)

**Rule.** As soon as it's listed, the item is compared with every open loss
report. The desk hears it may match 2.

### What the AI read, and what it couldn't confirm
![Item #30: photos, intake check, possible reports](08-item-what-the-ai-read.jpg)

- The sharp photos are for staff at this desk only. Students see only the
  small blurred copy, with nothing personal.
- **AI (intake-check):** a second model looked again at every detail. It
  confirmed the paracord handle, but couldn't confirm a **dent** (which the
  first model made up: the bottle has none) or the word "RAYMYLO". Neither
  is asked about until a person decides.
- Two older reports by another student already look like this bottle.

### The desk clears the made-up detail
![The dent is removed from questions](09-desk-removes-the-made-up-dent.jpg)

**Person.** "Not there" removes the dent, and the record says who removed
it. Without this step, the real owner would be asked about a dent and fail.
Then "It's there" keeps RAYMYLO for questions.

![What the AI read, and the text stored for search](10-what-the-ai-read-and-stored.jpg)

Every AI result names its model, prompt and skill version
(`gemini-3.8-flash`, `intake-vision-general@2`). The text stored for search
is turned into numbers by gemini-embedding-2 and never leaves the server.

## 2. The owner searches

### The owner's home
![The student's home on a phone](11-student-home.jpg)

"Describe it once. We search every desk and keep watching for it."

### Report a loss in their own words
![The report form, brand marked not sure](12-student-reports-a-loss.jpg)

**Person.** Their own words, plus the details they remember, each marked
**Sure** or not. The owner wasn't sure of the brand, so a wrong guess there
lowers a match but never hides one.

### Results: blurred, newest first, no scores
![Results with the why explained](13-results-blurred-no-scores.jpg)

**AI + Rule.** The description and every item are compared by meaning
(gemini-embedding-2), and a rule keeps only the items that stand out from
the rest for this search. No scores are shown, so nobody can probe what
makes an item match.

![Only two of thirty items shown](14-results-only-two-of-thirty.jpg)

2 of the 30 items in the demo came back, both this bottle: the one logged
today and the same bottle logged during testing in November.

## 3. Proving it's theirs

### Three questions, from fixed templates
![Prove it's yours: three questions](15-prove-its-yours-questions.jpg)

**Rule.** The questions come from fixed templates, each about one detail in
the sealed record: what was inside (from the finder's note), the brand, and
what's attached. A model never writes a question. One try.

### Answers from memory
![The owner's answers](16-owner-answers-from-memory.jpg)

The answers go to the grader as quoted data, so nothing typed here can act
as an instruction to the AI.

### Sent to the desk
![Sent to Marino Center front desk](17-sent-to-the-desk.jpg)

The owner never learns which answers were right.

### The desk's queue
![Claims to decide](18-desk-claims-queue.jpg)

A live notice also tells the desk that the owner's report may be for item
#30.

### The evidence, laid out
![Claim #14: report against the record, evidence tier, AI grades](19-claim-evidence-and-ai-grades.jpg)

- **Rule (match notes):** the owner's report is checked against the record
  word by word, with no AI: 5 same, and 1 different (the brand they marked
  not sure).
- **AI (grade), "a suggestion only: you decide":** each answer gets one of
  three labels, consistent, inconsistent or unclear.
- **Rule (evidence tier):** 2, passed the challenge, with 3 of 3 consistent
  and 2 needed.
- "Being signed in proves nothing about ownership."

![Each answer next to the sealed detail](20-each-answer-against-the-record.jpg)

Staff see each answer next to the detail it was checked against, so they
can judge every grade themselves.

## 4. Release and hand-over

### The desk signs the release
![Release with a reason](21-desk-signs-the-release.jpg)

**Person.** No score or model output hands an item over. Staff sign every
release, with a reason; on weak evidence the reason is required. The other
open claims on the item end with an honest message.

### The owner's pickup code
![Ready for pickup with code, desk, hours and date](22-student-pickup-code.jpg)

A live notice reaches the owner within a second, with a one-time pickup
code, the desk's place and hours, and a date to collect by (7 days). The
code works only at the desk holding the item.

### At the counter
![The desk finds the item by its code](23-desk-checks-the-pickup-code.jpg)

**Person.** The owner shows the code and their student ID; the desk checks
both and hands the item over.

![After the hand-over](24-desk-after-hand-over.jpg)

![The owner's report, now closed](25-student-report-closed.jpg)

The item leaves the desk, and the owner's report closes. 30 days later the
sharp photos and the sealed details are deleted; the record of what
happened stays.

### How the AI works
![The eight agents](26-how-the-ai-works.jpg)

Eight agents, each with one job and a list of things it must never do: four
use Gemini, four are rules in code.

## 5. A claim that fails, and the desk says no

Recorded on 10 December 2026 on the same local demo, after the rule
changed so that an answer contradicting the record fails the challenge
([why](../HONEST_RUN.md#7-found-and-fixed-a-contradiction-didnt-fail-the-challenge)).
A second student, `priya@`, lost a teal metal water bottle of their own.
Item #7 is the bottle above, logged while testing in November and still
listed: it isn't theirs.

### One result, and it looks right
![One result: a blurred teal bottle at the Marino Center desk](27-rejected-one-result-a-teal-bottle.jpg)

**AI + Rule.** Their words (water bottle, teal, metal, the Marino Center
weight room) fit the record, so this bottle stands out and is the only
result. A colour, a place or a blurred photo is a lead, not proof: the
questions decide whether it goes any further.

### Questions about sealed details, answered from another bottle
![Two questions, answered with a carabiner and a Hydro Flask logo](28-rejected-answers-about-another-bottle.jpg)

**Rule.** Two questions this time: this record has two details that can be
asked, so both must be right (2 of 2). The student answers honestly about
their own bottle: a carabiner on the lid, a Hydro Flask logo.

### Could not be verified
![Could not be verified](29-rejected-could-not-be-verified.jpg)

**AI (grade), then Rule.** Gemini (`gemini-3.1-flash-lite`) graded both
answers inconsistent. Passing takes 2 consistent answers and none that
contradicts the record, so the claim stops here. The student isn't told
which answer was wrong.

### What the desk sees
![Claim #15: 4 same and 1 to check, evidence tier 0, challenge 0 of 2](30-rejected-desk-sees-0-of-2.jpg)

- **Rule (match notes):** 4 same, and 1 to check: the Red Sox sticker they
  named isn't in the record.
- **Rule (evidence tier):** 0, nothing beyond what the public view shows.
- **Challenge:** 0 of 2 consistent, 2 needed: not passed.

![Each answer next to the sealed detail it contradicts](31-rejected-each-answer-contradicts.jpg)

Each answer next to the detail it was checked against: a carabiner against
a braided teal and black paracord handle with a compass, a Hydro Flask logo
against RAYMYLO.

### The desk says no, with a reason
![Reject, with a reason](32-rejected-desk-gives-a-reason.jpg)

**Person.** Staff could still release from here, with a reason, or allow
another try in person. Here they reject it: "Both answers contradict the
record, and the sticker they named isn't on the bottle." The decision is
stored with who signed it, the reason, and evidence tier 0. The bottle
stays listed for its owner.

![The student's claim: Could not be verified](33-rejected-student-sees-the-same-words.jpg)

**Rule.** The student reads "Could not be verified" either way: a failed
challenge and a desk's no read the same, so nothing tells a guesser which
answers were close.

## What's different

| | A typical lost-and-found | FindMyStuff AI |
|---|---|---|
| What a searcher sees | The item's photo, often sharp | A blurred copy, the category and which desk has it |
| What identifies the item | On the photo, for anyone to read | Sealed on the server; only the desk holding it sees it |
| How ownership is checked | Staff compare a description by eye | 3 template questions about sealed details, each answer graded, 2 needed |
| Who writes the questions | Staff, on the spot | Fixed templates; a model never writes one |
| What the AI decides | (no AI) | Nothing. It reads, compares and suggests; a person signs |
| When the AI is wrong | (no AI) | A second model re-reads blind, and staff clear what it can't confirm (the dent, above) |
| The hand-over | Staff hand it over | A one-time code at the right desk, plus a student ID check |

## Demo script for class

About 8 minutes. Two screens: the desk on a laptop or tablet, the owner on
a phone (or a second browser window at `http://127.0.0.1:3080`, which signs
in separately from `localhost`).

Before class:
- Run `deploy/local/up.sh` the same day.
- Sign in as `marino.desk@findmystuff.test` (desk) and
  `alex@findmystuff.test` (owner). The passwords are in
  `deploy/azure/demo-accounts.local.md`.
- Have the 3 bottle photos ready on the desk's device.
- Each student can claim an item only once, so a rehearsal uses up a
  claim: for the real run, use a student who hasn't claimed it
  (`priya@` or `sam@`), or log a fresh item.

| Time | Screen | Do | Say |
|---|---|---|---|
| 0:00 | Desk | Log a found item: 3 photos, "Other", where found, the finder's note | "The desk doesn't type a description; the AI writes it." |
| 1:00 | Desk | Wait for the live notice, "Item is listed", then open it | "A second model re-read every detail without being told what the first one said." |
| 2:00 | Desk | Point at the details waiting for a decision; tap "Not there" on a made-up one | "Models make things up. Nothing the AI couldn't confirm becomes a question until a person says so." |
| 3:00 | Phone | Report a lost item in plain words; mark one detail not sure | "Their own words; not-sure details can't hide their item." |
| 4:00 | Phone | Show the results | "Compared by meaning across every desk. No scores, and the photos are blurred on purpose." |
| 4:30 | Phone | This is mine, then answer the 3 questions | "The questions come from templates, about details nobody else has seen. One try." |
| 5:30 | Desk | Open the claim | "Their words against the record, each answer graded, and the line that matters: a suggestion only, you decide." |
| 6:30 | Desk | Release, with a reason | "A person signs every release." |
| 7:00 | Phone, then desk | Show the pickup code; enter it at the desk; Hand over | "The code works only at this desk, with a student ID." |
| 7:30 | Either | How the AI Works page | "Four AI agents, four rules; every AI result records its model and prompt." |

If Gemini is slow, the item takes longer to list: log it a few minutes
before your turn, and start the script at 1:00.
