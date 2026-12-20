#!/usr/bin/env bash
# Install loadout and my own rules on this computer. Safe to run again.
# It expects the tools. setup.sh (Linux) and setup.ps1 (Windows) install them first.
set -euo pipefail
# shellcheck source=lib/common.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

WIN_BRANCH=windows-support

for cmd in git jq python3 curl; do
  command -v "$cmd" >/dev/null || die "$cmd is missing. Run setup.sh (Linux) or setup.ps1 (Windows)."
done
python3 -c '' 2>/dev/null || die "python3 does not start. Run setup.sh or setup.ps1 again."

say "1/4 loadout"
if ! LOADOUT=$(find_loadout); then
  LOADOUT=$HOME/loadout
  git clone -q -c core.autocrlf=false https://github.com/omznc/loadout.git "$LOADOUT"
fi
say "  $LOADOUT"
if (( WINDOWS )) && [[ $(git -C "$LOADOUT" branch --show-current) != "$WIN_BRANCH" ]]; then
  [[ -z $(git -C "$LOADOUT" status --porcelain --untracked-files=no --ignore-submodules) ]] ||
    die "loadout has changes that are not committed: $LOADOUT"
  if git -C "$LOADOUT" show-ref -q --verify "refs/heads/$WIN_BRANCH"; then
    git -C "$LOADOUT" switch -q "$WIN_BRANCH"
  else
    git -C "$LOADOUT" switch -q -c "$WIN_BRANCH"
    git_as_setup -C "$LOADOUT" am -q "$(native_path "$SETUP/patches/windows-support.patch")" || {
      git -C "$LOADOUT" am --abort || true
      git -C "$LOADOUT" switch -q main
      git -C "$LOADOUT" branch -q -D "$WIN_BRANCH"
      die "the Windows patch does not fit this loadout version. Ask Claude to update patches/windows-support.patch."
    }
  fi
fi
bash "$LOADOUT/install.sh" --no-cccc 2>&1 | sed 's/^/  /'
# Apart, because a failed cccc download stops the loadout installer before the other steps.
if ! command -v cccc >/dev/null; then
  bash "$LOADOUT/install.sh" --no-plugins 2>&1 | sed 's/^/  /' || warn "cccc did not install. Run ai-sync later."
fi

say "2/4 my settings"
mkdir -p "$CLAUDE_DIR" "$BIN"
SETTINGS=$CLAUDE_DIR/settings.json
tmp=$(mktemp)
# My file wins for model and env. Permission lists are joined. The loadout hooks are
# rebuilt, so that an old copy of a changed hook does not stay and run twice.
jq --arg dir "$(native_path "$CLAUDE_DIR")" --slurpfile mine "$SETUP/settings.json" --slurpfile lo "$LOADOUT/settings.json" '
  def uniq: reduce .[] as $x ([]; if index([$x]) then . else . + [$x] end);
  ($lo[0] | walk(if type == "string" then gsub("\\$HOME/\\.claude"; $dir) else . end)) as $l
  | $mine[0] as $m
  | . as $cur
  | $cur * ($m | del(.permissions))
  | .permissions = (($cur.permissions // {})
      | .deny = ((.deny // []) + $m.permissions.deny | uniq)
      | .ask = ((.ask // []) + $m.permissions.ask | uniq))
  | .statusLine = $l.statusLine
  | .hooks = (($cur.hooks // {})
      | map_values(map(select(any(.hooks[]; (.command // "") | contains("/.claude/helpers/")) | not))))
  | .hooks = reduce ($l.hooks | keys[]) as $ev (.hooks; .[$ev] = ((.[$ev] // []) + $l.hooks[$ev]))
  | .hooks |= with_entries(select(.value | length > 0))
' "$SETTINGS" >"$tmp"
if [[ $(jq -S . "$tmp") == "$(jq -S . "$SETTINGS")" ]]; then
  rm "$tmp"; say "  no change"
else
  bak=$SETTINGS.bak.$(date +%Y%m%d-%H%M%S)-setup
  cp "$SETTINGS" "$bak"; cat "$tmp" >"$SETTINGS"; rm "$tmp"; say "  updated (old copy: $bak)"
fi
line="@$(native_path "$SETUP")/CLAUDE.md"
if ! grep -qxF "$line" "$CLAUDE_DIR/CLAUDE.md"; then
  printf '\n%s\n' "$line" >>"$CLAUDE_DIR/CLAUDE.md"; say "  my rules added"
fi

say "3/4 commands"
# Remove starters of commands that this repository does not have any more.
for old in "$BIN"/*; do
  name=${old##*/}
  if grep -qsF "exec bash \"$SETUP/helpers/$name\"" "$old" && [[ ! -f $SETUP/helpers/$name ]]; then
    rm -f "$old" "$old.cmd"; say "  removed $name"
  fi
done
for f in "$SETUP"/helpers/*; do
  name=${f##*/}
  [[ $name != README.md ]] || continue
  printf '#!/usr/bin/env bash\nexec bash "%s" "$@"\n' "$f" >"$BIN/$name"
  chmod +x "$BIN/$name"
  if (( WINDOWS )); then
    # So that PowerShell and cmd can start it too.
    printf '@"%s\\bin\\bash.exe" "%%~dp0%s" %%*\r\n' "$(cygpath -w / | sed 's/\\$//')" "$name" >"$BIN/$name.cmd"
  fi
  say "  $name"
done
# On Linux the global npm folder needs root, so use ~/.local.
npm_to=(); (( WINDOWS )) || npm_to=(--prefix "$HOME/.local")
if command -v npm >/dev/null && ! command -v playwright-cli >/dev/null; then
  if npm install -g "${npm_to[@]}" --silent @playwright/cli >/dev/null 2>&1; then say "  playwright-cli"; else warn "playwright-cli did not install: npm install -g @playwright/cli"; fi
fi
if command -v playwright-cli >/dev/null && [[ ! -e $CLAUDE_DIR/skills/playwright-cli ]]; then
  (cd "$HOME" && playwright-cli install --skills claude --global >/dev/null 2>&1) || warn "the playwright-cli skill did not install"
fi

# Link a folder. Windows uses a junction, because symlinks need extra rights there.
link_dir() { # SRC DST
  [[ -e $2 ]] && return 1
  mkdir -p "${2%/*}"
  if (( WINDOWS )); then
    MSYS2_ARG_CONV_EXCL='*' cmd /c mklink /J "$(cygpath -w "$2")" "$(cygpath -w "$1")" >/dev/null
  else
    ln -sfn "$1" "$2"
  fi
}
# My skills go to Claude and to ~/.agents/skills, where Codex and other tools look.
for s in "$SETUP"/skills/*/; do
  s=${s%/}
  link_dir "$s" "$CLAUDE_DIR/skills/${s##*/}" && say "  skill ${s##*/}"
  link_dir "$s" "$HOME/.agents/skills/${s##*/}" && say "  skill ${s##*/} for other tools"
done
# pr-review from loadout, for a second agent that reviews.
link_dir "$LOADOUT/skills/pr-review" "$HOME/.agents/skills/pr-review" && say "  pr-review for other tools"

say "4/4 check"
bash "$SETUP/helpers/ai-check"
