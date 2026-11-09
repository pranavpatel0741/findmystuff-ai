#!/usr/bin/env bash
# Deploys FindMyStuff AI to Google Cloud Run: builds the three images, applies
# database migrations, then rolls out the API, the web app and the assistant
# adapters. Run by .github/workflows/deploy-cloudrun.yml; can also be run by
# hand with gcloud and docker signed in. See deploy/README.md for the one-time
# setup (project, Cloud SQL, Artifact Registry, secrets).
#
# Required environment:
#   GCP_PROJECT_ID   GCP_REGION   ARTIFACT_REPO   CLOUDSQL_CONN   RUNTIME_SA_EMAIL
# Optional:
#   API_SERVICE (default findmystuff-api)    WEB_SERVICE (findmystuff-web)
#   AGENTS_SERVICE (findmystuff-agents)      MIGRATE_JOB (findmystuff-migrate)
#   API_PUBLIC_HOST / WEB_PUBLIC_URL / AGENTS_PUBLIC_URL  for custom domains;
#                    otherwise the Cloud Run URLs are used
#   DB_USER          overrides the database user in config/production.yaml
#   TAG              image tag (default: the git commit)
#   SKIP_BUILD=1     reuse images already pushed with TAG
set -euo pipefail

: "${GCP_PROJECT_ID:?}" "${GCP_REGION:?}" "${ARTIFACT_REPO:?}"
: "${CLOUDSQL_CONN:?}" "${RUNTIME_SA_EMAIL:?}"
API_SERVICE="${API_SERVICE:-findmystuff-api}"
WEB_SERVICE="${WEB_SERVICE:-findmystuff-web}"
AGENTS_SERVICE="${AGENTS_SERVICE:-findmystuff-agents}"
MIGRATE_JOB="${MIGRATE_JOB:-findmystuff-migrate}"
TAG="${TAG:-$(git rev-parse --short HEAD)}"
TAG="${TAG:0:12}"
REGISTRY="${GCP_REGION}-docker.pkg.dev/${GCP_PROJECT_ID}/${ARTIFACT_REPO}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

gcloud_run() { gcloud run "$@" --project "$GCP_PROJECT_ID" --region "$GCP_REGION"; }
url_of() { gcloud_run services describe "$1" --format='value(status.url)'; }

# Secrets the server reads at start-up, from Secret Manager (name:version).
# Every secret named here must exist; deploy/README.md lists how to create them.
SERVER_SECRETS="SERVERPOD_PASSWORD_database=sp-db-password:latest"
SERVER_SECRETS+=",SERVERPOD_PASSWORD_serviceSecret=sp-service-secret:latest"
SERVER_SECRETS+=",SERVERPOD_PASSWORD_emailSecretHashPepper=sp-email-pepper:latest"
SERVER_SECRETS+=",SERVERPOD_PASSWORD_jwtHmacSha512PrivateKey=sp-jwt-private:latest"
SERVER_SECRETS+=",SERVERPOD_PASSWORD_jwtRefreshTokenHashPepper=sp-jwt-pepper:latest"
SERVER_SECRETS+=",SERVERPOD_PASSWORD_serverSideSessionKeyHashPepper=sp-agent-token-pepper:latest"
SERVER_SECRETS+=",SERVERPOD_PASSWORD_geminiApiKey=sp-gemini-api-key:latest"
SERVER_SECRETS+=",SERVERPOD_PASSWORD_adminEmails=sp-admin-emails:latest"
SERVER_SECRETS+=",SERVERPOD_PASSWORD_desks=sp-desks:latest"
SERVER_SECRETS+=",SERVERPOD_PASSWORD_googleMapsApiKey=sp-google-maps-key:latest"
# Email (verification codes, re-match alerts) is optional: set SMTP_SECRETS=1
# once the sp-smtp-* secrets exist.
if [[ "${SMTP_SECRETS:-}" == 1 ]]; then
  for name in HOST PORT USERNAME PASSWORD FROM SSL ALLOW_INSECURE; do
    lower=$(echo "$name" | tr '[:upper:]_' '[:lower:]-')
    SERVER_SECRETS+=",SERVERPOD_PASSWORD_SMTP_${name}=sp-smtp-${lower}:latest"
  done
fi

SERVER_ENV="SERVERPOD_RUN_MODE=production,SERVERPOD_LOGGING_MODE=normal"
if [[ -n "${DB_USER:-}" ]]; then
  SERVER_ENV+=",SERVERPOD_DATABASE_USER=${DB_USER}"
fi

