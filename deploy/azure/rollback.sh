#!/usr/bin/env bash
# Puts an earlier release back: deploy/azure/rollback.sh <git commit>.
# Its images are still in the registry. Migrations are additive only, so an
# earlier release runs on today's database; nothing is migrated back.
set -euo pipefail
RG="${AZ_RG:-findmystuff}"
az account set --subscription "${AZ_SUBSCRIPTION:-Azure for Students}"
TAG="${1:?Usage: rollback.sh <git commit of the release to run>}"
TAG="$(git rev-parse "$TAG")"
HERE="$(cd "$(dirname "$0")" && pwd)"
az deployment group create -g "$RG" -n "rollback-$TAG" \
  -f "$HERE/apps.bicep" -p tag="$TAG" -o none
echo "running $TAG"
