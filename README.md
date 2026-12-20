# AI coding setup

My setup for AI coding tools on each computer that I use, on Linux and on
Windows. Claude Code is the main tool. The rules and the project templates
also work in other tools.

The Claude Code tools come from
[omznc/loadout](https://github.com/omznc/loadout). This repository adds my
rules, my settings, project templates and a few commands.

The reasons for each choice are in [docs/decisions.md](docs/decisions.md).

## Install

The repository is private, so sign in to GitHub first.

### Linux

```sh
gh auth login
gh repo clone PetarPoP/claude-setup ~/claude-setup
~/claude-setup/setup.sh --iot
```

`setup.sh` supports `apt`, `dnf` and `pacman`. It asks for your password
to install packages.

### Windows

Run this in PowerShell:

```powershell
winget install Git.Git GitHub.cli
```

Then open a new PowerShell window:

```powershell
gh auth login
gh repo clone PetarPoP/claude-setup $HOME\claude-setup
powershell -ExecutionPolicy Bypass -File $HOME\claude-setup\setup.ps1 -Iot
```

### After the install

The last line must be `All good`. Open a new terminal, run `claude` and
sign in with your Claude account.

The installer:
1. Installs the missing tools: `git`, `jq`, `python3`, `gh`, Node.js and
   Claude Code.
2. Finds the loadout clone, or clones it into `~/loadout`. On Windows it
   adds [a patch](patches/windows-support.patch) that loadout does not
   have yet.
3. Runs the loadout installer.
4. Merges [settings.json](settings.json) into `~/.claude/settings.json`.
   It makes a backup first.
5. Adds one import line for [CLAUDE.md](CLAUDE.md) to
   `~/.claude/CLAUDE.md`.
6. Puts the commands into `~/.local/bin`, and links the `pr-review` skill
   into `~/.agents/skills` for other tools.
7. Runs `ai-check`.

A second run is safe. Option:

| Linux | Windows | Effect |
| --- | --- | --- |
| `--iot` | `-Iot` | Also install `uv` and PlatformIO, for ESP32 and similar boards. |

## Daily use

1. Open the project. Run `git pull`, then `claude`.
2. For a small fix, write what you want. For bigger work, press
   `Shift+Tab` until you are in plan mode, read the plan, then approve it.
3. Read the changes. Commit and push.
4. Run `/clear` before the next task.

The first time in a project, run `ai-project web` or
`ai-project iot`. One time each week, run `ai-sync`, and `/usage`
in Claude Code.

## Contents

### Commands

See [helpers/README.md](helpers/README.md).

| Command | Use |
| --- | --- |
| `ai-sync` | Update this repository and loadout. It shows the loadout changes and asks first. |
| `ai-check` | Check the tools, the skills, the rules and the secret protection. |
| `ai-project` | Prepare a web or IoT project. |
| `serial-log` | Read a serial port for a short time, then stop. |

### Templates

| Template | Contents |
| --- | --- |
| [web](templates/web) | `AGENTS.md` for a React project. |
| [iot](templates/iot) | `AGENTS.md` with the board, the pins and the interrupt rules, the Espressif documentation MCP server, and project permissions. |

Each project also gets a `CLAUDE.md` with one line that loads
`AGENTS.md`.

### Rules

| File | For | Contents |
| --- | --- | --- |
| [AGENTS.md](AGENTS.md) | Every tool | How we work, plan first for bigger work, the main agent and the reviewer. |
| [CLAUDE.md](CLAUDE.md) | Claude | Loads `AGENTS.md`. Adds when to run `deslop` and `pr-review`, and how to save the Pro plan. |

These rules win over the loadout rules.

### Other tools

See [docs/other-tools.md](docs/other-tools.md) for T3 Code and for a
second agent that reviews.

### Settings

[settings.json](settings.json) is only for Claude Code. It sets:

- Sonnet as the default model.
- No PowerShell tool, because the loadout hooks check only the Bash tool.
- No read access to `.env` and `.dev.vars` files.
- No serial monitor, because it never ends.
- A question before each push, deploy and flash.

## Update

```sh
ai-sync
```

To change a rule or a setting, edit it here, then commit and push. Run
`ai-sync` on the other computer.

- `model` and `env` from this repository always win.
- The permission lists are only joined. If you remove a permission here,
  remove it from `~/.claude/settings.json` too.

## License

[MIT](LICENSE). `patches/windows-support.patch` changes files from
[omznc/loadout](https://github.com/omznc/loadout), and keeps
[its license](patches/LICENSE).
