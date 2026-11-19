#!/usr/bin/env bash
# Pauses the demo between uses, for about $1 a month: the API, worker and
# Redis go to zero replicas and PostgreSQL stops (Azure starts it again by
# itself after 7 days). deploy/azure/resume.sh brings it back.
set -euo pipefail
RG="${AZ_RG:-findmystuff}"
az account set --subscription "${AZ_SUBSCRIPTION:-Azure for Students}"
for app in findmystuff-api findmystuff-worker findmystuff-redis; do
  if az containerapp show -g "$RG" -n "$app" -o none 2>/dev/null; then
    az containerapp update -g "$RG" -n "$app" --min-replicas 0 --max-replicas 1 -o none
    echo "paused $app"
  fi
done
db="$(az postgres flexible-server list -g "$RG" --query '[0].name' -o tsv)"
az postgres flexible-server stop -g "$RG" -n "$db" -o none
echo "stopped $db"
