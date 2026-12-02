#!/usr/bin/env bash
# Installs/updates the command-line tools in ~/.local/bin:
#   alienware-fx    colors, effects, saved colors
#   alienfx-smart   lights that follow battery or CPU temperature
# Safe to run any time. Does not touch your theme or the boot service.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$HOME/.local/bin"
for T in alienware-fx alienfx-smart; do
  cp "$HERE/$T" "$HOME/.local/bin/$T"
  chmod +x "$HOME/.local/bin/$T"
  echo "installed: $HOME/.local/bin/$T"
done
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "NOTE: ~/.local/bin is not in your PATH yet. Log out and back in, or run: source ~/.profile";;
esac
