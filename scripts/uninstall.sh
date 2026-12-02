#!/usr/bin/env bash
# Removes the boot/resume services. Leaves AlienFX, your theme, and the udev rule in place.
set -euo pipefail
for U in alienfx-lighting.service alienfx-lighting-resume.service; do
  sudo systemctl disable --now "$U" 2>/dev/null || true
  sudo rm -f "/etc/systemd/system/$U"
done
sudo systemctl daemon-reload
echo "Services removed. The controller keeps its last saved lighting; AlienFX and your theme were not touched."
echo "To also remove AlienFX itself:"
echo "  sudo rm -rf /usr/local/lib/python3.12/dist-packages/alienfx-*.egg /usr/local/bin/alienfx /usr/local/bin/alienfx-gtk"
