# The hosted demo: accounts, roles and demo data

For anyone, person or AI agent, trying the hosted demo: who can sign in,
what each role can do, and what is already on each account, so you know
what you'll find before you sign in. **No passwords are in this
repository.** The course submission gives the grader the passwords
privately. Anyone else: ask the project's author.

- **Address:** https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io
  (Azure). It stays up until grades are posted.
- **Which commit it runs:** `<address>/release.json`. Check it from outside,
  with no account, with `scripts/check_hosted.sh <address>` (gate G6).
- **Sign-up is closed.** The accounts below were made by
  `deploy/azure/setup.sh` from the desks and students in
  [deploy/azure/demo.example.env](../deploy/azure/demo.example.env). Each
  account has its own generated password, kept in Azure Key Vault.
- **Every address ends in `@findmystuff.test`.** They are made-up people,
  and no real person's data is in the demo.

## The two roles

| | Desk staff | Student |
|---|---|---|
| Hand-in | Logs a found item with 3–5 photos. Gemini reads them into sealed details that only staff see. A second model checks each detail against the photos. | — |
| Search | Searches the desk's own inventory, and sees every open report that may be for an item | Reports a loss once, in their own words. Every desk is searched, and items handed in later are checked against it. At most 5 reports a day. |
| What they see of an item | The sharp photos, the sealed details and "What the AI read" | A blurred photo, newest first, with no scores |
| Claiming | Sees the student's report against the record, field by field, and the AI's grade for each answer. **Decides.** A weak claim needs a written reason. Only a person releases an item. | Answers 3 questions about details the blur hides. **One try per claim.** Follows the claim, and gets a pickup code when it's approved. |
| Hand-over | Finds the claim by its pickup code and hands the item over at the counter | Shows the pickup code with a student ID |
| People & desks | Sees the desks and every account with its role | Refused (403) |
| AI assistant | "Connect an assistant": an MCP assistant with 8 tools, none of which can release an item | "Connect an assistant": a campus agent over A2A that searches for them. Claiming stays in the app. |

A student never sees another student's reports or claims, or a desk's
evidence. The end-to-end check tests each of these on the hosted demo
([reports/e2e-2026-12-14T16-13-38Z.md](../reports/e2e-2026-12-14T16-13-38Z.md)).

## The accounts

