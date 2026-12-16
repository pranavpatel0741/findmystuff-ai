# Contributions

Who and what contributed to FindMyStuff AI. Written on 12 December 2026 by
Claude Code (`claude-opus-5-5`) at my request, from the record of my
sessions (my messages, my answers to its questions, commits and pull
requests); the process behind it is in [FRICTIONAL.md](FRICTIONAL.md).

Starting sources and licences:
- **Our team prototype**, the first 50 commits (December 2025 to March
  2026): a Flutter app on a Serverpod backend with Gemini upload,
  vision and embedding search, and a Cloud Run deploy. MIT licence; its
  original author's copyright line stays in [LICENSE](LICENSE), next to
  mine.
- **My build spec**, BUILD-SPEC.md ("prove it's yours"; kept outside this
  repository): the two stores,
  the server-side blur (at most 800 px, about 2% radius), 2 consistent
  answers of 3, finders never typing questions, and a person signing every
  release.
- **Google Gemini** through its API (gemini-3.1-flash-lite for grading,
  gemini-3.8-flash for photos, gemini-embedding-2 for search), paid from my
  own key.
- **Objectron** (Google, C-UDA-1.0), video frames used for local testing
  only; none of its images is in this repository.
- Google Fonts (Open Font Licence), and the Dart and Flutter packages in
  each `pubspec.yaml`, under their own licences.

What I personally attempted or built:
- The idea and the direction: the spec, the name, and each milestone's go
  or wait ("Start M1" … "Merge when green", "wait do not commit I have to
  verify it").
- The desk model (6 November): items handed to a desk, the desk lists them,
  students search every desk, and only the holding desk releases.
- Testing the app by hand and finding bugs that the tests missed: sign-in
  going nowhere, the "my desk / all desks" switch, a desk that couldn't
  see photos, no way to mark an item picked up, no match or no-match
  message, and brown shoes matching a brown leather item of another kind.
- The real-world parts: the Gemini key and its credits, the Azure account
  and its $100 student credit, signing in where needed, photos of my own
  items, and the test data folders.
- The decisions marked "my spec" or "my answer" in
  [docs/DECISIONS.md](docs/DECISIONS.md) (the ones marked "Claude's
  choice" I accepted but didn't make), the calls listed below, and my verdict that the first pitch film didn't explain the why.

What Claude or another AI contributed (model identifier):
- Claude Code, model `claude-opus-5-5`, in the sessions recorded from 31
  October to 15 December 2026: almost all of the code, tests, eval
  programs and docs since 31 October (by 12 December, 52 of the 73
  commits since then carried its co-author line; the other 21 were
  pull request merges), the research summaries, the audits, the Azure
  setup scripts, and the walkthrough and its screenshots.
- The eval cases themselves (the graded answers, the impostor guesses,
  the near-identical twins and the owners' reports and answers) are
  mine, except the photo comparison's 28 owner reports, which Claude wrote from the owners' photos; Claude typed them into the fixture files, which is why those
  commits carry its co-author line.
- It asked before every choice that was mine to make, and it found and
  measured the three problems fixed on 10 December (the writing rubric,
  contradicting answers, and other kinds hiding the named kind).
- Gemini is part of the product, not a contributor: it reads photos,
  grades answers and embeds text at run time.

Suggestions I accepted, changed, or rejected:
- Changed my mind: I first asked to "remove auth", then kept it after
  Claude's review showed the existing seal leaked ("Yes, keep auth, fix
  first").
- Rejected: rebuilding on the old branch name ("No Something new name");
  working on what to hand Northeastern before the app worked ("do not
  think about now focus on making working"); storage and messaging research
  in November ("skip this for now"); an authorship section in the README
  ("Leave authorship out"); a phone number in the footer.
- Changed: read-only access for the instructor isn't possible on GitHub,
  so I invited him with write access, then made the repository public.
- Accepted, among others: Gemini; the column-level seal; staff-only
  intake; several desks; skills, then MCP, then A2A; the relative search
  cut-off ("Yes, fix matching"); downloading Objectron; Azure in North
  Central US; recorded model answers plus the hosted demo; fixing the
  writing rubric ("Fix it now"); a cut-off that is the lower of two, so
  items of another kind don't set it for the kind the owner named (D-11,
  "Yes, fix it").

Other people:
- My professor: the briefs, and the warning that grading may use an
  auditing tool.
- The prototype's original author: the starting code.
- Nicholas Brown's Find My Stuff brief: the twins, the items never handed
  in, and top-three retrieval counted apart from mistaken releases.

What I can explain / what remains unclear:
- I can explain the seal, why a search result is a lead and not proof, why
  a person signs every release, the desk model, and why each of the three
  10 December fixes has a measured cost.
- Unclear: how real owners and impostors behave (every case was written for
  the evals, not collected: by me, except the photo comparison's 28 owner reports, which Claude wrote from the owners' photos), whether Gemini will answer the same way next month,
  and how text, photo and combined search compare on photos taken apart
  from the desk's.

Evidence links and commit references: pull requests
[#1–#22](https://github.com/pranavpatel0741/findmystuff-ai/pulls?q=is%3Apr+is%3Amerged),
[#26](https://github.com/pranavpatel0741/findmystuff-ai/pull/26) and
#28 to [#33](https://github.com/pranavpatel0741/findmystuff-ai/pull/33);
commit `79b4f4b`; [RUN_LOG.md](RUN_LOG.md); [docs/HONEST_RUN.md](docs/HONEST_RUN.md).
