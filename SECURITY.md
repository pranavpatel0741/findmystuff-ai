# Security policy

## Reporting a vulnerability

Please don't open a public issue for a security problem. Report it
privately instead:

- **GitHub private report:** [open a draft security advisory](https://github.com/pranavpatel0741/findmystuff-ai/security/advisories/new)
  (where the repository allows it), or
- **a private message to the maintainer** on GitHub:
  [github.com/pranavpatel0741](https://github.com/pranavpatel0741).

Say what you found, how to reproduce it, and what it lets someone do. You
will get an answer within 7 days, and a fix or a plan within 30. Reports
are credited in the advisory unless you'd rather not be named. Please give
us that time before you disclose the vulnerability publicly.

## Supported versions

Only the `main` branch, and the hosted demo built from it, get fixes.

## What matters most

The design rests on six promises, in the README's
[Why you can believe it](README.md#why-you-can-believe-it). A report that
breaks one is the most valuable kind:

- a sealed detail of an item (what identifies it) reaching an owner,
  another desk or an assistant;
- a claim released without a person signing it, or passing without the
  required answers;
- claimant text changing what the grader or another agent decides
  (prompt injection);
- a sharp photo, or a photo's metadata, leaving the server;
- one person's token or session acting as someone else.

## Out of scope

- Floods of requests against the demo, which runs on student credit.
- Findings that need a stolen session or a compromised device.
- Automated scanner output with no working impact.

## How the project checks itself

On every pull request, CI runs the Dart and Flutter analyzers, about 1,250
tests, a secret scan over the history, Semgrep, and zizmor over the
workflows. Dependabot proposes updates to packages, actions and base
images every week.
