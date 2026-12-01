#!/usr/bin/env bash
# Moves the demo, once, from the public database and environment it was
# first set up with (findmystuff-db-*, findmystuff-env) into the private
# network. Run from the repository root after `az login`, once the change
# that brings the network is on main:
#
#   deploy/azure/move-to-private-network.sh             move it
#   deploy/azure/move-to-private-network.sh --clean-up  then delete the old ones
#
# 1. setup.sh makes the network, the new environment and database, and the
#    apps' own login.
# 2. The demo's data is copied into the private database.
# 3. After you confirm, the old apps are deleted, and a release makes them
#    again in the new environment, at a new web address.
# 4. With --clean-up, after you confirm, the old environment and database go.
# Nothing is deleted without asking; until step 3 the old demo is untouched.
set -euo pipefail
RG="${AZ_RG:-findmystuff}"
PREFIX=findmystuff
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
# shellcheck source=lib.sh
source "$HERE/lib.sh"
az account set --subscription "${AZ_SUBSCRIPTION:-Azure for Students}"
REPO="$(git -C "$ROOT" remote get-url findmystuff 2>/dev/null | sed -E 's#.*github.com[:/]##; s#\.git$##')"
REPO="${REPO:-pranavpatel0741/findmystuff-ai}"

old_db="$(az postgres flexible-server list -g "$RG" \
  --query "[?starts_with(name, '$PREFIX-db-')].name | [0]" -o tsv)"

if [[ "${1:-}" == --clean-up ]]; then
  echo "==> 4. The old environment and database"
  confirm "Delete the environment $PREFIX-env and the database ${old_db:-(none)}, with its backups? This can't be undone."
  az containerapp env delete -g "$RG" -n "$PREFIX-env" --yes -o none 2>/dev/null || true
  [[ -z "$old_db" ]] || az postgres flexible-server delete -g "$RG" -n "$old_db" --yes -o none
  az containerapp job delete -g "$RG" -n "$PREFIX-db-copy" --yes -o none 2>/dev/null || true
  echo "Done: only the private network is left."
  exit 0
fi

[[ -n "$old_db" ]] || { echo "There is no old public database: nothing to move."; exit 0; }
old_host="$(az postgres flexible-server show -g "$RG" -n "$old_db" --query fullyQualifiedDomainName -o tsv)"

echo "==> 1. The private network, environment and database"
"$HERE/setup.sh"

echo "==> 2. The demo's data, from $old_db"
if [[ "$(az postgres flexible-server show -g "$RG" -n "$old_db" --query state -o tsv)" != Ready ]]; then
  az postgres flexible-server start -g "$RG" -n "$old_db" -o none
fi
az deployment group create -g "$RG" -n db-jobs -f "$HERE/db-jobs.bicep" \
  -p fromHost="$old_host" -o none
run_job "$RG" "$PREFIX-db-copy"
# Grants on the copied tables too.
run_job "$RG" "$PREFIX-db-setup"

echo "==> 3. The apps, into the new environment"
confirm "Delete the old apps? A release makes them again in the new environment, at a new address."
for app in web agents api worker redis; do
  az containerapp delete -g "$RG" -n "$PREFIX-$app" --yes -o none 2>/dev/null || true
done
az containerapp job delete -g "$RG" -n "$PREFIX-migrate" --yes -o none 2>/dev/null || true
gh workflow run deploy-azure.yml -R "$REPO"
echo "    Release started: gh run watch -R $REPO"
echo
echo "When the app works at its new address, delete the old environment and"
echo "database: deploy/azure/move-to-private-network.sh --clean-up"
