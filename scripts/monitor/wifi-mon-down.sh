#!/usr/bin/env bash
# Return a wifi interface to managed mode (default wlan_atk).
# Read into the `wifi-mon-down` command by modules/wifnix/monitor.nix.
set -eu

iface="${1:-wlan_atk}"

ip link set "$iface" down
# Restore the burned-in MAC that wifi-mon-up randomized, so managed mode is
# back to a clean, known state.
macchanger -p "$iface"
iw dev "$iface" set type managed
ip link set "$iface" up

echo "[+] $iface is now back in managed mode"
iw dev "$iface" info
