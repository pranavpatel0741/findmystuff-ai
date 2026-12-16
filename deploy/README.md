# Deploying FindMyStuff AI to Azure

The hosted demo runs on Azure. It is set up once by `deploy/azure/setup.sh`.
After that, every merge to `main` is a release: the **Deploy to Azure**
workflow ships it. In the 4 releases watched, 0 of 5,514 requests failed
([reports/release-watch-*](../reports/)).

## What runs where

| Piece | Azure service | Size | About a month |
|---|---|---|---|
| Web app (Flutter, WebAssembly, behind nginx) | Container App `findmystuff-web` | 1 replica, always up while hosted (opens instantly) | ~$4 |
| API (Serverpod): app calls, live inbox, background jobs | Container App `findmystuff-api` | 0.25 vCPU, 0.5 GiB, 1 replica | ~$14 |
| Redis: live notices between servers, caches | Container App `findmystuff-redis`, internal only | 0.25 vCPU, 0.5 GiB | ~$6 |
| Assistants (MCP for staff, A2A for students) | Container App `findmystuff-agents` | sleeps when unused | ~$0–1 |
| Database migrations | Container Apps Job `findmystuff-migrate` | runs at each release | ~$0 |
| Records | PostgreSQL Flexible Server B1ms, 32 GB, TLS only, no public address | daily backups, 7 days | $0 for 12 months on Azure for Students, then ~$16 |
| Private network | Virtual network `findmystuff-vnet`: the apps' subnet and the database's private endpoint, each with its own rules, and a private DNS zone | | ~$0.50, plus ~$7 for the private endpoint |
| Photos | Blob Storage: `public` (blurred, readable by the app with CORS), `private` (sharp) | 7-day soft delete | <$0.50 |
| Images | Container Registry, Standard | | $0 for 12 months on Azure for Students |
| Secrets | Key Vault, read by the apps' managed identity | | ~$0 |
| Logs | Log Analytics, 30 days, 0.15 GB/day cap | | $0 (5 GB/month free) |

That's about **$32 a month**, so roughly 3 months on a $100 credit. The demo
can also be paused between uses (see below) for about $8 a month: the
private endpoint is billed by the hour either way.

**A private network.** The apps' environment (`findmystuff-vnet-env`) and
the database's private endpoint share a virtual network:
- the database's public access is off: it is reached only through its
  private endpoint (`findmystuff-db-endpoint`), its name resolves to that
  private address inside the network, only the apps' subnet reaches it, on
  port 5432, and every other connection is refused;
- the apps keep their public HTTPS addresses; only port 443 comes in from
  the internet;
- the apps sign in to the database as `findmystuff_app`, which reads and
  writes rows but can't create, change or drop tables. Only the
  migrations job uses the administrator. `deploy/db/app-login.sh` makes the
  login and checks it can't change tables; the local Docker stack uses the
  same script, and CI starts that stack to prove the server runs on it.

**No email.** The demo's accounts are made ahead of time
(`demoAccounts`), and sign-up and password reset are off (`signUpOpen` is
`false`): both would email a code. Notices reach people through the in-app
inbox only; `emailNotices` stays off.

**Several users at once.** The server keeps no per-person state in memory:
- records are in PostgreSQL;
- live inbox events go through Redis;
- daily caps are counted in the database.

So any replica can serve anyone. To scale out, run
`deploy/azure/rollback.sh` with `apiReplicas=2` or `3`, or pass it to the
workflow's deployment. The API then runs as `serverless`, and a
`findmystuff-worker` (monolith, no ingress) runs the background jobs.
Background jobs are claimed atomically from the database, and the retention
schedule is taken under a database lock, so nothing runs twice.

## First-time setup (once)

1. Install the tools and sign in. Azure for Students needs no card:
   ```bash
   brew install azure-cli
   ```
   ```bash
   az login
   ```
   ```bash
   gh auth login
   ```
