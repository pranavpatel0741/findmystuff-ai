#!/usr/bin/env bash
# Adds an account to the hosted demo, with no downtime:
#
#   deploy/azure/add-account.sh <email> student
#   deploy/azure/add-account.sh <email> staff "<desk name>"
#   deploy/azure/add-account.sh --restart-only     re-applies the settings
#
# Add --dry-run to see what would change: it works on copies and touches
# nothing on Azure.
#
# Accounts and roles live in the demo's settings, never in the app, so
# nobody can make themselves staff from it. This writes the account into
# demo.local.env, gives it a password (kept in demo-accounts.local.md, never
# printed), stores the accounts, staff list and desks in Key Vault, then
# starts a new revision of the API. The API applies the settings at start-up
# (the account, its role and desk, and a profile for its role), and the new
# revision takes over only once its health check passes; the old one serves
# until then. It refuses to drop an account or a staff member Key Vault
# already has. Needs `az login` on the "Azure for Students" subscription.
set -euo pipefail
RG="${AZ_RG:-findmystuff}"
SUBSCRIPTION="${AZ_SUBSCRIPTION:-Azure for Students}"
HERE="$(cd "$(dirname "$0")" && pwd)"
API=findmystuff-api

usage() {
  echo 'Usage: add-account.sh <email> student | <email> staff "<desk name>" | --restart-only  [--dry-run]' >&2
  exit 2
}

dry=0
restart_only=0
args=()
for a in "$@"; do
  case "$a" in
    --dry-run) dry=1 ;;
    --restart-only) restart_only=1 ;;
    -*) usage ;;
    *) args+=("$a") ;;
  esac
done

