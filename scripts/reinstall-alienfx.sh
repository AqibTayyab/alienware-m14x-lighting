#!/usr/bin/env bash
# (Re)install AlienFX from source and re-apply the Alien Head zone patch.
# Use this after a Mint upgrade, a reinstall, or if AlienFX was replaced/updated.
# Run as your normal user. Uses sudo for apt and the install step.
set -euo pipefail

SRC="$HOME/alienfx"
CTRL="alienfx/core/controller_m14xr3.py"

sudo apt update
sudo apt install -y git libcairo2-dev python3-gi python3-gi-cairo python3-setuptools python3-usb

if [ ! -d "$SRC/.git" ]; then
  git clone https://github.com/trackmastersteve/alienfx.git "$SRC"
fi
cd "$SRC"

if grep -q "ALIEN_HEAD" "$CTRL"; then
  echo "Patch already present in $SRC/$CTRL"
else
  cp "$CTRL" "$CTRL.bak"
  sed -i 's/^    LEFT_SPEAKER = 0x0040/    LEFT_SPEAKER = 0x0040\n    ALIEN_HEAD = 0x0080/' "$CTRL"
  sed -i 's/^            self.ZONE_LEFT_SPEAKER: self.LEFT_SPEAKER,/            self.ZONE_LEFT_SPEAKER: self.LEFT_SPEAKER,\n            "Alien Head": self.ALIEN_HEAD,/' "$CTRL"
  if [ "$(grep -c 'ALIEN_HEAD\|Alien Head' "$CTRL")" -ne 2 ]; then
    echo "Patch did not apply cleanly (the upstream file may have changed)." >&2
    echo "Restoring the original. Compare with code/controller_m14xr3.py from this folder." >&2
    cp "$CTRL.bak" "$CTRL"
    exit 1
  fi
  echo "Applied Alien Head patch to $SRC/$CTRL"
fi

sudo python3 setup.py install
sudo python3 setup.py install_data

echo
echo "Installed. Verify with: $(dirname "${BASH_SOURCE[0]}")/check.sh"
