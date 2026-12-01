#!/usr/bin/env bash
# Brings a paused demo back: PostgreSQL first, then each app's latest
# revision, Redis before the API. Takes a few minutes.
set -euo pipefail
RG="${AZ_RG:-findmystuff}"
az account set --subscription "${AZ_SUBSCRIPTION:-Azure for Students}"
# Every server: while the demo moves to the private network there are two.
for db in $(az postgres flexible-server list -g "$RG" --query '[].name' -o tsv); do
  if [[ "$(az postgres flexible-server show -g "$RG" -n "$db" --query state -o tsv)" != Ready ]]; then
    az postgres flexible-server start -g "$RG" -n "$db" -o none
  fi
  echo "started $db"
done
for app in findmystuff-redis findmystuff-worker findmystuff-api findmystuff-agents findmystuff-web; do
  if az containerapp show -g "$RG" -n "$app" -o none 2>/dev/null; then
    rev="$(az containerapp show -g "$RG" -n "$app" --query properties.latestRevisionName -o tsv)"
    az containerapp revision activate -g "$RG" -n "$app" --revision "$rev" -o none
    echo "resumed $app"
  fi
done
