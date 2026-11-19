#!/usr/bin/env bash
# Brings a paused demo back: PostgreSQL first, then Redis and the API with
# one replica each that stays up. Takes a few minutes.
set -euo pipefail
RG="${AZ_RG:-findmystuff}"
az account set --subscription "${AZ_SUBSCRIPTION:-Azure for Students}"
db="$(az postgres flexible-server list -g "$RG" --query '[0].name' -o tsv)"
az postgres flexible-server start -g "$RG" -n "$db" -o none
echo "started $db"
for app in findmystuff-redis findmystuff-worker findmystuff-api; do
  if az containerapp show -g "$RG" -n "$app" -o none 2>/dev/null; then
    az containerapp update -g "$RG" -n "$app" --min-replicas 1 -o none
    echo "resumed $app"
  fi
done
