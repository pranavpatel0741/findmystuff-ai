# shellcheck shell=bash
# Shared by the Azure scripts (sourced, not run).

# Starts Container Apps job $2 in resource group $1 and waits for it to end;
# fails if it did. Its log is in Log Analytics (deploy/README.md).
run_job() {
  local run status
  run="$(az containerapp job start -g "$1" -n "$2" --query name -o tsv)"
  for _ in $(seq 1 120); do
    status="$(az containerapp job execution show -g "$1" -n "$2" \
      --job-execution-name "$run" --query properties.status -o tsv)"
    case "$status" in
      Succeeded) echo "    $2: done"; return 0 ;;
      Failed | Stopped | Degraded) echo "    $2: $status" >&2; return 1 ;;
    esac
    sleep 10
  done
  echo "    $2: still running after 20 minutes" >&2
  return 1
}

# Asks before something that can't be undone; anything but y stops.
confirm() {
  local answer
  read -r -p "$1 [y/N] " answer
  [[ "$answer" == y || "$answer" == Y ]] || { echo "Stopped; nothing more was changed."; exit 1; }
}