2. Run the setup from the repository root. Add your own staff email if you
   want one:
   ```bash
   EXTRA_STAFF=you@northeastern.edu deploy/azure/setup.sh
   ```
   It does the following:
   - refuses any subscription that isn't Azure for Students (a university
     or company one would be billed for real money); set `AZ_SUBSCRIPTION`
     to pick yours;
   - checks the regions your subscription allows. Azure for Students allows
     only a few (here: Norway East, Belgium Central, Canada Central, West US,
     North Central US). The default is North Central US;
   - creates everything in `deploy/azure/core.bicep`;
   - generates the secrets and stores them in Key Vault, never printing
     them; the Gemini key comes from `lost_and_found_server/config/passwords.yaml`;
   - writes the demo accounts and their passwords to
     `deploy/azure/demo-accounts.local.md`, which is not committed;
   - copies the Redis and Postgres client images into the registry,
     pinned by digest;
   - makes the apps' own database login (the `findmystuff-db-setup` job);
   - sets the four GitHub repository variables the workflow signs in with.
3. Start the first release: **Actions → Deploy to Azure → Run workflow**.
   Or:
   ```bash
   gh workflow run deploy-azure.yml
   ```
   The run ends by printing the app, API and MCP addresses.

## Moving the first demo into the private network (once; done 14 December 2026)

The demo set up before 1 December 2026 ran in a public environment
(`findmystuff-env`) with a public database (`findmystuff-db-*`). The move
makes a new environment in the network and makes the same database
private with a private endpoint, so the data never moves. (The first plan
made a new private server and copied the data, but Azure had no capacity
for a new server in North Central US that day, at B1ms or B2s.) Do it once
the change that brings the network is on `main`:

```bash
az login
```
```bash
deploy/azure/move-to-private-network.sh
```

