#!/usr/bin/env bash
# Put the attacker card into monitor mode via a dedicated monitor vif (mon0).
# Default base interface wlan_atk; read into the `wifi-mon-up` command by
# modules/wifnix/monitor.nix.
#
# A separate monitor vif, rather than flipping the base to monitor, is what
# mt76 and similar drivers need: their monitor RX is dead on the primary
# interface. It also leaves a clean managed base for scans.
set -eu

iface="${1:-wlan_atk}"
mon="mon0"

# Drop any stale vif from a previous run.
iw dev "$mon" del 2>/dev/null || true

# Randomize the radio first so the monitor vif inherits a fresh real-vendor MAC;
# injection then never leaks the burned-in address.
ip link set "$iface" down
macchanger -A "$iface"

# Dedicate the radio to the monitor vif; leave the base down to avoid contention.
iw dev "$iface" interface add "$mon" type monitor
ip link set "$mon" up

echo "[+] monitor vif $mon is up on $iface (base left down)"
iw dev "$mon" info
