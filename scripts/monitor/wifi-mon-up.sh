#!/usr/bin/env bash
# Put a wifi interface into monitor mode (default wlo1, the attacker card).
# Read into the `wifi-mon-up` command by modules/wifi.nix.
set -eu

iface="${1:-wlo1}"

ip link set "$iface" down
# Anonymize the attacker card before it goes on air: fresh random real-vendor
# MAC each session, so monitor/injection never leaks the burned-in address.
macchanger -A "$iface"
iw dev "$iface" set type monitor
ip link set "$iface" up

echo "[+] $iface is now in monitor mode"
iw dev "$iface" info
