#!/usr/bin/env bash
# Read-only health check. Sends nothing to the hardware.
echo "--- Which alienfx copies exist (first one is what 'alienfx' runs) ---"
which -a alienfx 2>/dev/null || echo "none found in PATH"
echo
echo "--- Lighting controller on USB ---"
lsusb | grep -i 187c || echo "NOT FOUND (expected 187c:0525)"
echo
echo "--- udev rule ---"
grep -s 0525 /etc/udev/rules.d/*.rules || echo "no rule mentioning 0525"
echo
echo "--- Installed copy has Alien Head zone? ---"
python3 - <<'PY'
try:
    import alienfx.core.controller_m14xr3 as m
    print("yes" if hasattr(m.AlienFXControllerM14XR3, "ALIEN_HEAD") else "NO - run scripts/reinstall-alienfx.sh")
except Exception as e:
    print("cannot import alienfx:", e)
PY
echo
echo "--- Theme file ---"
if python3 -m json.tool "$HOME/.config/alienfx/mytheme.json" >/dev/null 2>&1; then
  echo "valid: $HOME/.config/alienfx/mytheme.json"
else
  echo "MISSING or INVALID: $HOME/.config/alienfx/mytheme.json"
fi
echo
echo "--- Services ---"
for U in alienfx-lighting.service alienfx-lighting-resume.service; do
  printf '%-40s enabled=%s  last-result=%s\n' "$U" \
    "$(systemctl is-enabled "$U" 2>/dev/null || true)" \
    "$(systemctl show -p Result --value "$U" 2>/dev/null || echo unknown)"
done
echo
echo "Last boot-service log lines:"
journalctl -u alienfx-lighting.service -n 5 --no-pager 2>/dev/null || true
