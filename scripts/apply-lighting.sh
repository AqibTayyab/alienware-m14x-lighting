#!/usr/bin/env bash
# Apply ~/.config/alienfx/mytheme.json now and show what was sent. Run as your normal user.
set -euo pipefail
LOG=/tmp/alienfx-apply.log
BIN=/usr/local/bin/alienfx
[ -x "$BIN" ] || { echo "$BIN not found. Run scripts/reinstall-alienfx.sh" >&2; exit 1; }
python3 -m json.tool "$HOME/.config/alienfx/mytheme.json" >/dev/null \
  || { echo "Theme JSON is invalid. Fix it first (see README)." >&2; exit 1; }
"$BIN" -l "$LOG" -t mytheme
echo "Applied. Log: $LOG  (commands sent: $(grep -c SENDING "$LOG"))"
