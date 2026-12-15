#!/usr/bin/env bash
# Runs the whole app in Docker on this machine, from the same images as
# Azure (deploy/local/compose.yaml), with the latest code: builds the web
# app, then the images, then starts everything. Run it again to update.
#
#   deploy/local/up.sh                   build and start (or update)
#   deploy/local/up.sh --with-demo-data  also copy the local demo database
#                                        (lost_and_found_server's
#                                        findmystuff_demo) in, replacing
#                                        what the stack holds
#   docker compose -f deploy/local/compose.yaml down   stop (data is kept)
#
# Secrets are made once and kept in deploy/local/.env (never committed or
# printed). The Gemini key comes from lost_and_found_server/config/
# passwords.yaml; the demo accounts are the same as on Azure
# (deploy/azure/demo-accounts.local.md lists who signs in with what).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
ENV="$HERE/.env"
COMPOSE=(docker compose -f "$HERE/compose.yaml")

random() { openssl rand -base64 48 | tr -d '/+=\n' | head -c "$1"; }
# A setting from .env, made once.
keep_or_new() { # name length
  grep -q "^$1=" "$ENV" 2>/dev/null || printf '%s=%s\n' "$1" "$(random "$2")" >>"$ENV"
}
value() { sed -n "s/^$1=//p" "$ENV" | head -1; }
# A setting from .env, written again each run.
set_value() { # name value
  local tmp; tmp="$(mktemp)"
  grep -v "^$1=" "$ENV" >"$tmp" || true
  printf '%s=%s\n' "$1" "$2" >>"$tmp"
  mv "$tmp" "$ENV"
}

echo "==> Secrets in deploy/local/.env"
# Readable by you only; the rest of the build keeps normal permissions, so
# nginx can serve what it builds.
(umask 077 && touch "$ENV")
chmod 600 "$ENV"
keep_or_new DB_PASSWORD 28
# The API's own login, which can't change tables (deploy/db/app-login.sh).
keep_or_new DB_APP_PASSWORD 28
keep_or_new REDIS_PASSWORD 32
keep_or_new SERVERPOD_PASSWORD_serviceSecret 32
# Passwords are hashed with this pepper. Take development's, so accounts in
# the local development database (copied in by --with-demo-data) sign in
# here too; otherwise make one.
dev_pepper="$(awk '/^development:/{d=1; next} /^[^[:space:]]/{d=0}
  d && /emailSecretHashPepper:/{sub(/^[^:]*:[[:space:]]*/, ""); gsub(/["'"'"']/, ""); print; exit}' \
  "$ROOT/lost_and_found_server/config/passwords.yaml" 2>/dev/null || true)"
if [[ -n "$dev_pepper" ]]; then
  set_value SERVERPOD_PASSWORD_emailSecretHashPepper "$dev_pepper"
else
  keep_or_new SERVERPOD_PASSWORD_emailSecretHashPepper 32
fi
keep_or_new SERVERPOD_PASSWORD_jwtHmacSha512PrivateKey 64
keep_or_new SERVERPOD_PASSWORD_jwtRefreshTokenHashPepper 32
keep_or_new SERVERPOD_PASSWORD_serverSideSessionKeyHashPepper 32
set_value SERVERPOD_PASSWORD_database "$(value DB_PASSWORD)"
set_value SERVERPOD_PASSWORD_redis "$(value REDIS_PASSWORD)"

# No passwords.yaml (a fresh clone) is fine: the app runs without a key.
gemini="$(sed -nE "s/^[[:space:]]*geminiApiKey:[[:space:]]*['\"]?([^'\"[:space:]]+)['\"]?.*/\1/p" \
  "$ROOT/lost_and_found_server/config/passwords.yaml" 2>/dev/null | head -1 || true)"
if [[ -n "$gemini" ]]; then
  set_value SERVERPOD_PASSWORD_geminiApiKey "$gemini"
else
  echo "    No geminiApiKey in config/passwords.yaml: photos won't be read." >&2
fi

# The same desks and demo accounts as on Azure.
demo="$ROOT/deploy/azure/demo.local.env"
[[ -f "$demo" ]] || cp "$ROOT/deploy/azure/demo.example.env" "$demo"
python3 -I "$ROOT/deploy/azure/demo_accounts.py" "$demo" \
  "$ROOT/deploy/azure/demo-accounts.local.md" "${EXTRA_STAFF:-}" >/dev/null
set_value SERVERPOD_PASSWORD_desks "$(cat "$demo.desks")"
set_value SERVERPOD_PASSWORD_adminEmails "$(cat "$demo.admins")"
set_value SERVERPOD_PASSWORD_demoAccounts "$(cat "$demo.accounts")"
rm -f "$demo.desks" "$demo.admins" "$demo.accounts"
echo "    Demo accounts and passwords: deploy/azure/demo-accounts.local.md"

echo "==> Web app (WebAssembly, with a JavaScript fallback)"
(cd "$ROOT/lost_and_found_flutter" && flutter build web --release --wasm --pwa-strategy=none >/dev/null)

echo "==> Images"
"${COMPOSE[@]}" --env-file "$ENV" build

if [[ "${1:-}" == "--with-demo-data" ]]; then
  echo "==> Demo data from the local findmystuff_demo database"
  "${COMPOSE[@]}" --env-file "$ENV" up -d --wait postgres
  "${COMPOSE[@]}" --env-file "$ENV" stop api migrate db-setup >/dev/null 2>&1 || true
  docker exec lost_and_found_server-postgres-1 \
    pg_dump -U postgres -Fc --no-owner findmystuff_demo |
    "${COMPOSE[@]}" --env-file "$ENV" exec -T postgres \
      pg_restore -U findmystuff -d findmystuff --no-owner --clean --if-exists
fi

echo "==> Starting"
"${COMPOSE[@]}" --env-file "$ENV" up -d --remove-orphans
for _ in $(seq 1 60); do
  curl -fsS http://localhost:8080/ >/dev/null 2>&1 && break
  sleep 2
done
if ! curl -fsS http://localhost:8080/ >/dev/null; then
  echo "    The API did not come up: docker compose -f deploy/local/compose.yaml logs api" >&2
  exit 1
fi
echo "    API        http://localhost:8080 (up)"
echo "    App        http://localhost:3080"
echo "    Assistants http://localhost:8095/mcp"