First, after you confirm, it deletes the old apps and environment: Azure
for Students allows one Container Apps environment per region, so the
private one can't be made while the old one exists (the first try, on 14
December 2026, stopped at `MaxNumberOfRegionalEnvironmentsInSubExceeded`
with nothing changed). The database and its data stay. Then it runs
`setup.sh` (the network, the new environment, the database's private
endpoint with its public access turned off, the apps' login) and starts a
release that makes the apps again in the new environment. **The web
address changes**: the release prints the new one. Nothing is deleted
without asking, and a run that stops can be started again: each step is
safe to repeat.

Then test everything, as below. Once it all works, remove what the move
left over (the database's old firewall rule, ignored once public access
is off, and the DNS zone made for the first plan):

```bash
deploy/azure/move-to-private-network.sh --clean-up
```

### Testing after the move

The release checks some of this itself: the API, the assistants, the web
app and its settings answer, the database refuses connections from the
internet, and gate G6 passes. Then, by hand, at the new address:

1. **Sign in** with a staff account and a student account from
   `deploy/azure/demo-accounts.local.md`: the data is still there, and
   the apps' login reads and writes through the private endpoint.
2. **Search** as a student, with a description and with a photo: listed
   items show with their blurred photos (Blob Storage and CORS).
3. **Claim** an item and answer its questions: grading reaches Gemini,
   and the claim shows in the desk's queue.
4. **Staff console**: open an item, its sharp photos and checks; log a new
   found item with 3 photos and watch it get listed (photo analysis and
   the background jobs).
5. **Release** the claim and hand it over with the pickup code.
6. **Assistants**: connect a staff assistant to `/mcp` with a token from
   the app (Profile → AI assistant for staff), and ask for the queue.
7. **The database is private:** this should fail to connect:
   ```bash
   nc -vz -w 5 "$(az postgres flexible-server list -g findmystuff --query "[?network.publicNetworkAccess=='Disabled'].fullyQualifiedDomainName | [0]" -o tsv)" 5432
   ```
8. **The app's login can't change tables:** the `findmystuff-db-setup` job's
   log ends with "can't change tables".

## Releases, with zero downtime

`.github/workflows/deploy-azure.yml`, on every push to `main`:

1. **Sign in.** It signs in to Azure with GitHub's OIDC token: a federated
   credential on the `findmystuff-deploy` identity, with no stored password.
2. **Images.** It builds the server and assistant images tagged with the
   commit and pushes them to the registry, failing if `passwords.yaml` is in
   the image.
3. **Migrations.** It runs the migrations job and waits for it. **Migrations
   must be additive**: add tables and columns, and drop old ones only in a
   later release. The running revision keeps working against the new
   schema.
4. **Apps.** It updates the apps to the new images. Each app runs one
   revision at a time, and a new revision gets traffic only after its
   startup and readiness checks pass (`GET /` answers 200 only when the
   database is reachable). Until then the old revision serves everyone.
   Open inbox connections move over by reconnecting within seconds.
5. **Web app.** The Flutter build (`--wasm`: WebAssembly, with a
   JavaScript fallback for older browsers) goes into the nginx image, which
   writes `config.json` at start-up with the API address and
   `signUp: false`. nginx compresses it, keeps browsers from caching an old
   build, and sends the cross-origin isolation headers that let the
   renderer draw on its own thread.
6. **Smoke test.** It checks the API, the assistants' `/health`, the web
   page, and that the database refuses connections from the internet.
7. **Gate G6.** `scripts/check_hosted.sh` checks the live site from
   outside: its `release.json` names this commit, sign-up is closed, and
   each of the 9 endpoints with sealed details that it lists refuses a
   caller who is not signed in. The report is in the run's summary. A release that fails it is
   marked failed.

To check a release for downtime, run
`scripts/watch_release.sh <web address>` before it starts: it asks the
site every 2 s, notes the moment the commit changes, and reports every
failed request.

A merge whose commit message contains `[skip ci]` runs no workflow at all,
so it is not released; release it with **Actions → Deploy to Azure → Run
workflow**. While the demo is up, merge without `[skip ci]`.

## Operating it

- **Roll back:**
  ```bash
  deploy/azure/rollback.sh <git commit>
  ```
  This runs that release's images again. Nothing is migrated back.
- **Pause** between demos: every app is turned off (nothing runs, and a
  visit doesn't wake it) and the database stops.
  ```bash
  deploy/azure/pause.sh
  ```
  **Resume** before the next one: the database, then each app.
  ```bash
  deploy/azure/resume.sh
  ```
  A paused database starts by itself after 7 days, which Azure requires.
  Merging to `main` while paused runs a release that stops at the
  migrations (the database is off): resume first.
- **Backups:** PostgreSQL keeps daily backups for 7 days. Restoring to a
  point in time makes a new server: Portal → the database → Restore. Point
  the apps at it by changing the host in `apps.bicep`, or rename the
  servers. Deleted photos stay recoverable for 7 days (Blob soft delete).
- **Logs:** Portal → `findmystuff-logs` → Logs, or:
  ```bash
  az containerapp logs show -g findmystuff -n findmystuff-api --follow
  ```
- **Costs:** budget alerts may not work on Azure for Students. Check
  Portal → Cost Management → Cost analysis on day 1, day 3, then weekly,
  and look for unexpected meters.
- **Remove everything:**
  ```bash
  az group delete -n findmystuff
  ```

## Accounts, demo data and the end-to-end check

Sign-up is closed, so every account comes from
`deploy/azure/demo.local.env`. Each account opens with a profile for its
role: staff see their desk, students see "Student". The People & desks
page (Profile, staff only) lists them, read-only.

- **Add an account** (needs `az login`; it changes the hosted demo):
  ```bash
  deploy/azure/add-account.sh someone@findmystuff.test student
  ```
  For staff, add the desk's name: `... staff "Snell Library desk"`. It
  adds the account to the env file and the passwords sheet, stores the
  settings in Key Vault and starts a new API revision, which takes over
  only once healthy. `--dry-run` shows the result and changes nothing. It
  refuses an account that is already there, an unknown desk, or a change
  that would drop an account the vault already has.
- **Demo items.** Make the photos once, from your own phone photos and
  two items from Wikimedia Commons (JPEG, at most 1600 px, all metadata
  stripped, never committed). The Commons photos are fetched by name and
  checked against their sha1; they are CC BY-SA 4.0, credited in
  [docs/PHOTO-CREDITS.md](../docs/PHOTO-CREDITS.md):
  ```bash
  deploy/azure/commons-photos.sh
  deploy/azure/demo-photos.sh ~/Desktop/Test_DATA
  ```
  Then fill the desks, through the app's own API (Gemini reads each photo
  at intake, a few cents):
  ```bash
  cd findmystuff_agents && dart run bin/seed_demo.dart --web <web address> --photos ../deploy/azure/demo-photos.local
  ```
  It logs four items at the Marino Center desk, two at the Snell Library
  desk (the AirPods and the umbrella) and two at the Curry Student Center
  desk (the bottle and the calculator), and leaves sam@ with two
  reports (one flagged as a new
  match) and a claim waiting in the Marino desk's queue. Run again, it adds
  nothing twice. When Gemini finds fewer than two private details on an
  item (on the hosted demo, the AirPods; locally, the wallet too), there
  are no questions to ask, so it stays unclaimable until the desk adds
  one from the item itself (the item's page, "Details staff add"), as a
  real desk would. sam@ may file 5 reports a day: the seeder files 2 and
  the end-to-end check 1.

  Add `--students` for the video's two students: priya@ reports the steel
  watch, claims it and answers, and the Marino desk releases it, so her
  pickup code waits; alex@ reports the brown wallet and sees it, left for
  the video to claim. `--claimant <email>` and `--seeker <email>` pick
  other students. If the claimant already has a claim on the watch, it
  files nothing new for them and only releases that claim if it waits
  for a decision.
- **End to end**, against the local Docker demo or the hosted one:
  ```bash
  scripts/e2e.sh <web address>
  ```
  It signs in as a desk and two students and drives the whole flow
  through the API: intake with Gemini reading the photos, a search with no
  photo, the questions graded, the owner's photo checked, a guess refused,
  release, pickup code and hand-over, the staff assistant over MCP, the
  campus agent over A2A, revoked tokens refused, and the sixth report of a
  day refused. It needs `e2e.student@findmystuff.test` (add it as above)
  or `-- --other <student>`; it closes only the reports it filed. A report
  goes in `reports/` and a row in `RUN_LOG.md`.
- **The demo, checked without changing it**, local or hosted:
  ```bash
  scripts/check_demo.sh <web address> [<accounts sheet>]
  ```
  It signs in with every account in the sheet and checks
  [docs/DEMO-ACCOUNTS.md](../docs/DEMO-ACCOUNTS.md):
  - roles;
  - each desk's staff;
  - what a student is refused;
  - each demo item at its desk;
  - the students' reports and claims.

  It reads only, and calls no model, so it needs no key and can be run
  as often as you like. A demo with empty desks skips the demo-data
  checks. A report goes in `reports/` and a row in `RUN_LOG.md`.

## Data and privacy notes

- **Sharp photos** live in the `private` container. Only the server's
  identity can read them, and only the desk holding an item gets them
  (I5). The storage account allows no account keys.
- **Blurred photos** live in the `public` container, which is public by
  design, the same as on the search page.
- **The database** has no public access: the apps reach it through a
  private endpoint in the environment's network, over TLS, with a
  28-character password kept in Key Vault.
- **Demo photos:** the Objectron photos used in local testing (demo items
  #12–#26) are licensed for local testing only. Never upload them to the
  hosted demo; log real items with your own photos.

## Running everything in Docker locally

The same images as Azure, on one machine: PostgreSQL, Redis, the
migrations, the API in production mode, the assistants and the web app
(`deploy/local/compose.yaml`). Good for trying a release before a demo.

```bash
deploy/local/up.sh
```

- It makes the stack's secrets once and keeps them in `deploy/local/.env`
  (never committed), takes the Gemini key from `config/passwords.yaml`, and
  creates the same demo accounts as on Azure
  (`deploy/azure/demo-accounts.local.md`).
- It builds the web app and the images from the code as it is, so running it
  again just before a demo updates everything to the latest code.
- `--with-demo-data` also copies the local development database
  (`findmystuff_demo`, items with photos) in. Its Objectron photos are for
  local testing only.
- The app is at http://localhost:3080, the API at http://localhost:8080 and
  the assistants at http://localhost:8095/mcp. Stop it with
  `docker compose -f deploy/local/compose.yaml down` (data is kept).

## Running locally for development

See the repository README. Locally, photos stay in the database, Redis runs
in `docker compose`, and sign-up is open (codes are logged in development).
