# shellcheck shell=bash disable=SC2034
# Shared by install.sh and the commands in helpers/.
SETUP=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CLAUDE_DIR=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
BIN=$HOME/.local/bin
export PATH="$BIN:$PATH"
WINDOWS=0
case $(uname -s) in MINGW* | MSYS*) WINDOWS=1 ;; esac

say() { printf '%s\n' "$*"; }
warn() { printf '  ! %s\n' "$*" >&2; }
die() { printf 'STOP: %s\n' "$*" >&2; exit 1; }
native_path() { if (( WINDOWS )); then cygpath -m "$1"; else printf '%s\n' "$1"; fi; }
# A local identity for the commits that put the Windows patch on top of loadout.
git_as_setup() { git -c user.name=claude-setup -c user.email=claude-setup@localhost "$@"; }

# The loadout clone: the installed one first, then the usual places.
find_loadout() {
  local d
  for d in "${LOADOUT_DIR:-}" "$CLAUDE_DIR/loadout" "$HOME/Documents/Programming/loadout" "$HOME/loadout"; do
    if [[ -n $d && -e $d/.git && -f $d/install.sh ]]; then (cd "$d" && pwd -P); return; fi
  done
  return 1
}
