# Verification

How the submitted version was checked, what failed, and what changed
because of it. All checks below were run on 10 December 2026.

Candidate (commit or content identifier): `56f3ed2` (the walkthrough commit, merged into `main` by PR #22). The fix commit that follows from these checks is rechecked the same way once committed, and the result is added here.

Input sources, fixtures or simulations: a clean clone of the commit, which holds only tracked files, so no passwords, `.env` or Gemini key.
- The unit tests use fakes, not the real Gemini API or a database.
- The eval figures were recounted from the saved reports in `lost_and_found_server/eval/results/`, not rerun. The grading cases are the synthetic fixture `lost_and_found_server/test/fixtures/grade_cases.json` (27 cases).

Environment and exact commands: Docker 28.3.3 on macOS (Apple Silicon), image `ghcr.io/cirruslabs/flutter:3.38.5` (linux/arm64, the Flutter version CI uses), limited to 2 GB memory, 2 CPUs and 512 processes, all capabilities dropped but five. The network was on for the package step, then disconnected before the tests (no `eth0`, no routes).
- Packages: `cd lost_and_found_server && dart pub get`, `cd findmystuff_agents && dart pub get`, `cd lost_and_found_flutter && flutter pub get`.
- Tests as the README gave them: `cd lost_and_found_server && dart test`, `cd findmystuff_agents && dart test`, `cd lost_and_found_flutter && flutter test`.
- Tests as revised: `cd lost_and_found_server && dart test test/unit`, `cd lost_and_found_flutter && flutter test --no-pub`.
- Frictional 0.2.0 in student mode, with `--run` and a run spec of the commands above.

Acceptance criteria: the package step exits 0, and every documented offline test command exits 0 in a clean container with no network, database or Gemini key.

Expected result: the three test commands pass as they do in CI, where [run 48605213309](https://github.com/pranavpatel0741/findmystuff-ai/actions/runs/48605213309) passed server 1,155, assistants 26 and app 323. The one exception was meant to be the server's integration tests, which the README says need the test database.

Observed result:
- Frictional's run: the package step passed (8.3 s, 2.3 s, 9.9 s), then it stopped before the tests because it could not confirm the network was off (`network-not-off`). A container started with no network on this Mac still lists kernel tunnel devices (`gre0`, `tunl0`, `sit0` and others), and Frictional accepts only `lo`.
- By hand, commands as the README gave them: assistants 26 passed (exit 0). Server `dart test` exited 1 after 26 s: 172 unit tests passed, then the run ended when the integration test files loaded. `flutter test` exited 69 after 56 s: it ran `pub get` again, which tried to reach pub.dev with the network off.
- By hand, revised commands: `dart test test/unit` passed 173 of 173 (exit 0). `flutter test --no-pub` passed 323 of 323 (exit 0, 166 s). `dart test -x integration` still exited 1.

Checks that failed and the subsequent revision: the README's server and app test commands failed offline, as above.
- Diagnosis of the server run: it was not memory (no out-of-memory kills at 2 GB or at 4 GB) and not the process limit (peak 49 of 512). Run one file at a time, all 173 unit tests passed, and the run then ended while loading `test/integration/search_test.dart`.
- Revision: the README's Tests and evals section now lists the package steps, `dart test test/unit` and `flutter test --no-pub`, and keeps `dart test` for the full suite with the database. `frictional-run.json` lists the same commands with their README lines.

Shared assumptions or common errors:
- "`-x integration` skips the integration tests": it skips running them, but the files are still loaded to read their tags, and loading them without the test database ends the run.
- "After `flutter pub get`, `flutter test` works offline": it runs `pub get` again unless given `--no-pub`.
- A green CI run, with network and a database, doesn't show that the documented commands work in a clean offline container.

Remaining limits:
- The server's 982 integration tests were not run outside CI; they need PostgreSQL and Redis.
- Frictional's own test phase has not produced a receipt on this Mac.
- Only one platform was checked (linux/arm64).
- The evals were not rerun, because they need a Gemini key with billing.
- The full app (`deploy/local/up.sh`) was not part of this check.
- There is no automated end-to-end test of the app in a browser.

Reviewer or automated checker: Frictional 0.2.0 (student mode); Claude Code (model `claude-opus-5-5`) ran the container checks at my request; GitHub Actions CI.

Handoff owner: me, the repository owner (`pranavpatel0741`).
