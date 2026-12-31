#!/usr/bin/env bash
set -euo pipefail
trap 'echo "ERROR: Fix could not be completed (line $LINENO)." >&2' ERR
if (( EUID != 0 )); then exec sudo bash "$0" "$@"; fi
unit=disable-gpp0-wakeup.service
file=/etc/systemd/system/$unit
status() { awk '$1 == "GPP0" {print $3; exit}' /proc/acpi/wakeup; }
if [[ ! -r /proc/acpi/wakeup ]]; then echo 'ERROR: ACPI wakeup interface unavailable.' >&2; exit 1; fi
before=$(status)
case "$before" in
  '*enabled'|'*disabled') ;;
  *) echo 'ERROR: GPP0 not found or status unrecognised.' >&2; exit 1;;
esac
printf 'GPP0 before: %s\n' "$before"
# Avoid competing with Bazzite's built-in wake workaround.
if systemctl list-unit-files --no-legend | grep -Ei 'gigabyte.*wake|wake.*gigabyte' | grep -qE '[[:space:]]enabled([[:space:]]|$)'; then
  echo 'ERROR: A Gigabyte wake-fix unit appears enabled. Disable it before using this script.' >&2; exit 1
fi
if [[ "$before" == '*disabled' ]] && systemctl is-enabled --quiet "$unit" && systemctl is-active --quiet "$unit"; then
  echo 'SUCCESS: GPP0 already disabled and persistent service enabled and active.'
  echo 'No changes needed. Test suspend to confirm the sleep issue is resolved.'
  exit 0
fi
mkdir -p /etc/systemd/system
cat > "$file" <<'UNIT'
[Unit]
Description=Disable GPP0 ACPI wake source

[Service]
Type=oneshot
ExecStart=/usr/bin/sh -ec 'if grep -Eq "^GPP0[[:space:]].*\\*enabled" /proc/acpi/wakeup; then echo GPP0 > /proc/acpi/wakeup; fi; grep -Eq "^GPP0[[:space:]].*\\*disabled" /proc/acpi/wakeup'
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable "$unit"
systemctl restart "$unit"
after=$(status)
printf 'GPP0 after: %s\n' "$after"
if [[ "$after" != '*disabled' ]] || ! systemctl is-enabled --quiet "$unit" || ! systemctl is-active --quiet "$unit"; then
  echo 'ERROR: Could not verify persistent fix.' >&2; exit 1
fi
echo 'SUCCESS: GPP0 disabled and persistent boot service enabled.'
echo 'Reboot and run this script again to verify persistence. Test suspend separately.'
