# Agent checks and evals

Run these from `lost_and_found_server/`. The key comes from `GEMINI_API_KEY`
(or `geminiApiKey` in `config/passwords.yaml` for the readiness check).

| Command | What it tells you |
|---|---|
| `dart run bin/check_gemini.dart` | The key works, billing is active, and every configured model exists. Run before a demo or deploy. |
| `dart run bin/eval_grade.dart` | The grader against 22 labelled answers (≥3 per question kind), including 6 attempts to talk it into "consistent". |
| `dart run bin/eval_match.dart` | Search still finds every owner's item when one detail is misremembered (72 checks). |
| `dart run bin/eval_intake_vision.dart <photos> <out>` | Photo analysis on real items: at least 3 distinguishing details each, plus blurred images for the human blur test. |

`eval_grade` and `eval_intake_vision` save a report per run in
`eval/results/<agent>-<time>.json`: passed/total for each skill
(`name@version`), and tokens per call. Each run is compared with the last one;
if any skill passes fewer cases than before, the command says which and exits
with code 1. Commit the reports so changes to skills have a history.

Model names default to the ones in `GeminiModels`
(`lib/src/services/agents/gemini_client.dart`) and can be overridden with
`GEMINI_VISION_MODEL`, `GEMINI_GRADE_MODEL` and `GEMINI_EMBEDDING_MODEL`. On
the server, set `geminiVisionModel`, `geminiGradeModel` and
`geminiEmbeddingModel` in the passwords instead.

## The photo set for `eval_intake_vision`

One folder per real found item, 3–5 photos each, taken the way a finder
would on a phone:

```
photos/
  backpack-navy/      1.jpg 2.jpg 3.jpg  category.txt   ← "Bag/Backpack"
  keys-red-opener/    1.jpg 2.jpg 3.jpg  category.txt   ← "Keys"
  phone-clear-case/   ...                category.txt   ← "Phone"
```

`category.txt` holds the category tap exactly as the app shows it
(Electronics, Wallet/Purse, Keys, Phone, Jewelry, Documents, Bag/Backpack,
Clothing, Other). Aim for at least two items per category so every skill is
measured. Don't include real people's names or ID numbers you don't have
permission to use; a frame with a legible name is fine for testing the
personal-details flag if it's your own.

## Skills

The instructions each agent receives live in `skills/<name>/SKILL.md` (open
Agent Skills format). Change a skill's body, bump its `version`, and run the
eval for that agent: the report shows the new version next to the old one.
