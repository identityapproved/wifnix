#!/usr/bin/env bash
# Tear down monitor mode: remove the mon0 vif and return the attacker card to a
# clean managed state (default base wlan_atk). Read into the `wifi-mon-down`
# command by modules/wifnix/monitor.nix.
set -eu

iface="${1:-wlan_atk}"
mon="mon0"

# Remove the monitor vif if present.
iw dev "$mon" del 2>/dev/null || true

# Restore the burned-in MAC that wifi-mon-up randomized and bring the base back
# up managed, ready for scans.
ip link set "$iface" down
macchanger -p "$iface"
iw dev "$iface" set type managed
ip link set "$iface" up

echo "[+] $iface is back in managed mode ($mon removed)"
iw dev "$iface" info
