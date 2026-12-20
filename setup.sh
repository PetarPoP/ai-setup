#!/usr/bin/env bash
# Prepare a Linux computer, then run install.sh. Safe to run again. On Windows use setup.ps1.
# Usage: ./setup.sh [--iot]
set -euo pipefail
# shellcheck source=lib/common.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

IOT=0
for arg in "$@"; do
  case $arg in
    --iot) IOT=1 ;;
    -h | --help) sed -n '2,3p' "$0"; exit 0 ;;
    *) die "unknown option: $arg" ;;
  esac
done
[[ $(uname -s) == Linux ]] || die "this script is for Linux. On Windows run setup.ps1."

have() { command -v "$1" >/dev/null; }
root() { if (( EUID == 0 )); then "$@"; else sudo "$@"; fi; }

# Each item is COMMAND:PACKAGE.
if have apt-get; then
  want=(git:git jq:jq curl:curl python3:python3 gh:gh node:nodejs npm:npm secret-tool:libsecret-tools gnome-keyring-daemon:gnome-keyring)
  add() { root apt-get update -qq && root apt-get install -y "$@"; }
elif have dnf; then
  want=(git:git jq:jq curl:curl python3:python3 gh:gh node:nodejs npm:nodejs-npm secret-tool:libsecret gnome-keyring-daemon:gnome-keyring)
  add() { root dnf install -y "$@"; }
elif have pacman; then
  want=(git:git jq:jq curl:curl python3:python gh:github-cli node:nodejs npm:npm secret-tool:libsecret gnome-keyring-daemon:gnome-keyring)
  add() { root pacman -S --needed --noconfirm "$@"; }
else
  die "no apt, dnf or pacman. Install git jq curl python3 gh node npm secret-tool yourself, then run install.sh."
fi

say "Tools"
missing=()
for item in "${want[@]}"; do
  # KDE has its own keyring service, so gnome-keyring is not needed there.
  if [[ ${item%%:*} == gnome-keyring-daemon && ${XDG_CURRENT_DESKTOP:-} == *KDE* ]]; then continue; fi
  if have "${item%%:*}"; then say "  OK   ${item%%:*}"; else missing+=("${item##*:}"); fi
done
if (( ${#missing[@]} )); then
  say "  +    ${missing[*]}"
  add "${missing[@]}"
fi

mkdir -p "$BIN"
if ! have claude; then
  say "  +    Claude Code"
  curl -fsSL https://claude.ai/install.sh | bash
fi

if (( IOT )); then
  if ! have uv; then
    say "  +    uv"
    curl -fsSL https://astral.sh/uv/install.sh | sh
  fi
  if ! have pio; then
    say "  +    PlatformIO"
    uv tool install --python 3.12 platformio
  fi
  # The group that owns the serial ports: dialout, or uucp on Arch.
  for group in dialout uucp; do
    getent group "$group" >/dev/null || continue
    if [[ " $(id -nG) " != *" $group "* ]] && (( EUID != 0 )); then
      root usermod -aG "$group" "$USER"
      warn "you are now in the group '$group'. Log out and in again to use serial ports."
    fi
    break
  done
fi

# Make the commands available in a new terminal.
# shellcheck disable=SC2016
path_line='export PATH="$HOME/.local/bin:$PATH"'
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [[ -f $rc ]] || continue
  grep -qF '.local/bin' "$rc" || printf '\n%s\n' "$path_line" >>"$rc"
done

bash "$SETUP/install.sh"
