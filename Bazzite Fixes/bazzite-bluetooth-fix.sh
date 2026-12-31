#!/usr/bin/env bash
set -euo pipefail
trap 'echo "ERROR: installation failed (line $LINENO). Fix not confirmed." >&2' ERR

if (( EUID != 0 )); then
    exec sudo bash "$0" "$@"
fi

if ! grep -Eiq '^ID="?bazzite"?$' /etc/os-release; then
    echo 'This script is intended for Bazzite only.' >&2
    exit 1
fi
for cmd in curl sha256sum rpm-ostree install; do
    command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }
done

base='https://raw.githubusercontent.com/mparry96/GamePC-Fixes/main/Bazzite%20Fixes/rtl8761b-master%20%28Bluetooth%20FW%29'
dest=/etc/firmware/rtl_bt
arg=firmware_class.path=/etc/firmware
current=$(rpm-ostree kargs)
for word in $current; do
    if [[ $word == firmware_class.path=* && $word != "$arg" ]]; then
        echo "Existing custom firmware path: $word. Resolve this conflict before running the script." >&2
        exit 1
    fi
done

target=0x09a98a6b
# Only use the latest Realtek firmware report per controller in this boot.
reports=$(dmesg | awk '/RTL: fw version/ {for(i=1;i<=NF;i++) if($i ~ /^hci[0-9]+:$/) {v[$i]=$NF}} END {for(h in v) print h, v[h]}')
printf '\nCurrently reported Realtek firmware:\n%s\n' "${reports:-No firmware report found}"
printf 'Target firmware: %s\n' "$target"
# Multiple Realtek controllers cannot be reliably attributed to the UB500 by version alone.
verified=false
if [[ $(printf '%s\n' "$reports" | awk 'NF {n++} END {print n+0}') == 1 && $reports == *" $target" ]]; then
    verified=true
fi
checksums() {
    (cd "$1" && sha256sum --check --status <<'SUMS'
148baa25c3db17148047e2ca970b62b0a7a75b960b4762ea20f045b7977cff76  rtl8761bu_fw.bin
6c28a3f07c6a30ed208c4b64862a23f02b7d93543ea980edd24df16bab45095f  rtl8761bu_config.bin
SUMS
    )
}
active_path=$(cat /sys/module/firmware_class/parameters/path)
if [[ -d "$dest" ]] && checksums "$dest" && [[ " $current " == *" $arg "* ]]; then
    echo 'Persistent firmware files and boot parameter: VERIFIED'
    if [[ $verified == true && $active_path == /etc/firmware ]]; then
        echo 'SUCCESS: correct firmware 0x09a98a6b already loaded (single reported Realtek controller). No changes or reboot needed.'
        exit 0
    fi
    echo 'Installation already present. No files changed.'
    if [[ $active_path != /etc/firmware ]]; then
        echo 'Activation pending: reboot, then rerun this script.'
    else
        echo 'Activation not confirmed: inspect the controller reports above. With multiple controllers, identify the UB500 before declaring success.'
        exit 2
    fi
    exit 0
fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
for file in rtl8761bu_fw.bin rtl8761bu_config.bin; do
    curl --fail --location --silent --show-error --retry 3 --proto '=https' "$base/$file" -o "$tmp/$file"
done
(
    cd "$tmp"
    sha256sum --check <<'SUMS'
148baa25c3db17148047e2ca970b62b0a7a75b960b4762ea20f045b7977cff76  rtl8761bu_fw.bin
6c28a3f07c6a30ed208c4b64862a23f02b7d93543ea980edd24df16bab45095f  rtl8761bu_config.bin
SUMS
)
echo "Download and SHA-256 verification: SUCCESS"
install -d -m 755 "$dest"
for file in rtl8761bu_fw.bin rtl8761bu_config.bin; do
    if [[ -e "$dest/$file" ]] && ! cmp -s "$tmp/$file" "$dest/$file"; then
        cp -a -- "$dest/$file" "$dest/$file.backup.$(date +%s)"
    fi
    install -m 644 "$tmp/$file" "$dest/$file"
done
if command -v restorecon >/dev/null; then
    restorecon -R "$dest"
fi
if [[ " $current " != *" $arg "* ]]; then
    rpm-ostree kargs --append="$arg"
fi
checksums "$dest"
echo 'Persistent firmware installation: SUCCESS'
echo 'Target firmware: 0x09a98a6b'
echo 'Activation: not yet verified; reboot required.'
echo 'Run sudo reboot, then rerun this script to verify the loaded firmware.'
