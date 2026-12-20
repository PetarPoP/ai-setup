# Helpers

The installer puts a small starter for each helper into `~/.local/bin/`.
On Windows it also adds a `.cmd` file, so that PowerShell can run it.

- `claude-sync` - Pull this repository and fetch loadout. If loadout has
  news, show the commits and ask. Then run `install.sh` again.
- `claude-check` - Check the setup. It runs the real hooks with a fake
  token, and removes the token from the keyring after the test.
- `claude-project` - Add the template files to a project. It never
  replaces a file that exists. It warns about two lockfiles, a missing
  typecheck script and a `.cursorrules` file. Example:
  `claude-project iot ~/dev/my-board`
- `serial-log` - Read a serial port, then stop at a time limit, a size
  limit or a text. Exit 1 if the text did not come. Examples:
  `serial-log COM3 --seconds 10` and
  `serial-log /dev/ttyUSB0 --until "ready" --reset`

Requirements: `git`, `jq`, `python3`, and `uv` (for `serial-log`).
