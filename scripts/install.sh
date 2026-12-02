#!/usr/bin/env bash
# Installs the udev rule check, theme, and boot service for the Alienware M14x R3 lighting.
# Run as your normal user (not root). It uses sudo only where needed.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
USER_NAME="$(id -un)"
HOME_DIR="$HOME"

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as your normal user, not with sudo. It will ask for sudo when needed." >&2
  exit 1
fi

echo "== 1/7 Checking AlienFX is installed =="
if [ ! -x /usr/local/bin/alienfx ]; then
  echo "alienfx is not installed in /usr/local/bin."
  echo "Run: $HERE/scripts/reinstall-alienfx.sh   then run this script again."
  exit 1
fi
FIRST="$(command -v alienfx || true)"
if [ "$FIRST" != "/usr/local/bin/alienfx" ]; then
  echo "WARNING: plain 'alienfx' resolves to: $FIRST"
  echo "         That copy may be older and lack the Alien Head zone."
  echo "         (The service below always uses /usr/local/bin/alienfx, so boot is unaffected.)"
  echo "         See README section 'Troubleshooting: wrong alienfx copy'."
fi

echo "== 2/7 Checking the laptop's lighting controller (USB 187c:0525) =="
if lsusb | grep -qi "187c:0525"; then
  echo "Found: $(lsusb | grep -i '187c:0525')"
else
  echo "WARNING: 187c:0525 not found in lsusb. This setup is for the M14x R3 controller."
  echo "         Continuing anyway, but it will not work on a different controller."
fi

echo "== 3/7 Checking the Alien Head zone patch is installed =="
if python3 - <<'PY'
import sys
try:
    import alienfx.core.controller_m14xr3 as m
except Exception as e:
    print("cannot import controller:", e); sys.exit(1)
sys.exit(0 if hasattr(m.AlienFXControllerM14XR3, "ALIEN_HEAD") else 2)
PY
then
  echo "OK: installed AlienFX has ALIEN_HEAD (0x0080)."
else
  echo "The installed AlienFX does not have the Alien Head zone."
  echo "Run: $HERE/scripts/reinstall-alienfx.sh   then run this script again."
  exit 1
fi

echo "== 4/7 Checking the udev rule (lets your user talk to the USB device) =="
if grep -qs "0525" /etc/udev/rules.d/*.rules; then
  echo "A udev rule mentioning 0525 already exists. Leaving it alone."
else
  echo 'SUBSYSTEM=="usb", ATTR{idVendor}=="187c", ATTR{idProduct}=="0525", MODE:="666", GROUP="users"' \
    | sudo tee /etc/udev/rules.d/10-alienfx.rules >/dev/null
  sudo udevadm control --reload-rules && sudo udevadm trigger
  echo "Installed /etc/udev/rules.d/10-alienfx.rules"
fi

echo "== 5/7 Installing the theme =="
mkdir -p "$HOME_DIR/.config/alienfx"
TARGET="$HOME_DIR/.config/alienfx/mytheme.json"
if [ -f "$TARGET" ] && ! cmp -s "$HERE/theme/mytheme.json" "$TARGET"; then
  BK="$TARGET.bak.$(date +%Y%m%d-%H%M%S)"
  cp "$TARGET" "$BK"
  echo "Existing theme differed; backed it up to $BK"
fi
cp "$HERE/theme/mytheme.json" "$TARGET"
python3 -m json.tool "$TARGET" >/dev/null && echo "Theme installed and valid: $TARGET"

echo "== 6/7 Installing the systemd services =="
for UNIT in alienfx-lighting.service alienfx-lighting-resume.service; do
  sed -e "s|__USER__|$USER_NAME|g" -e "s|__HOME__|$HOME_DIR|g" \
      "$HERE/systemd/$UNIT" | sudo tee "/etc/systemd/system/$UNIT" >/dev/null
done
sudo systemctl daemon-reload
sudo systemctl enable alienfx-lighting.service
sudo systemctl start alienfx-lighting.service || echo "Service start reported a problem; see: journalctl -u alienfx-lighting.service"

echo "== 7/7 Installing the alienware-fx and alienfx-smart commands =="
mkdir -p "$HOME_DIR/.local/bin"
cp "$HERE/scripts/alienware-fx" "$HOME_DIR/.local/bin/alienware-fx"
cp "$HERE/scripts/alienfx-smart" "$HOME_DIR/.local/bin/alienfx-smart"
chmod +x "$HOME_DIR/.local/bin/alienware-fx" "$HOME_DIR/.local/bin/alienfx-smart"
case ":$PATH:" in
  *":$HOME_DIR/.local/bin:"*) echo "Installed: alienware-fx  (try: alienware-fx white)";;
  *) echo "Installed to $HOME_DIR/.local/bin/alienware-fx, but that folder is not in your PATH yet."
     echo "Log out and back in (or run: source ~/.profile) and it will be found.";;
esac

echo
echo "Done. The theme is applied at every boot."
echo "Optional (re-apply after suspend/hibernate; see README before enabling):"
echo "  sudo systemctl enable alienfx-lighting-resume.service"
echo "Check everything any time with: $HERE/scripts/check.sh"