env_file="$HERE/demo.local.env"
sheet="$HERE/demo-accounts.local.md"
[[ -f "$env_file" ]] || { echo "No $env_file: run setup.sh first." >&2; exit 1; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
# The settings files hold passwords: only this user may read them.
umask 077

if [[ "$restart_only" == 1 ]]; then
  [[ ${#args[@]} -eq 0 ]] || usage
else
  [[ ${#args[@]} -ge 2 ]] || usage
  email="$(printf '%s' "${args[0]}" | tr '[:upper:]' '[:lower:]')"
  role="${args[1]}"
  desk="${args[2]:-}"
  [[ "$email" =~ ^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$ ]] || usage
  case "$role" in
    student) [[ ${#args[@]} -eq 2 ]] || usage ;;
    staff) [[ ${#args[@]} -eq 3 && -n "$desk" ]] || usage ;;
    *) usage ;;
  esac

  # On copies: the real files change only once everything has worked.
  cp "$env_file" "$work/demo.local.env"
  [[ -f "$sheet" ]] && cp "$sheet" "$work/sheet.md"
  python3 -I - "$work/demo.local.env" "$email" "$role" "$desk" <<'EOF'
import re, sys
path, email, role, desk = sys.argv[1:5]
text = open(path).read()
def value(key):
    m = re.search(key + r'="(.*?)"', text, re.S)
    return m.group(1) if m else ''
desks, students = value('DESKS'), value('STUDENTS')
known = {e.lower() for e in re.findall(r'[^\s,=;"|]+@[^\s,=;"|]+', desks + ' ' + students)}
if email in known:
    sys.exit(f'{email} already has an account.')
if role == 'student':
    new = (students.strip() + ' ' + email).strip()
    text = text.replace(f'STUDENTS="{students}"', f'STUDENTS="{new}"', 1)
else:
    lines = desks.splitlines()
    names = [l.split('=', 1)[0].split('|')[0].strip() for l in lines]
    match = [i for i, n in enumerate(names) if n.lower() == desk.strip().lower()]
    if not match:
        sys.exit(f'No desk named "{desk}". The desks: ' + '; '.join(names))
    i = match[0]
    staff = lines[i].split('=', 1)[1].strip()
    lines[i] = lines[i].split('=', 1)[0].rstrip() + ' = ' + (staff + ', ' if staff else '') + email
    text = text.replace(f'DESKS="{desks}"', 'DESKS="' + '\n'.join(lines) + '"', 1)
open(path, 'w').write(text)
EOF
  python3 -I "$HERE/demo_accounts.py" "$work/demo.local.env" "$work/sheet.md" "${EXTRA_STAFF:-}" >/dev/null
fi

# What the settings would hold, without passwords.
summary() { # accounts-file admins-file
  python3 -I - "$1" "$2" <<'EOF'
import sys
accounts = [e.split()[0] for e in open(sys.argv[1]).read().split(';') if e.strip()]
admins = {e.strip() for e in open(sys.argv[2]).read().split(',') if e.strip()}
for e in accounts:
    print(f"    {e:36} {'staff' if e in admins else 'student'}")
EOF
}

if [[ "$dry" == 1 ]]; then
  if [[ "$restart_only" == 1 ]]; then
    echo "Would start a new revision of $API, which re-applies the settings."
  else
    echo "Would set these accounts (passwords not shown):"
    summary "$work/demo.local.env.accounts" "$work/demo.local.env.admins"
    echo "Would store demo-accounts, admin-emails and desks in Key Vault, then"
    echo "start a new revision of $API. Nothing was changed."
  fi
  exit 0
fi

az account set --subscription "$SUBSCRIPTION"

if [[ "$restart_only" == 0 ]]; then
  vault="$(az keyvault list -g "$RG" --query '[0].name' -o tsv)"
  # Never drop anyone Key Vault already has (for example staff added with
  # EXTRA_STAFF when setup.sh ran: pass the same EXTRA_STAFF here).
  az keyvault secret show --vault-name "$vault" -n demo-accounts --query value -o tsv >"$work/old.accounts"
  az keyvault secret show --vault-name "$vault" -n admin-emails --query value -o tsv >"$work/old.admins"
  python3 -I - "$work/old.accounts" "$work/demo.local.env.accounts" "$work/old.admins" "$work/demo.local.env.admins" <<'EOF'
import re, sys
def emails(path, sep):
    return {p.split()[0].lower() for p in re.split(sep, open(path).read()) if p.strip()}
lost = (emails(sys.argv[1], r'[;\n]') - emails(sys.argv[2], r'[;\n]')) | \
       (emails(sys.argv[3], r'[,\s]+') - emails(sys.argv[4], r'[,\s]+'))
if lost:
    sys.exit('Stopped: this would drop ' + ', '.join(sorted(lost)) +
             ' from the demo. Nothing was changed.')
EOF
  echo "==> Settings in Key Vault $vault"
  az keyvault secret set --vault-name "$vault" -n demo-accounts --file "$work/demo.local.env.accounts" -o none
  az keyvault secret set --vault-name "$vault" -n admin-emails --file "$work/demo.local.env.admins" -o none
  az keyvault secret set --vault-name "$vault" -n desks --file "$work/demo.local.env.desks" -o none
  # Stored: now the local files.
  cp "$work/demo.local.env" "$env_file"
  cp "$work/sheet.md" "$sheet"
fi

echo "==> A new revision of $API, to apply the settings"
old="$(az containerapp show -g "$RG" -n "$API" --query properties.latestRevisionName -o tsv)"
suffix="s$(date -u +%m%d%H%M%S)"
az containerapp update -g "$RG" -n "$API" --revision-suffix "$suffix" -o none
new="$API--$suffix"
for _ in $(seq 1 60); do
  state="$(az containerapp revision show -g "$RG" -n "$API" --revision "$new" \
    --query "[properties.healthState, properties.runningState]" -o tsv | tr '\n' ' ')"
  case "$state" in
    "Healthy Running"*) break ;;
    *Failed* | *Unhealthy*) echo "    $new: $state; $old still serves" >&2; exit 1 ;;
  esac
  sleep 10
done
[[ "$state" == "Healthy Running"* ]] || { echo "    $new did not come up in 10 minutes; $old still serves" >&2; exit 1; }
echo "    $new serves (it replaced $old once healthy)"

if [[ "$restart_only" == 0 ]]; then
  echo "Added $email ($role${desk:+, $desk}). Its password is in deploy/azure/demo-accounts.local.md."
  echo "The local Docker demo gets it at the next deploy/local/up.sh."
fi
