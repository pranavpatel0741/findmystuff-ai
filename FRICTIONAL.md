# Frictional

My process log for FindMyStuff AI: dated entries of what I tried, where it
got hard, what I did next, who or what helped, and what I still don't
understand. Entries written later about earlier work are marked
"(retrospective)".

**How this log was written.** On 12 December 2026 I asked Claude Code
(`claude-opus-5-5`) to write it from the record of my sessions: my 291
messages to Claude from 31 October to 12 December 2026, my answers to its
questions, and the commits and pull requests. Quotes in "quote marks" are
my own words, with spelling corrected. Dates are from that record, in UTC. Every
entry before 12 December is retrospective. The "understand" lines say
what my decisions show I understood; where I'm unsure, they say so.

## Dated entry
Date (mark retrospective entries): 2026-10-31 (retrospective)

What I tried and expected: I handed Claude my build spec (BUILD-SPEC.md,
"prove it's yours": a sealed store, a blurred public photo, ownership
proved by questions about what the blur hides) and asked it to "help me to
finish this whole final project". It is the project of my Final Project
Pitch Film (`pitch-prove-its-yours.mp4`, in the pitch film's zip of 24
October), so there is no change of project to log. I expected to build it fresh, and first
asked to "remove auth".

What happened / what I found difficult or checked: Claude reviewed the
code that already existed (our team prototype: Gemini upload, vision,
embedding search, a Cloud Run deploy) and found that sealed details and
sharp photos reached any caller, with zero tests. Building fresh would
have thrown away a working base.

What I did next: I changed my mind: "Yes, keep auth, fix first". I chose
Gemini as the model, a sealed search index, a column-level seal, an admin
allow-list, and a photo of what's inside a bag instead of finders typing
questions. I named it "FindMyStuff AI — A smarter way to recover lost
items." Milestones M1 to M5 were built and pushed that day, one "Commit and
push" at a time.

What Claude or another person contributed: Claude read the existing code,
asked the design questions, wrote M1–M5 and their tests. The prototype's
original author wrote the starting code (their copyright line is in
LICENSE).

What I understand now / still do not understand: I understood that a
"no" from a review is worth more than a fast start: the seal had to be
fixed before anything was added on top. I'm still unsure how much of the
prototype's design I would have kept if I had read it myself first.

Evidence, commit, and next step: commits from 2026-10-31 up to M5
(`ownership challenge, grading and signed release`). Next: agents.

## Dated entry
Date (mark retrospective entries): 2026-11-02 (retrospective)

What I tried and expected: I asked to plan "how we gonna use skills, MCP
and A2A to make this efficient if I delivered this in production so I can
present and propose to my Northeastern". I chose the order skills, then
MCP, then A2A; staff assistants get read plus safe actions and can never
release an item; another campus agent searches only on behalf of a
signed-in student. New private repo: findmystuff-ai.

What happened / what I found difficult or checked: Gemini refused every
call with 402, "prepayment credits are depleted". I added credits and
asked to rerun several times before it worked. Signing in "went no
where", and the sign-in card overflowed on phones. GitHub refused
auto-merge because the repo had it switched off.

