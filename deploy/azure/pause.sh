#!/usr/bin/env bash
# Stops the demo between uses, for about $8 a month (the database's private
# endpoint is billed by the hour either way): every app's running
# revision is deactivated, so nothing runs and no visit wakes it (the
# addresses don't answer until resume), and PostgreSQL stops (Azure starts
# it again by itself after 7 days). deploy/azure/resume.sh brings it back.
set -euo pipefail
RG="${AZ_RG:-findmystuff}"
az account set --subscription "${AZ_SUBSCRIPTION:-Azure for Students}"
for app in findmystuff-web findmystuff-agents findmystuff-api findmystuff-worker findmystuff-redis; do
  if az containerapp show -g "$RG" -n "$app" -o none 2>/dev/null; then
    rev="$(az containerapp show -g "$RG" -n "$app" --query properties.latestRevisionName -o tsv)"
    az containerapp revision deactivate -g "$RG" -n "$app" --revision "$rev" -o none
    echo "stopped $app"
  fi
done
# Every server: while the demo moves to the private network there are two.
for db in $(az postgres flexible-server list -g "$RG" --query '[].name' -o tsv); do
  if [[ "$(az postgres flexible-server show -g "$RG" -n "$db" --query state -o tsv)" != Stopped ]]; then
    az postgres flexible-server stop -g "$RG" -n "$db" -o none
  fi
  echo "stopped $db"
done