echo "==> Images ${REGISTRY}/{server,agents,web}:${TAG}"
if [[ "${SKIP_BUILD:-}" != 1 ]]; then
  gcloud auth configure-docker "${GCP_REGION}-docker.pkg.dev" --quiet
  docker build -t "${REGISTRY}/server:${TAG}" "${ROOT}/lost_and_found_server"
  docker build -f "${ROOT}/findmystuff_agents/Dockerfile" \
    -t "${REGISTRY}/agents:${TAG}" "${ROOT}"
  (cd "${ROOT}/lost_and_found_flutter" &&
    flutter pub get &&
    flutter build web --release --pwa-strategy=none)
  docker build -t "${REGISTRY}/web:${TAG}" "${ROOT}/lost_and_found_flutter"
  for image in server agents web; do
    docker push "${REGISTRY}/${image}:${TAG}"
  done
fi

echo "==> Migrations (Cloud Run Job ${MIGRATE_JOB})"
gcloud_run jobs deploy "$MIGRATE_JOB" \
  --image "${REGISTRY}/server:${TAG}" \
  --service-account "$RUNTIME_SA_EMAIL" \
  --set-cloudsql-instances "$CLOUDSQL_CONN" \
  --set-env-vars "${SERVER_ENV},SERVERPOD_SERVER_ROLE=maintenance,SERVERPOD_APPLY_MIGRATIONS=true" \
  --set-secrets "$SERVER_SECRETS" \
  --max-retries 0 --task-timeout 10m
gcloud_run jobs execute "$MIGRATE_JOB" --wait

echo "==> API (${API_SERVICE}): one always-on instance runs the background jobs"
# monolith = API + background jobs (photo analysis, re-matching, retention).
# CPU stays allocated between requests so those jobs run; one instance so
# each job runs once.
API_ENV="${SERVER_ENV},SERVERPOD_SERVER_ROLE=monolith"
if [[ -n "${API_PUBLIC_HOST:-}" ]]; then
  API_ENV+=",SERVERPOD_API_SERVER_PUBLIC_HOST=${API_PUBLIC_HOST}"
fi
gcloud_run deploy "$API_SERVICE" \
  --image "${REGISTRY}/server:${TAG}" \
  --service-account "$RUNTIME_SA_EMAIL" \
  --add-cloudsql-instances "$CLOUDSQL_CONN" \
  --set-env-vars "$API_ENV" \
  --set-secrets "$SERVER_SECRETS" \
  --min-instances 1 --max-instances 1 --no-cpu-throttling \
  --allow-unauthenticated
API_URL="$(url_of "$API_SERVICE")"
if [[ -z "${API_PUBLIC_HOST:-}" ]]; then
  # Photo links are built from the public host: point it at the service.
  gcloud_run services update "$API_SERVICE" \
    --update-env-vars "SERVERPOD_API_SERVER_PUBLIC_HOST=${API_URL#https://}"
else
  API_URL="https://${API_PUBLIC_HOST}"
fi

echo "==> Web app (${WEB_SERVICE})"
gcloud_run deploy "$WEB_SERVICE" \
  --image "${REGISTRY}/web:${TAG}" \
  --set-env-vars "API_URL=${API_URL}/" \
  --allow-unauthenticated
WEB_URL="${WEB_PUBLIC_URL:-$(url_of "$WEB_SERVICE")}"

echo "==> Assistant adapters (${AGENTS_SERVICE}): MCP for staff, A2A for students"
AGENTS_ENV="FINDMYSTUFF_URL=${API_URL}/,FINDMYSTUFF_APP_URL=${WEB_URL}/"
if [[ -n "${AGENTS_PUBLIC_URL:-}" ]]; then
  AGENTS_ENV+=",AGENTS_PUBLIC_URL=${AGENTS_PUBLIC_URL}"
fi
gcloud_run deploy "$AGENTS_SERVICE" \
  --image "${REGISTRY}/agents:${TAG}" \
  --set-env-vars "$AGENTS_ENV" \
  --allow-unauthenticated
AGENTS_URL="${AGENTS_PUBLIC_URL:-$(url_of "$AGENTS_SERVICE")}"
if [[ -z "${AGENTS_PUBLIC_URL:-}" ]]; then
  # The agent card says where to call: its own Cloud Run URL.
  gcloud_run services update "$AGENTS_SERVICE" \
    --update-env-vars "AGENTS_PUBLIC_URL=${AGENTS_URL}"
fi

echo
echo "API     ${API_URL}"
echo "App     ${WEB_URL}"
echo "MCP     ${AGENTS_URL}/mcp"
echo "A2A     ${AGENTS_URL}/.well-known/agent-card.json"
