#!/usr/bin/env bash
# Moves the demo, once, from the public environment it was first set up
# with (findmystuff-env) into the private network, and makes its database
# (findmystuff-db-*) private. Run from the repository root after
# `az login`, once the change that brings the network is on main:
#
#   deploy/azure/move-to-private-network.sh             move it
#   deploy/azure/move-to-private-network.sh --clean-up  then remove what is left over
#
# 1. After you confirm, the old apps and environment are deleted. Azure for
#    Students allows one Container Apps environment per region, so the old
#    one must go before the private one can be made. The database and its
#    data stay.
# 2. setup.sh makes the network and the new environment, gives the database
#    a private endpoint in the network and turns its public access off, and
#    makes the apps' own login.
# 3. A release makes the apps again in the new environment, at a new web
#    address.
#
# Why the database stays: the first plan made a new private server and
# copied the data into it, but on 14 December 2026 Azure had no capacity
# for a new server in this region (RegionalAllocationFailed, at B1ms and
# at B2s). A private endpoint needs no new server, and the data never
# moves. Nothing is deleted without asking, and a run that stops can be
# started again: each step is safe to repeat.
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

db="$(az postgres flexible-server list -g "$RG" \
  --query "[?starts_with(name, '$PREFIX-db-')].name | [0]" -o tsv)"
[[ -n "$db" ]] || { echo "There is no database $PREFIX-db-* in $RG." >&2; exit 1; }

if [[ "${1:-}" == --clean-up ]]; then
  echo "==> What the move left over"
  # Ignored once public access is off, but there is no reason to keep it.
  az postgres flexible-server firewall-rule delete -g "$RG" -n "$db" \
    --rule-name AllowAzureServices --yes -o none 2>/dev/null || true
  # The zone the first plan made for a new server; nothing uses it.
  az network private-dns link vnet delete -g "$RG" \
    -z "$PREFIX.private.postgres.database.azure.com" -n "$PREFIX-vnet" --yes -o none 2>/dev/null || true
  az network private-dns zone delete -g "$RG" \
    -n "$PREFIX.private.postgres.database.azure.com" --yes -o none 2>/dev/null || true
  az containerapp job delete -g "$RG" -n "$PREFIX-db-copy" --yes -o none 2>/dev/null || true
  echo "Done."
  exit 0
fi

echo "==> 1. The old apps and environment"
old_env_state() {
  az containerapp env show -g "$RG" -n "$PREFIX-env" \
    --query properties.provisioningState -o tsv 2>/dev/null || true
}
state="$(old_env_state)"
if [[ -n "$state" && "$state" != ScheduledForDelete ]]; then
  confirm "Delete the old apps and the environment $PREFIX-env? Only one environment is allowed per region, so the private one can't be made until it goes. The database $db and its data stay; a release makes the apps again, at a new address."
  for app in web agents api worker redis; do
    az containerapp delete -g "$RG" -n "$PREFIX-$app" --yes -o none 2>/dev/null || true
  done
  az containerapp job delete -g "$RG" -n "$PREFIX-migrate" --yes -o none 2>/dev/null || true
  az containerapp env delete -g "$RG" -n "$PREFIX-env" --yes -o none
  echo "    deleted the old apps; deleting $PREFIX-env"
fi
# The delete command returns while Azure still lists the environment as
# ScheduledForDelete, and it still counts against the one per region (seen
# on 14 December 2026): wait until it is really gone.
for _ in $(seq 1 90); do
  [[ -z "$(old_env_state)" ]] && break
  sleep 20
done
[[ -z "$(old_env_state)" ]] || { echo "    $PREFIX-env is still being deleted after 30 minutes: run this again later." >&2; exit 1; }
echo "    $PREFIX-env is gone"

echo "==> 2. The network, the environment, and the database made private"
"$HERE/setup.sh"
access="$(az postgres flexible-server show -g "$RG" -n "$db" --query network.publicNetworkAccess -o tsv)"
[[ "$access" == Disabled ]] || { echo "    $db still has public access ($access)." >&2; exit 1; }
echo "    $db: public access off, reached through its private endpoint"

echo "==> 3. The apps, released into the new environment"
gh workflow run deploy-azure.yml -R "$REPO"
echo "    Release started: gh run watch -R $REPO"
echo
echo "When the app works at its new address, remove what the move left over:"
echo "deploy/azure/move-to-private-network.sh --clean-up"
