# Secrets

loadout stores a pasted token in the keyring of the system, and gives
Claude only its name. If the keyring does not work, **the hook lets the
token through without a warning**. `claude-check` finds this problem.

| System | Keyring | Fix |
| --- | --- | --- |
| Windows | Credential Manager | `python3 -m pip install --user pywin32-ctypes` in Git Bash |
| Linux desktop | GNOME Keyring or KWallet | Sign in to the desktop, so that the keyring opens |
| Linux without a desktop, WSL | Often closed after a restart | Do not paste tokens. Run `claude-check` after a restart |

`settings.json` stops the Claude file tools, and commands such as `cat`,
from reading `.env`. A script that Claude runs can still read it. Do not
keep production secrets in a project folder.

Never commit a secret to this repository.
