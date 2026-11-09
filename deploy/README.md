# Deploying FindMyStuff AI to Google Cloud Run

One script, `deploy/cloud-run.sh`, does a full deploy: it builds the three
images, applies database migrations as a one-off job, then rolls out the
three services. The **Deploy to Cloud Run** GitHub workflow runs it by hand
(Actions → Deploy to Cloud Run → Run workflow). The setup below is needed
once per Google Cloud project.

## What runs where

| Service | Image | What it is |
|---|---|---|
| `findmystuff-api` | `lost_and_found_server` | The Serverpod API **and** the background jobs (photo analysis and listing, re-matching, retention). One always-on instance with CPU always allocated, so the jobs run between requests and run once. |
| `findmystuff-web` | `lost_and_found_flutter` | The Flutter web app behind nginx. `API_URL` is written into the app's `config.json` at start-up, so one image works in any environment. |
| `findmystuff-agents` | `findmystuff_agents` | MCP for staff assistants, A2A for students' campus agents. Holds no secrets. |
| `findmystuff-migrate` (job) | `lost_and_found_server` | Applies pending migrations and exits; runs before every rollout. |

All three services are public on HTTPS: the app and the API are used from
browsers and phones, and the assistant endpoints check every caller's own
token.

## One-time setup

Replace the values in angle brackets.

```bash
PROJECT=<project-id>
REGION=us-central1
gcloud config set project $PROJECT
gcloud services enable run.googleapis.com sqladmin.googleapis.com \
  artifactregistry.googleapis.com secretmanager.googleapis.com \
  iamcredentials.googleapis.com
```

**Images.** `gcloud artifacts repositories create findmystuff --repository-format=docker --location=$REGION`

**Database.** A Cloud SQL for PostgreSQL 16 instance with automated backups
on, a database `lost-and-found` and a user for the app. Its connection
name (`<project>:<region>:<instance>`) is `CLOUDSQL_CONN`. The server
connects through the Cloud SQL socket as set in
`lost_and_found_server/config/production.yaml`; set the `DB_USER` variable
if your user differs from the one there.

**Runtime service account** (what the services and the job run as):

```bash
gcloud iam service-accounts create findmystuff-run
RUN_SA=findmystuff-run@$PROJECT.iam.gserviceaccount.com
for role in roles/cloudsql.client roles/secretmanager.secretAccessor; do
  gcloud projects add-iam-policy-binding $PROJECT --member serviceAccount:$RUN_SA --role $role
done
```

**Deployer** (GitHub Actions through Workload Identity Federation): a
service account with `roles/run.admin`, `roles/artifactregistry.writer`, and
`roles/iam.serviceAccountUser` on the runtime account, plus a workload
identity pool and provider trusting this repository.

**Secrets** (Secret Manager). Create each one with
`printf '%s' "<value>" | gcloud secrets create <name> --data-file=-`:

| Secret | Server setting | Value |
|---|---|---|
| `sp-db-password` | `database` | The database user's password |
| `sp-service-secret` | `serviceSecret` | `openssl rand -base64 32` |
| `sp-email-pepper` | `emailSecretHashPepper` | `openssl rand -base64 32` |
| `sp-jwt-private` | `jwtHmacSha512PrivateKey` | `openssl rand -base64 64` |
| `sp-jwt-pepper` | `jwtRefreshTokenHashPepper` | `openssl rand -base64 32` |
| `sp-agent-token-pepper` | `serverSideSessionKeyHashPepper` | `openssl rand -base64 32` (turns on assistant access) |
| `sp-gemini-api-key` | `geminiApiKey` | A Gemini API key with billing |
| `sp-admin-emails` | `adminEmails` | Staff emails, comma separated |
| `sp-desks` | `desks` | Each desk and its staff, e.g. `Marino Center front desk = a@uni.edu, b@uni.edu; Snell Library desk = c@uni.edu`. Staff log items at their desk and act only on the items it holds. |
| `sp-google-maps-key` | `googleMapsApiKey` | For address autocomplete in profiles |

Optional, for email (verification codes, "new possible match" alerts): the
`sp-smtp-host`, `-port`, `-username`, `-password`, `-from`, `-ssl` and
`-allow-insecure` secrets, then set the `SMTP_SECRETS` variable to `1`.
Optional server settings without secrets: `geminiVisionModel`,
`geminiGradeModel`, `geminiEmbeddingModel`, `geminiVisionResolution`,
`geminiVisionThinking` and `agentShareSealedDetail` can be added as
`SERVERPOD_PASSWORD_<name>` environment variables (what the Gemini ones
cost: `lost_and_found_server/eval/README.md`).

Changing a hash pepper invalidates what it protects: sign-ins for the JWT
pepper, assistant tokens for `sp-agent-token-pepper`.

**GitHub repository variables** (Settings → Secrets and variables →
Actions → Variables), and an environment named `production` (add required
reviewers there to approve each deploy):

| Variable | Example |
|---|---|
| `GCP_PROJECT_ID` | `findmystuff-prod` |
| `GCP_REGION` | `us-central1` |
| `ARTIFACT_REPO` | `findmystuff` |
| `CLOUDSQL_CONN` | `findmystuff-prod:us-central1:findmystuff` |
| `RUNTIME_SA_EMAIL` | `findmystuff-run@findmystuff-prod.iam.gserviceaccount.com` |
| `WIF_PROVIDER` | `projects/123/locations/global/workloadIdentityPools/github/providers/github` |
| `WIF_SERVICE_ACCOUNT` | the deployer service account |
| `CLOUD_RUN_API_SERVICE` | optional, default `findmystuff-api` |
| `API_PUBLIC_HOST`, `WEB_PUBLIC_URL`, `AGENTS_PUBLIC_URL` | optional, for custom domains; otherwise the Cloud Run URLs are used |
| `DB_USER`, `SMTP_SECRETS` | optional, see above |

## Deploy

Run the workflow. It prints the four addresses at the end:

```
API     https://findmystuff-api-….run.app
App     https://findmystuff-web-….run.app
MCP     https://findmystuff-agents-….run.app/mcp
A2A     https://findmystuff-agents-….run.app/.well-known/agent-card.json
```

Then check, in this order:

1. `curl <API>/` answers (Serverpod's health route).
2. Sign up in the app with an email on `sp-admin-emails` and `sp-desks`;
   the staff console appears, showing your desk.
3. Log a found item with photos from the staff console; within a minute it
   is listed with a
   blurred photo (the background job ran). If it stays "not yet listed",
   check the API logs for Gemini errors, and run
   `GEMINI_API_KEY=… dart run bin/check_gemini.dart` locally.
4. `curl <A2A card URL>` returns the agent card.

## Rolling back

Each deploy is a new Cloud Run revision:
`gcloud run services update-traffic findmystuff-api --to-revisions <previous>=100`
(likewise for the web and agents services). Migrations only move forward,
so restore from the Cloud SQL backup if a migration itself must be undone;
every migration so far only adds tables and columns.

## Growing past one instance

The API runs as one instance because the background jobs run inside it.
To scale the API out, run it with `SERVERPOD_SERVER_ROLE=serverless` and as
many instances as needed, and run the same image as a Cloud Run job with
`SERVERPOD_SERVER_ROLE=maintenance` every minute from Cloud Scheduler to
process the background jobs.