What I did next: topped up the key ("Credits added, rerun"), reported the
sign-in bug, allowed auto-merge and made the 4 CI checks required ("Yes,
require them"). PRs #1 to #6 merged, including M8, which cut Gemini cost by
about 70% without losing accuracy.

What Claude or another person contributed: Claude researched skills, MCP
and A2A, built M7a–M7d and M8, and diagnosed the 402 as a billing problem
on Google's side, not our code.

What I understand now / still do not understand: an AI feature fails in
ways a normal app doesn't: the code was right and the key was valid, but
billing stopped everything. I don't fully understand Google's billing
delay.

Evidence, commit, and next step: PRs #1–#6. Next: what the vision model
can actually see.

## Dated entry
Date (mark retrospective entries): 2026-11-02 (retrospective)

What I tried and expected: I asked "what level of information it can
extract ... as AI and vision model" and proposed showing one photo and
having the finder or desk add the rest, since we also take the finder's
description. Then I pasted outside research on recognising a specific
physical item, not just its category.

What happened / what I found difficult or checked: the research pointed
at instance-level details (stickers, wear, what's inside), not product
type.

What I did next: I chose M10's parts: skills v2, lookalike questions, the
owner's own photo check, and match notes for staff.

What Claude or another person contributed: Claude turned the research into
the M10 plan and built it (PRs #7 to #9).

What I understand now / still do not understand: a category match is not
evidence of ownership; a sealed detail is. Later evals showed the vision
model rarely finds three distinguishing details on everyday items, which I
still see as the weakest part.

Evidence, commit, and next step: PRs #7, #8, #9.

## Dated entry
Date (mark retrospective entries): 2026-11-05 (retrospective)

What I tried and expected: I set storage and messaging aside ("skip this
for now") and asked to focus on embeddings: "where it stores, how it
retrieves, how well it had semantic matching score".

What happened / what I found difficult or checked: on real Gemini
embeddings, every description scored high against every other, so the
fixed 0.45 cut-off showed every item and every new item alerted every
report.

What I did next: "Yes, fix matching": a cut-off set by each search's own
scores (PR #10).

What Claude or another person contributed: Claude measured the scores and
proposed the relative cut-off.

What I understand now / still do not understand: a similarity score has no
fixed meaning; it only means something next to the other scores in the
same search. Whether one standard deviation is right for a desk with
hundreds of items is untested.

Evidence, commit, and next step: PR #10.

## Dated entry
Date (mark retrospective entries): 2026-11-06 (retrospective)

What I tried and expected: while testing with my own items, I changed the
whole model: "if I find something I will give it to lost and found
department or front desk and they are admin they take photos ... other is
as claimant I make request for search", and "whole university there is
only one software that search through all and give as where to go".

What happened / what I found difficult or checked: finders typing their
own listings didn't match how campus desks work.

What I did next: desk staff only log items; several desks; students search
every desk and see which desk holds each item; only the holding desk can
release it. I asked for 2–3 student and 2–3 desk test logins and checked
how the two dashboards differ.

What Claude or another person contributed: Claude asked the questions that
pinned the desk model down and built it (PR #11).

What I understand now / still do not understand: the people and the place
come before the AI; the desk is what makes a release trustworthy.

Evidence, commit, and next step: PR #11 (desks).

## Dated entry
Date (mark retrospective entries): 2026-11-09 (retrospective)

What I tried and expected: I tested the app myself ("lets me test it
first") and asked to download more test data to check every agent.

What happened / what I found difficult or checked: I found bugs: a "my
desk / all desks" switch that shouldn't exist, the Snell desk unable to
see photos, desks seeing things inconsistently. I wanted a traditional
inventory search by keyword or photo, and saw that a desk reviewing a
claim couldn't tell which product had matched. On the downloaded
Objectron items, search missed short descriptions.

What I did next: "Yes, download"; "Fix search here"; and on 12 November,
"wait do not commit I have to verify it".

What Claude or another person contributed: Claude found Objectron (Google,
licensed for local testing only), logged 15 items and tested each agent
live, then fixed what I found.

What I understand now / still do not understand: testing it as a user
found things the tests didn't. I don't know how a real student would
phrase a report.

Evidence, commit, and next step: PRs #11, #12.

## Dated entry
Date (mark retrospective entries): 2026-11-19 (retrospective)

What I tried and expected: I ran the demo again ("Start the demo").

What happened / what I found difficult or checked: there was no way to
mark an item picked up; after a claim there was no "match or not" message
and no inbox; and a report for brown shoes showed a brown leather item of
another kind.

What I did next: reported all three; asked for an Azure plan within the
$100 student credit with zero-downtime updates; chose North Central US and
added my own account as Marino desk staff. I asked for an agents diagram
"so I can ask professor for his feedback", then for a page in the app that
explains it.

What Claude or another person contributed: Claude built pickup codes,
the inbox, the kind check (search rule `relative/3`), the Azure setup and
the How the AI Works page (PRs #11–#14).

What I understand now / still do not understand: "similar" isn't enough
for search; the kind the owner is sure of has to be respected.

Evidence, commit, and next step: PRs #12, #13, #14.

## Dated entry
Date (mark retrospective entries): 2026-11-20 to 2026-11-23 (retrospective)

What I tried and expected: "see my website thoroughly ... it not feel
smooth and make it smooth like butter". I asked to turn the Azure services
down until I say.

What happened / what I found difficult or checked: the animated background
caused the rough scrolling. Separately, the pitch film was factually
careful, but my verdict was that it didn't make a professor understand the
why and what is different.

What I did next: kept the background but made it light; kept one copy of
the web app running; allowed downloading the fonts; had the film re-cut.

What Claude or another person contributed: Claude found the cause and made
scrolling go from about 2 to 60 frames a second on a slowed phone (PR #15).

What I understand now / still do not understand: being correct is not the
same as being understood; the story has to show the product.

Evidence, commit, and next step: PR #15.

## Dated entry
Date (mark retrospective entries): 2026-11-24 to 2026-12-01 (retrospective)

What I tried and expected: my professor said he might grade with an
auditing tool. I asked for an audit and to "fix everything".

What happened / what I found difficult or checked: the audit found 3
medium security bugs, a square-photo bug and missing app tests. Scanners
flagged repository settings. The LICENSE named the prototype's author.

What I did next: "Yes, fix them"; "Yes, scan only", then "Yes, change
them"; for the Azure database I chose a private network with its own
login. I
kept the original author's copyright line, added mine, and left authorship
out of the README. I approved rewording the branch history ("Yes,
force-push").

What Claude or another person contributed: Claude ran the audit and the
scanners and made the fixes.

What I understand now / still do not understand: a tool-based audit reads
evidence, not intentions; anything not written down doesn't count.

Evidence, commit, and next step: PR #15, merged on 2026-12-03.

## Dated entry
Date (mark retrospective entries): 2026-12-04 (retrospective)

What I tried and expected: getting ready to present: "make a proper
walkthrough step by step ... take all screenshots".

What happened / what I found difficult or checked: most of the demo data
was drawn items and Objectron photos, which can't be published; demo
passwords had shown up in output.

What I did next: chose a clean set of real items and local Docker with
Azure paused; renewed every demo password from one sheet.

What Claude or another person contributed: Claude ran the walkthrough
end to end and took the 26 screenshots (PR #22).

What I understand now / still do not understand: a demo needs its own
data. What is fine for testing on my own machine (Objectron frames,
passwords in a terminal) isn't fine on a screen in class or in the
repository. (This line was added on 12 December, after the second
Frictional review found it missing.)

Evidence, commit, and next step: PRs #21, #22.

## Dated entry
Date (mark retrospective entries): 2026-12-10 (retrospective)

What I tried and expected: I ran a Frictional self-audit, then pasted the
capstone brief and Nicholas Brown's Find My Stuff brief. I said "I want
ace in this so do whatever it takes".

What happened / what I found difficult or checked: report 1's P1 items
were no `frictional-run.json` and no FRICTIONAL.md. The grader runs with
no API key, and the repo wasn't open to him. Then the break attempts
found real problems: 2 of 24 impostor guesses graded consistent, twin
claims passing in 5 of 10, and, in the photo comparison, an owner sure of
"sneakers" who saw nothing.

What I did next: recorded model answers plus the hosted demo; invited the
instructor (GitHub only allows write access), then "Make it public";
"Fix it now" for the rubric; "Yes, fix it" for the search rule; "Yes,
include them" for the photo comparison's files; "Yes, commit".

What Claude or another person contributed: Claude built record and replay,
the gates and the evals, and found and fixed the three problems, each
measured before and after.

What I understand now / still do not understand: every fix has a cost
that has to be measured too: twin claims fell from 5 of 10 to 1 of 10,
but owners who misremember a detail now go to staff. Text, photo and
combined search on independently taken photos is still not measured.

Evidence, commit, and next step: commit `79b4f4b`; RUN_LOG.md;
`reports/verify-2026-12-10T23-54-18Z.md`.

## Dated entry
Date (mark retrospective entries): 2026-12-12

What I tried and expected: pushed the branch and opened PR #26; asked to
turn on Auto-fix.

What happened / what I found difficult or checked: the app's safety check
blocked Claude from turning on Auto-fix, so I have to do it myself. All 6
CI checks passed on the first push. The clean-clone recheck, network off,
passed too (216, 26 and 323 tests, every replay the same as its live run,
gates G0 to G4). It also showed two things nobody had checked: the README
still cited the old CI totals, and `flutter pub get` rewrites a committed
generated file.

What I did next: asked what is left, then asked Claude to write this log,
CONTRIBUTIONS.md and my decisions from the record.

What Claude or another person contributed: Claude wrote this log from the
session record.

What I understand now / still do not understand: what is left is mine:
signing the attestation, the video, and the submission.

Evidence, commit, and next step: PR #26; VERIFICATION.md (recheck);
`reports/verify-2026-12-12T19-52-46Z.md`; PREDICTIONS.md (1 and 2 held).
Next: the second Frictional review, then my signature, the video and the
submission.

## Dated entry
Date (mark retrospective entries): 2026-12-14

What I tried and expected: asked which accounts graders would use "if we
host to Azure for 2-3 days", because the professor's agents may test the
demo, and then to keep it running "to show what kind of his methods ... I
applied while hosting". I expected to resume the paused demo and hand out
accounts.

What happened / what I found difficult or checked: the demo had been
paused since 20 November and still runs the release of PR #14
(`d4f59d6`), without any fix since; nothing told a visitor which commit
they were using, so a grader could test old code and never know. Azure
also wants my phone for the sign-in again. Claude wrote gate G6,
`scripts/check_hosted.sh`: from outside, with no key or password, it
checks that the site runs the expected commit, keeps sign-up closed, and
that every endpoint with sealed details refuses anyone not signed in.
Testing it on the local demo found three problems in the check itself: a
method name that no longer exists still gets 401 (Serverpod checks the
sign-in first), so an out-of-date list would have passed unnoticed; two
runs in the same second wrote one report; and a short commit hash failed
on the right commit. All three were fixed and each failure was planted
again to see it stop.

What I did next: still to do: sign in to Azure, so the demo can move to
the private network and the final commit can be released, with G6 run on
the live address.

What Claude or another person contributed: Claude wrote G6, the release
changes (the web build now publishes its commit in `release.json`, and
the release fails if G6 stops), the docs for it, and this entry.

What I understand now / still do not understand: a demo that graders can
open is a claim too, so it needs a record like the evals: which commit it
runs, and a check anyone can rerun. A 401 only shows a sign-in check when
the same server also answers the open endpoint and says "not found" for a
made-up one. I don't know yet whether the private-network move works on
the first try: it has never run on Azure.

Evidence, commit, and next step: `scripts/check_hosted.sh`;
`reports/hosted-2026-12-14T05-45-08Z.md` (local demo, commit not
checked); `reports/verify-2026-12-14T05-43-38Z.md`. Next: sign in to
Azure, the move, the release, G6 on the live address.

## Dated entry
Date (mark retrospective entries): 2026-12-15

What I tried and expected: asked for a check of the demo "runable even
locally not only azure one", because "professor gonna run last pushed no
chnages code in local so also check that". The README already said the app
runs without a Gemini key, so I expected the local run to work.

What happened / what I found difficult or checked: two things failed that
had always passed for me. A unit test of the accounts-file reader showed
that the grader's copy, which has a second table describing the accounts,
would have replaced three passwords with the word "Student". Then a fresh
clone of the pushed branch, with no passwords file or key, as the
professor has: `scripts/verify.sh` passed, but `deploy/local/up.sh` stopped
after 1 second with no message. Its Gemini-key lookup read a file that
isn't there, and `pipefail` ended the script. Every earlier run was on my
Mac, which has the file. After the fix, a second fresh clone started the
app in 76 s and the demo check passed, 17 ok, 0 failed; I ran the same
check on the hosted demo: 33 ok, 0 failed. I asked for "score 200/200",
so an independent review graded the repository against the brief. It
found "Search never hides the owner's item" where one real item was
missed with two or three words, figures with no label, and that gate G1
read only the first figure on each line.

What I did next: fixed the wording and labels, made G1 check every figure
next to a saved result (124), planted a wrong one to watch G1 stop, and
added two outage tests. Next: sign the attestation and merge PR #33.

What Claude or another person contributed: Claude wrote the demo check,
both fixes, the outage tests, the review (a separate Claude agent, given
only the brief and the repository) and this entry. I ran the hosted check
myself.

What I understand now / still do not understand: "it runs without a key"
is a claim about a machine that has no key, so only a run on such a
machine shows it; mine can't. A checker that reads one figure per line
passes the others unread. I don't know whether a grader will count the
VHS-typed terminal take as "unscripted".

Evidence, commit, and next step: `0b0f703`; VERIFICATION.md, 15 December;
`reports/demo-2026-12-15T05-18-09Z.md` (clean clone),
`reports/demo-2026-12-15T05-37-04Z.md` (hosted),
`reports/verify-2026-12-15T06-02-59Z.md` (the planted figure);
docs/HONEST_RUN.md, section 9. Next: the signature, the merge, G6 on the
release.