| Account | Role | What's on it |
|---|---|---|
| `marino.desk@findmystuff.test` | Desk staff, Marino Center front desk | Items #1–#4. The busiest desk: one released claim waiting for pickup, and open reports with matches. Start here. |
| `snell.desk@findmystuff.test` | Desk staff, Snell Library desk | Items #5 (AirPods) and #8 (umbrella) |
| `curry.desk@findmystuff.test` | Desk staff, Curry Student Center desk | Items #6 (bottle), #7 (power bank, already handed over) and #9 (calculator) |
| `priya@findmystuff.test` | Student | Reported her steel watch (report #10) and claimed item #2. All 3 answers were graded consistent, and the Marino desk released it, so **a pickup code is waiting**. She is the claimant in the video. |
| `alex@findmystuff.test` | Student | Reported a brown Puma wallet lost by the Marino turnstiles, and the search shows the wallet (#4). **Not claimed yet:** it's left for you to try. |
| `sam@findmystuff.test` | Student | Two reports at the Marino Center (a silver chronograph watch, and a black smartwatch). His claim on the smartwatch, #1, was released. He is also the owner in the end-to-end check, which claimed power bank #7 and had it handed over. |

Three more accounts exist for automated checks and second staff seats.
You don't need them:

- `demo@findmystuff.test`: Marino staff.
- `finder@findmystuff.test`: Snell staff.
- `e2e.student@findmystuff.test`: the "guesser" in the end-to-end check.
  It needs its own account, so one student can be shown not to see
  another's claim.

## The demo items

Each item was handed in for the demo.
`findmystuff_agents/bin/seed_demo.dart` logged all of them except #7,
through the same API the app uses, and the end-to-end check logged #7. The
states below are from the seeder's last run on Azure, on 14 December 2026.

| # | Item | Desk | Found | State |
|---|---|---|---|---|
| 1 | Black smartwatch | Marino | Weight room, on a bench by the squat racks | Claimed by sam, released |
| 2 | Steel watch (Casio Edifice) | Marino | Locker room, on the shelf by the sinks | Claimed by priya, released, pickup code waiting |
| 3 | Laptop sleeve | Marino | Second-floor lounge, under a table | Listed |
| 4 | Brown wallet (Puma) | Marino | Front entrance, on the floor by the turnstiles | Listed. alex's report matches it. |
| 5 | White AirPods case | Snell | Third-floor quiet study, a carrel by the windows | Listed. **Unverifiable:** Gemini found no detail it could ask about, so the desk must add one before anyone can claim it. |
| 6 | Teal water bottle | Curry | Food court, on a table by the windows | Listed |
| 7 | Power bank (Ambrane) | Curry | Logged by the end-to-end check | Handed over to sam |
| 8 | Umbrella | Snell | Main entrance, in the umbrella stand | Listed |
| 9 | Calculator | Curry | Second-floor study lounge, under a table | Listed |

The umbrella and calculator photos are from Wikimedia Commons, under
CC BY-SA 4.0 ([PHOTO-CREDITS.md](PHOTO-CREDITS.md)). The rest were taken
for the project.

## Things you'll meet, all by design

- **A report can show more than one item.** Priya's watch report also
  listed the AirPods and the laptop sleeve, which is why the desk's banner
  says "Report #10 may be for item #3". Search shows leads, and a lead is
  not proof: only the questions and a person's decision release anything.
- **AirPods #5 can't be claimed** until the Snell desk adds a detail
  (above). A desk can add one from the item's page.
- **One try per claim, and 5 reports a day per student.** The 6th report
  of the day is refused.
- **What you do changes the live demo.** Nothing resets it. If alex's
  claim is used up, sam can still report and claim an item that's listed.

## A 10-minute walkthrough

1. **As `marino.desk@`:** open item #4, the wallet. "What the AI read"
   shows the sealed details a claimant is asked about.
2. **As `alex@`:** open My reports, then the wallet report, and claim
   item #4. Answer the 3 questions, either from what you saw as the desk
   or with guesses, to see a weak claim.
3. **As `marino.desk@` again:** open the claim. It shows alex's report
   against the record, the AI's grade for each answer, and the decision.
   Release it or refuse it. A weak claim asks for a written reason.
4. **As `priya@`:** her released claim and its pickup code.
5. **As `snell.desk@`:** AirPods #5 says the desk must add a detail. Add
   one, and the item becomes claimable.
6. **Optional:** "Connect an assistant" on either role, to try the MCP or
   A2A assistant. It makes a token, which you can revoke on the same
   screen.

## Check it yourself: hosted or local

Two scripts check what this page says, from a clone of the repository.
Each one writes a report in `reports/` and a row in `RUN_LOG.md`.

**The hosted demo, no account needed** (gate G6). It checks that the
site runs the commit it says, that sign-up is closed, and that each of
the 9 endpoints that return sealed details, as the script lists them,
refuses a caller with no sign-in or a forged token:

```bash
scripts/check_hosted.sh https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io
```

**The hosted demo, signed in.** Use the accounts file from the
submission, which has the passwords:

```bash
scripts/check_demo.sh https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io <path to the accounts file>
```

It checks:
- every account signs in with its role;
- each desk account is at its own desk;
- a student is refused People & desks and the desk's item list;
- the demo items are at their desks;
- Priya's claim is released with a pickup code waiting;
- another student is refused that claim's evidence and doesn't see the
  claim.

It only reads. It changes no data, calls no model and needs no key.

## Run it on your own machine

Everything above, on your own computer, from a fresh clone. Two parts: the
checks, which need no Docker, and the whole app in Docker. Neither needs a
Gemini key.

**What you need:** git, Flutter 3.38 (with Dart 3.10), and for the app,
Docker running with ports 3080, 8080 and 8095 free. Checked on macOS
(Apple Silicon).

**1. Get the code.** To check the submitted version, check out the commit
named in the submission.

```bash
git clone https://github.com/pranavpatel0741/findmystuff-ai.git
cd findmystuff-ai
```

**2. The tests and the gates (no Docker, no key).** Getting the packages
needs the internet; nothing after it does.

```bash
(cd lost_and_found_server && dart pub get)
(cd findmystuff_agents && dart pub get)
(cd lost_and_found_flutter && flutter pub get)
scripts/verify.sh
```

`scripts/verify.sh` runs the privacy and honesty checks, the analyzers,
the three test suites and the replays of the recorded model answers.
It should end with `PASSED: G0, G1, G2, G3, G4` and write a report in
`reports/`. `flutter pub get` rewrites
`lost_and_found_flutter/macos/Flutter/GeneratedPluginRegistrant.swift` on
any machine, and a few Xcode files on a Mac, so the report says
"+ uncommitted". That is expected and changes nothing that's tested.

**3. The whole app.**

```bash
deploy/local/up.sh
```

It builds the web app, then the same images as Azure, and starts them:
the database, the API, the assistants and the web app. With no key it
says `No geminiApiKey in config/passwords.yaml: photos won't be read.`,
and carries on. Then open http://localhost:3080.

It makes the accounts in the table above, with new passwords, except
`e2e.student`, which only the end-to-end check creates. They
are in `deploy/azure/demo-accounts.local.md`, which git ignores. Sign
in with those, not the hosted demo's.

**4. Check it.**

```bash
scripts/check_demo.sh http://localhost:3080
```

With no key it should end with `PASSED: 17 ok, 0 failed, 1 skipped`:
- every account signs in with its role;
- the three desks and their staff are listed;
- a student is refused the staff pages.

The one skip is the demo items. The local desks start empty, because
handing in an item needs Gemini to read its photos.

**5. With a Gemini key (optional).** Put the key in
`lost_and_found_server/config/passwords.yaml`, as `geminiApiKey` under
`development:`; `lost_and_found_server/config/passwords.example.yaml`
shows where. Run `deploy/local/up.sh` again. Then sign in as a desk
account and hand in an item with a photo of your own, or fill the desks
with `findmystuff_agents/bin/seed_demo.dart` ([deploy/README.md](../deploy/README.md),
"Demo items"). The demo's own photos of six items aren't in the
repository, so a local demo won't hold the same items, and its item
numbers differ from Azure's.

**6. Stop it.**

```bash
docker compose -f deploy/local/compose.yaml down
docker compose -f deploy/local/compose.yaml down -v
```

The first stops the app and keeps its data. The second also deletes the
local database.
