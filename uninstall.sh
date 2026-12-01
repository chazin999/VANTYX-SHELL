#!/usr/bin/env bash
set -euo pipefail
ROOT="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/vantyx"
BIN="${XDG_BIN_HOME:-$HOME/.local/bin}/vantyx"
rm -rf "$ROOT"
rm -f "$BIN"
printf 'VANTYX removida. As preferências em ~/.config/vantyx foram preservadas.\n'
