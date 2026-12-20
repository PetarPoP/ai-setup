# AI coding setup

My setup for AI coding tools on each computer that I use, on Linux and on
Windows. Claude Code is the main tool. The rules and the project templates
also work in other tools.

The Claude Code tools come from
[omznc/loadout](https://github.com/omznc/loadout). This repository adds my
rules, my settings, project templates and a few commands.

The reasons for each choice are in [docs/decisions.md](docs/decisions.md).

## Quick start: let an AI do it

1. Open an AI coding tool that can use the terminal, for example Claude
   Code, Codex or Cursor.
2. Copy this prompt, paste it and follow the questions.

The AI does the rest. You only sign in, type your password if the system
asks for it, and say yes or no.

```text
Set up this AI coding environment on my computer, then use it when we work.

Repo: https://github.com/PetarPoP/ai-setup
Answer in the language I write in. Use simple words.

## Rules for you
- Run the commands yourself if you have a terminal. If you do not, guide me
  one step at a time and wait for my output.
- I do these parts myself: GitHub and Claude sign-in, the sudo password, and
  any security prompt. Tell me what to do, then wait. Never ask me to paste a
  password, token or code into this chat.
- Do not edit the scripts or work around an error to make the setup pass. If
  a step fails, stop, show me the exact output, explain the cause and suggest
  a fix.
- Do not delete anything, and do not push, without asking me.

## Part 1: Setup
1. Detect the system: Windows, or Linux. On Windows use native Windows and
   PowerShell, not WSL.
2. Look for an older copy: a folder "ai-setup" or "claude-setup" in my home
   folder or in Documents/Programming, and import lines in
   ~/.claude/CLAUDE.md. If you find "claude-setup", stop and ask me, because
   the rules would load twice. If "ai-setup" is there, do not clone again.
   Run its setup script again.
3. Make sure that git and the GitHub CLI (gh) are installed.
   - Windows: winget install Git.Git GitHub.cli
   - Linux: use the package manager.
   Open a new terminal after the install, so that the commands are found.
4. Run "gh auth status". If I am not signed in, ask me to run
   "gh auth login" and wait.
5. Clone the repo. If GitHub says that it does not exist, my account has no
   access: tell me to ask the owner, and stop.
   - Windows: gh repo clone PetarPoP/ai-setup $HOME\ai-setup
   - Linux: gh repo clone PetarPoP/ai-setup ~/ai-setup
6. Read README.md, AGENTS.md, CLAUDE.md, settings.json, the setup scripts and
   docs/. Tell me in a few sentences what the setup will change on my
   computer. Wait for my OK.
7. Ask me if I also work with boards such as ESP32. Run the setup. Leave out
   the last option if I do not.
   - Windows: powershell -ExecutionPolicy Bypass -File $HOME\ai-setup\setup.ps1 -Iot
   - Linux: ~/ai-setup/setup.sh --iot
8. It is done only when the output ends with "All good". Open a new terminal
   and run "ai-check" to confirm it. For each FAIL line, tell me what it means
   and how to fix it.
9. Ask me to run "claude" and sign in with my Claude account.

## Part 2: Use it in a project
1. Ask me which project to open. Run "git status" first. Do not touch changes
   that are not committed.
2. Read AGENTS.md in the project and follow it.
   - If it is missing, ask me if this is a web or an IoT project, then run
     "ai-project web" or "ai-project iot" in that folder.
   - Fill in the TODO lines from the code. Ask me for what you cannot find.
     Never guess a pin, a board or an SDK version.
3. Follow AGENTS.md in the ai-setup folder too. In short: do a small fix right
   away. For bigger work show the whole plan, wait for my OK, then do one
   small step at a time and explain it.
4. Claude is the main agent and writes the code. If you are another AI, only
   review, unless I ask you to write: do not edit, commit or push. Use the
   pr-review skill if you have it. Give the file, the line and the failing
   case for each problem.
5. Never read .env or .dev.vars. Never flash a board, deploy or push without
   asking me. For serial logs use "serial-log", never a serial monitor.
6. Before you say that something works, run it. Say clearly what you did not
   test.

Start with Part 1. First tell me what you found on this computer.
```

If the setup is done and you only want to work, replace the last line with
`The setup is done. Start with Part 2.` Claude Code does not need the prompt
after the setup, because it loads the rules itself.

## Manual install

Sign in to GitHub first. While the repository is private, your account
needs access to it.

### Linux

```sh
gh auth login
gh repo clone PetarPoP/ai-setup ~/ai-setup
~/ai-setup/setup.sh --iot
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
gh repo clone PetarPoP/ai-setup $HOME\ai-setup
powershell -ExecutionPolicy Bypass -File $HOME\ai-setup\setup.ps1 -Iot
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
6. Puts the commands into `~/.local/bin`. Links the skills from `skills/`,
   and `pr-review` from loadout, into `~/.agents/skills` for other tools.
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

### Skills

| Skill | Use |
| --- | --- |
| [/web-optimize](skills/web-optimize/SKILL.md) | Full SEO pass for a website: technical SEO, JSON-LD, sitemap and `robots.txt`, Google Search Console, Bing Webmaster Tools and IndexNow, with a squirrelscan audit before and after. It shows a plan and asks before it changes files. |

The installer links each skill into `~/.claude/skills` and
`~/.agents/skills`, so that other tools can use it too.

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

## Use it as another person

You can use this setup as it is, but the rules are mine. To have your own
rules, copy the repository to your account, change `AGENTS.md`, `CLAUDE.md`
and `settings.json`, and use the address of your copy in the prompt.
`ai-sync` then updates from your copy.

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
