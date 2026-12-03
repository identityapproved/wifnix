#!/usr/bin/env bash
# Return a wifi interface to managed mode (default wlo1).
# Read into the `wifi-mon-down` command by modules/wifi.nix.
set -eu

iface="${1:-wlo1}"

ip link set "$iface" down
# Restore the burned-in MAC that wifi-mon-up randomized, so managed mode is
# back to a clean, known state.
macchanger -p "$iface"
iw dev "$iface" set type managed
ip link set "$iface" up

echo "[+] $iface is now back in managed mode"
iw dev "$iface" info
