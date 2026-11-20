#!/usr/bin/env bash
# First-time setup of FindMyStuff AI on Azure. Run once from the repository
# root after `az login` (and `gh auth login` for the GitHub settings):
#
#   deploy/azure/setup.sh
#
# Creates the resource group and everything in core.bicep, puts every secret
# in Key Vault (generated here, or read from local files, never printed),
# copies the Redis image into the registry, and gives GitHub what the Deploy
# to Azure workflow needs to sign in without a password. Running it again is
# safe: existing secrets are kept, so nobody is signed out.
#
# Settings (environment):
#   AZ_SUBSCRIPTION (Azure for Students)   AZ_RG (findmystuff)
#   AZ_LOCATION (northcentralus, one the student offer allows)
#   EXTRA_STAFF           your own email, made Marino staff in the demo
set -euo pipefail

SUBSCRIPTION="${AZ_SUBSCRIPTION:-Azure for Students}"
RG="${AZ_RG:-findmystuff}"
LOCATION="${AZ_LOCATION:-northcentralus}"
PREFIX=findmystuff
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
umask 077

command -v az >/dev/null || { echo "Install the Azure CLI first: brew install azure-cli" >&2; exit 1; }
az account show >/dev/null 2>&1 || { echo "Sign in first: az login" >&2; exit 1; }
REPO="$(git -C "$ROOT" remote get-url findmystuff 2>/dev/null | sed -E 's#.*github.com[:/]##; s#\.git$##')"
REPO="${REPO:-pranavpatel0741/findmystuff-ai}"
# The token subject GitHub sends for this repository: newer repositories use
# immutable ids (repo:owner@id/name@id), so ask GitHub instead of guessing.
SUBJECT_PREFIX="$(gh api "repos/$REPO/actions/oidc/customization/sub" --jq .sub_claim_prefix 2>/dev/null || true)"
SUBJECT_PREFIX="${SUBJECT_PREFIX:-repo:$REPO}"

# Only the subscription meant for this: a university or company one would
# be billed for real money.
az account set --subscription "$SUBSCRIPTION"
sub_id="$(az account show --query id -o tsv)"
offer="$(az rest --method get --url "https://management.azure.com/subscriptions/$sub_id?api-version=2020-01-01" \
  --query subscriptionPolicies.quotaId -o tsv)"
echo "==> Subscription: $(az account show --query name -o tsv) ($offer)"
if [[ "$offer" != AzureForStudents* && "${ALLOW_ANY_SUBSCRIPTION:-}" != 1 ]]; then
  echo "    Not an Azure for Students subscription: refusing. Set AZ_SUBSCRIPTION," >&2
  echo "    or ALLOW_ANY_SUBSCRIPTION=1 if you mean to pay for this one." >&2
  exit 1
fi
allowed="$(az policy assignment list --query "[?contains(displayName, 'region')].parameters.listOfAllowedLocations.value" -o tsv 2>/dev/null || true)"
if [[ -n "$allowed" ]]; then
  echo "    This subscription allows these regions: $(echo $allowed | tr '\n' ' ')"
  echo "$allowed" | grep -qw "$LOCATION" || {
    echo "    $LOCATION is not one of them: set AZ_LOCATION to one that is." >&2
    exit 1
  }
fi

echo "==> Resource providers"
for p in Microsoft.App Microsoft.OperationalInsights Microsoft.ContainerRegistry \
  Microsoft.KeyVault Microsoft.DBforPostgreSQL Microsoft.Storage \
  Microsoft.ManagedIdentity; do
  az provider register --namespace "$p" -o none
done

echo "==> Resource group $RG in $LOCATION"
az group create -n "$RG" -l "$LOCATION" -o none

secret_file() { local f; f="$(mktemp)"; cat >"$f"; echo "$f"; }
# No trailing newline: the value is used exactly as stored.
random() { openssl rand -base64 48 | tr -d '/+=\n' | head -c "$1"; }

# The database password: kept from an earlier run, otherwise new.
vault="$(az keyvault list -g "$RG" --query "[0].name" -o tsv 2>/dev/null || true)"
db_file="$(mktemp)"
params=""
trap 'rm -f "$db_file" "$params"' EXIT
if [[ -n "$vault" ]] && az keyvault secret show --vault-name "$vault" -n db-password \
    --query value -o tsv 2>/dev/null | tr -d '\n' >"$db_file" && [[ -s "$db_file" ]]; then
  echo "    Keeping the database password in Key Vault"
else
  printf '%sAa1' "$(random 28)" >"$db_file"
fi

echo "==> Core resources (a few minutes the first time)"
me="$(az ad signed-in-user show --query id -o tsv)"
params="$(mktemp)"
python3 -I - "$db_file" "$me" "$REPO" "$SUBJECT_PREFIX" >"$params" <<'EOF'
import json, sys
db, me, repo, prefix = sys.argv[1:5]
print(json.dumps({"$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
  "contentVersion": "1.0.0.0", "parameters": {
  "dbPassword": {"value": open(db).read().strip()}, "adminObjectId": {"value": me},
  "githubRepo": {"value": repo}, "githubSubjectPrefix": {"value": prefix}}}))
