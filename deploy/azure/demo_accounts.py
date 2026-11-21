"""The demo's ready-made accounts: desk staff (from DESKS) and students
(from STUDENTS) in a demo.local.env file, each with a password that is made
once and kept. Writes the desks, admin and account settings beside that
file, and a sheet of who signs in with what, for deploy/azure/setup.sh and
deploy/local/up.sh. Prints nothing.

python3 -I demo_accounts.py <demo.local.env> <sheet.md> [extra staff email]
"""
import re, secrets, string, sys
env_path, sheet_path = sys.argv[1:3]
extra = sys.argv[3] if len(sys.argv) > 3 else ''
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
open(sheet_path, 'w').write('# Demo accounts\n\nFor the Azure and the local Docker demo. Not committed. Share each\nwith its person only.\n\n'
    '| Email | Password | Role |\n|---|---|---|\n' + rows + '\n')
