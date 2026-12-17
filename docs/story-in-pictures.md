# The story in pictures

*For anyone new to the project: what it does and why, in plain words.
The screenshots are from the running app (the local demo, on 3 and 10
December 2026), following one real water bottle from the desk to its
owner. The [README](../README.md) and the [technical write-up](TECHNICAL.md)
go into the detail.*

## Why it's needed

You leave your water bottle at the gym. Someone hands it in, but a campus
has several lost-and-found desks (the gym, the library, the student
center) and you don't know which one has it.

Then comes the harder part: when someone says "that's mine", how does the
desk know? Most desks either post a clear photo for everyone, which shows
the very sticker or scratch an owner would use to prove it's theirs (so
anyone can repeat it), or staff judge by eye, with no record of what was
asked or why the item was handed over.

FindMyStuff AI lets you search every desk at once, keeps the details that
prove ownership hidden, asks questions only the real owner could answer,
and leaves the final decision to a person.

## Three people use it

| Who | What they do | What they need |
|---|---|---|
| Someone who finds an item | Takes it to any lost-and-found desk | Nothing: no account, no app |
| Desk staff | Photograph what's handed in, and decide every claim | The app on a tablet or laptop |
| The owner (a student) | Describes what they lost, finds it, proves it's theirs, collects it | The app on a phone, or the web |

## 1. The desk photographs what was handed in

<img src="../docs/walkthrough/04-log-photos.jpg" width="640" alt="The desk's form: three photos of a teal water bottle">

Staff take 3 to 5 photos, tap a category and say where it was found.
They don't type a description: the AI writes it.

## 2. The AI describes it, and a second AI checks the first

<img src="../docs/walkthrough/08-item-what-the-ai-read.jpg" width="640" alt="Item #30: the sharp photos for staff, what the AI read, and two details waiting for the desk">

Gemini reads the photos: a teal metal bottle, a braided paracord handle
with a small compass, the word "RAYMYLO". A second model then checks every
detail against the photos again. Here the first model made up a dent the
bottle doesn't have; the second couldn't confirm it, so it waited for
staff, who tapped "Not there". Nothing the AI couldn't confirm is asked
about until a person decides.

The app also makes the only picture students will ever see: small,
blurred, with the photo's hidden data removed. The sharp photos and the
details stay on the server, for this desk's staff only.

## 3. The owner describes what they lost, and sees possible matches

<img src="../docs/walkthrough/12-student-reports-a-loss.jpg" width="250" alt="The loss report on a phone, with the brand marked not sure"> <img src="../docs/walkthrough/13-results-blurred-no-scores.jpg" width="250" alt="Results: a blurred teal bottle, newest first, with no scores">

On their phone, the owner writes what they lost in their own words and
marks each detail they remember as sure or not sure (here, the brand). The
app compares the description with every item at every desk by meaning, not
exact words, and shows only the items that stand out. In the demo, 2 of
the 30 items came back, and both were this bottle: the one handed in that
day, and the same bottle logged while the app was being tested in
November.

The photos are blurred and there are no scores, on purpose: the owner will
recognise their own bottle, but nobody can read its details, or learn what
makes it match by trying different searches.

## 4. "This is mine": questions only the owner could answer

<img src="../docs/walkthrough/15-prove-its-yours-questions.jpg" width="250" alt="Prove it's yours: three questions"> <img src="../docs/walkthrough/16-owner-answers-from-memory.jpg" width="250" alt="The owner's answers, typed from memory">

The app asks three questions, each about one detail in the hidden record:
what was inside it (the finder had said it was half full of water), the
brand, and what's attached to it. The questions come from fixed templates;
an AI never writes one. The owner answers from memory, and gets one try.

## 5. A person decides, with the evidence in front of them

<img src="../docs/walkthrough/19-claim-evidence-and-ai-grades.jpg" width="640" alt="Claim #14: the owner's report against the record, and each answer graded by the AI">

The AI checks each answer against the hidden record and gives it one of
three labels: consistent, inconsistent or unclear. The screen says it
plainly: "A suggestion only: you decide." To pass, two answers must be
consistent and none may contradict the record. Staff see every answer next
to the detail it was checked against, so they can judge each label
themselves.

<img src="../docs/walkthrough/21-desk-signs-the-release.jpg" width="640" alt="The desk releases the item, with a written reason">

Then staff release the item under their own name, with a reason (required
when the evidence is weak). No score and no AI hands an item over.

## 6. Collecting it with a one-time code

<img src="../docs/walkthrough/22-student-pickup-code.jpg" width="250" alt="Ready for pickup: a one-time code, the desk's place and hours, and a date to collect by">

The owner gets a notice with a one-time pickup code, the desk's address and
opening hours, and a date to collect by. At the counter, staff check the
code and the student ID, then hand the bottle over. The code works only at
the desk that holds the item. 30 days later the sharp photos and the hidden
details are deleted; the record of what happened stays.

## 7. When it isn't theirs

<img src="../docs/walkthrough/30-rejected-desk-sees-0-of-2.jpg" width="640" alt="Claim #15: both answers contradict the record, and the challenge is not passed">

A second student had lost a teal metal bottle too, and this one, listed
since November, looked right. They answered honestly about their own bottle
(a carabiner on the lid, a Hydro Flask logo), and the AI graded both
answers inconsistent with the record (a paracord handle, RAYMYLO). The
claim didn't pass, and the desk rejected it with a reason. The student
sees only "Could not be verified", whichever of the two happened, so a
guesser never learns which answer was close.

## What the AI does here, and what never happens

| The AI does | What never happens |
|---|---|
| Reads the desk's photos and writes the description | An AI decides who gets an item |
| Checks that reading again with a second model | An AI writes the questions an owner is asked |
| Compares a loss report with every found item, by meaning | A student sees a score or a sharp photo |
| Labels each answer consistent, inconsistent or unclear | Text typed into an answer is treated as an instruction |

Four of the app's eight parts use AI (Google Gemini); the other four are
plain rules in code. Every AI result is saved with the model and the
instructions that produced it. [How it works](TECHNICAL.md#how-it-works) has the
details.

## How do you know it works?

The AI's work was tested against cases with known answers: answers to
grade where the right label was written down first, guesses an impostor
could make from what's public, and near-identical lookalike items. Each
of these tests was run on the real models and recorded, so anyone can
replay it without an AI key and get exactly the same result.
[Why you can believe it](../README.md#why-you-can-believe-it) has the numbers, and the
commands that reproduce them.

The one thing it can't know is whether the person really is the owner. It
only sees answers, and a lucky guess about something common is still a
right answer. That's why one question is never enough, "unclear" never
counts, and a person makes every decision.

## Built with

A Flutter app (phone, tablet and web), a Dart server (Serverpod) with
PostgreSQL and Redis, and Google Gemini for the AI, hosted on Azure. Built
with Claude Code, which wrote almost all of the code ([AI use](../README.md#ai-use),
[CONTRIBUTIONS.md](../CONTRIBUTIONS.md)). To try it yourself, see
[Run it locally](../README.md#run-it-locally) or [FOR-GRADERS.md](../FOR-GRADERS.md); the
full walkthrough, with all 33 screenshots, is
[docs/walkthrough/README.md](../docs/walkthrough/README.md).