EOF
az deployment group create -g "$RG" -n core -f "$HERE/core.bicep" -p "@$params" -o none
rm -f "$params"
out() { az deployment group show -g "$RG" -n core --query "properties.outputs.$1.value" -o tsv; }
vault="$(out vault)"
registry="$(out registry)"

echo "==> Secrets in Key Vault $vault"
# Role assignments take a minute to reach Key Vault.
for i in $(seq 1 30); do
  az keyvault secret list --vault-name "$vault" -o none 2>/dev/null && break
  sleep 10
done
put() { # name file
  az keyvault secret set --vault-name "$vault" -n "$1" --file "$2" -o none
  rm -f "$2"
}
keep_or_new() { # name length
  if ! az keyvault secret show --vault-name "$vault" -n "$1" -o none 2>/dev/null; then
    put "$1" "$(random "$2" | secret_file)"
  fi
}
put db-password "$db_file"
keep_or_new redis-password 32
keep_or_new service-secret 32
keep_or_new email-pepper 32
keep_or_new jwt-private 64
keep_or_new jwt-pepper 32
keep_or_new session-pepper 32

# The Gemini key, from the local passwords file.
gemini="$(mktemp)"
sed -nE "s/^[[:space:]]*geminiApiKey:[[:space:]]*['\"]?([^'\"[:space:]]+)['\"]?.*/\1/p" \
  "$ROOT/lost_and_found_server/config/passwords.yaml" | head -1 | tr -d '\n' >"$gemini"
if [[ -s "$gemini" ]]; then put gemini-key "$gemini"; else
  rm -f "$gemini"
  echo "    No geminiApiKey in config/passwords.yaml: set the gemini-key secret by hand." >&2
fi

# Desks and the demo's ready-made accounts.
local_env="$HERE/demo.local.env"
[[ -f "$local_env" ]] || cp "$HERE/demo.example.env" "$local_env"
python3 -I - "$local_env" "$HERE/demo-accounts.local.md" "${EXTRA_STAFF:-}" <<'EOF' >/dev/null
import re, secrets, string, sys
env_path, sheet_path, extra = sys.argv[1:4]
text = open(env_path).read()
def value(key):
    m = re.search(key + r'="(.*?)"', text, re.S)
    return m.group(1).strip() if m else ''
desks = value('DESKS').splitlines()
if extra:
    desks[0] = desks[0].rstrip() + ', ' + extra.strip()
staff = [e.strip().lower() for d in desks for e in d.split('=', 1)[1].split(',') if e.strip()]
students = value('STUDENTS').split()
known = dict(re.findall(r'^(\S+@\S+) (\S+)$', value('PASSWORDS'), re.M))
def password():
    alphabet = string.ascii_letters + string.digits
    return ''.join(secrets.choice(alphabet) for _ in range(14)) + 'Aa9!'
accounts = {e: known.get(e) or password() for e in staff + students}
passwords = '\n'.join(f'{e} {p}' for e, p in accounts.items())
text = re.sub(r'\n?PASSWORDS=".*?"\n?', '\n', text, flags=re.S).rstrip() + f'\n\nPASSWORDS="{passwords}"\n'
open(env_path, 'w').write(text)
open(env_path + '.desks', 'w').write('; '.join(d.strip() for d in desks))
open(env_path + '.admins', 'w').write(', '.join(staff))
open(env_path + '.accounts', 'w').write('; '.join(f'{e} {p}' for e, p in accounts.items()))
rows = '\n'.join(f'| {e} | {p} | {"staff" if e in staff else "student"} |' for e, p in accounts.items())
open(sheet_path, 'w').write('# Demo accounts (Azure)\n\nNot committed. Share each with its person only.\n\n'
    '| Email | Password | Role |\n|---|---|---|\n' + rows + '\n')
EOF
put desks "$local_env.desks"
put admin-emails "$local_env.admins"
put demo-accounts "$local_env.accounts"
echo "    Demo accounts and passwords: deploy/azure/demo-accounts.local.md"

echo "==> Redis image into $registry"
az acr import -n "$registry" --source docker.io/library/redis:7-alpine \
  --image redis:7-alpine --force -o none

echo "==> GitHub settings for the Deploy to Azure workflow"
if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
  gh variable set AZURE_CLIENT_ID -R "$REPO" -b "$(out deployClientId)"
  gh variable set AZURE_TENANT_ID -R "$REPO" -b "$(az account show --query tenantId -o tsv)"
  gh variable set AZURE_SUBSCRIPTION_ID -R "$REPO" -b "$(az account show --query id -o tsv)"
  gh variable set AZURE_RESOURCE_GROUP -R "$REPO" -b "$RG"
  echo "    Set. Start the first release: gh workflow run deploy-azure.yml -R $REPO"
else
  echo "    gh is not signed in: set AZURE_CLIENT_ID, AZURE_TENANT_ID,"
  echo "    AZURE_SUBSCRIPTION_ID and AZURE_RESOURCE_GROUP as repository variables."
fi

echo
echo "Done. The app goes live with the first run of the Deploy to Azure workflow."
