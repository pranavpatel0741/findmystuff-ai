# Screenshots

Kept as a record of the work and for the project's demo pages.

- `2026-11-19/`: the M14 check, named in order. Phone 375×812 and
  tablet held sideways 1180×820, signed in as the local test accounts
  `layout.student@` and `layout.staff@findmystuff.test` (local demo only).
  `user-reported-*` are the screenshots sent when the issues were reported.
- `azure-2026-12-14/`: the hosted demo on Azure, phone size, after the
  seeder and the end-to-end check. The app's files came from the Azure web
  app through a small local proxy for the browser pane; every sign-in and
  API call went straight to the Azure API. A person signed in each
  account. Only the demo's own photos and test accounts appear.
  - 01–03: home, desks and menu, signed out.
  - 04–08: the Marino desk before and after the seeder; Gemini reading
    the wallet's photos at intake; a refresh keeps the sign-in.
  - 09–12: sam@'s claim #1: the report against the record, the answers
    graded by Gemini, and the desk's release.
  - 13–18: items that need a check, reports, an item's photos and
    reports, People & desks, the desk's profile, the staff assistant (MCP).
  - 19–22: the inbox (notices, unread) against Today (only what needs
    action), and Today counting again after the desk acts (the fix in
    PR #31).
  - 23–38: priya@ end to end: an empty home, the loss report, the
    results (the steel watch among three), the desk seeing her report on
    item #2, her answers, claim #4 graded 3 of 3 consistent, the desk's
    release, and her pickup code.
  - 39–44 (full size, 750 px wide): the agents. The student's campus
    assistant (A2A), How the AI works (the eight agents, intake-vision and
    embed, challenge and grade), the staff assistant (MCP), and what the
    AI read on item #2. No assistant token was made for these.
  - `docs/video-script.md` names these by number, slide by slide.
- `raw-session-491b8a73/`: every browser screenshot taken while building,
  unsorted, named by time.

## Before publishing

Demo items #12 to #26 use Objectron photos (C-UDA-1.0), licensed for local
testing only. Screenshots marked `OBJECTRON`, and any raw one showing those
items, must not be published. The others show only test accounts and the
user's own photos.

Screenshots marked `SYNTHETIC` show a made-up test item (a drawn picture,
not a real photo). They stay out of the repository, the README and the
presentation; use a screenshot of a real item instead.
