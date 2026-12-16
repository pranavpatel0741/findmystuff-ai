# Data

No real person's data is in this repository. Everything the tests and
evals read was written for them, and lives next to the code that reads
it.

The eval cases (graded answers, impostor guesses, twins, owners' reports
and answers) were written by the developer, except the photo
comparison's 28 owner reports (`lost_and_found_server/eval/photos/database/manifest.json`),
which Claude wrote from the owners' photos; Claude typed them into the
fixture files, which is why those commits carry its co-author line.

| Data | Where | What it is |
|---|---|---|
| Grading cases | `lost_and_found_server/test/fixtures/grade_cases.json` | 27 answers against sealed details, each labelled by the developer, 6 of them injection attempts |
| Impostor guesses | `lost_and_found_server/test/fixtures/impostor_cases.json` | 27 answers an impostor could give after seeing only the public listing, labelled by the developer; 3 are lucky guesses the rubric must accept, marked with a `note` |
| Search pairs and lookalikes | `lost_and_found_server/test/fixtures/match_pairs.json`, `match_lookalikes.json` | 12 made-up items with what their owners would say, and 17 items made to resemble them |
| Near-identical twins | `lost_and_found_server/test/fixtures/match_twins.json` | For each of the 12 items, another of the same kind, colour, brand and material, told apart only by sealed details |
| Owners' answers to claim questions | `lost_and_found_server/test/fixtures/claim_answers.json` | What each owner says to each question kind, in the words of their report, and one detail each gets wrong, written by the developer |
| Gemini's answers to those inputs | `lost_and_found_server/eval/recordings/` | Recorded on 10 December 2026, keyed by a hash of each request; embeddings stored as float32 |
| Eval results | `lost_and_found_server/eval/results/` | Counts per skill, and per-case rows from 10 December 2026 on |
| Walkthrough screenshots | `docs/walkthrough/` | The local demo with demo accounts and one water bottle belonging to the developer |

**Kept out on purpose**

- The photos used for the photo eval and the 15-item search check: the
  developer's own photos, and images from a third-party dataset that may
  not be redistributed. That is why the photo eval has no recording.
- Server passwords and the Gemini key (`lost_and_found_server/config/passwords.yaml`,
  `.env`), and the demo accounts' passwords. Templates with empty values
  are `lost_and_found_server/config/passwords.example.yaml` and
  `lost_and_found_server/.env.example`.
- Anything from a running database: items, claims, reports, accounts.

`scripts/verify.sh` (gate G0) fails if a secret file, a key-shaped string
or a campus email address other than the `you@` placeholder is tracked or
about to be added.
