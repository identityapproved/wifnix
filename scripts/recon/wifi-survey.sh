#!/usr/bin/env bash
# RF survey for wifi interfaces: a capability/power header plus a scan of visible
# APs sorted by signal, for any card/adapter that can act as a wifi interface.
# With no argument it surveys every wifi interface it finds; pass one or more
# interface names to limit it. An interface must be in managed/station mode (not
# AP/monitor) to scan. Redirect to a file per run and diff runs to compare
# antenna configurations (attached vs detached). Needs root. Read into the
# `wifi-survey` command by modules/wifi.nix; PATH is injected there.
# shellcheck disable=SC2016  # $2/$NF below are awk fields, not shell vars
set -eu

survey_one() {
  iface="$1"
  ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  wiphy="$(iw dev "$iface" info 2>/dev/null | awk '/wiphy/{print $2; exit}')"
  phy="phy${wiphy:-?}"

  ip link set "$iface" up || true
  scan="$(iw dev "$iface" scan 2>/dev/null || true)"
  parsed="$(printf '%s\n' "$scan" | awk '
    /^BSS /         { if (seen) print sig"\t"ch"\t"ssid"\t"bss;
                      bss=$2; sub(/\(.*/, "", bss); sig=-999; ssid="<hidden>"; ch="?"; seen=1 }
    /signal:/       { sig=$2 }
    /SSID:/         { s=$0; sub(/[^:]*: ?/, "", s); if (s != "") ssid=s }
    /primary channel:/          { ch=$NF }
    /DS Parameter set: channel/ { ch=$NF }
    END             { if (seen) print sig"\t"ch"\t"ssid"\t"bss }
  ' | sort -rn)"

  echo "# wifi-survey  iface=$iface  $phy  $ts"
  echo
  echo "== capability / power =="
  iw dev "$iface" info 2>/dev/null | grep -E 'addr|type|channel|txpower' || true
  iw "$phy" info 2>/dev/null | grep -iE 'Available Antennas|Configured Antennas' || true
  iw reg get 2>/dev/null | awk '/^country/{print; exit}' || true
  echo
  echo "== visible APs (strongest first) =="
  printf 'signal\tch\tssid\tbssid\n'
  if [ -n "$parsed" ]; then
    printf '%s\n' "$parsed"
  else
    echo "(none -- is $iface in monitor/AP mode or rfkill-blocked?)"
  fi
  echo
  count="$([ -n "$parsed" ] && printf '%s\n' "$parsed" | grep -c . || echo 0)"
  strong="$(printf '%s\n' "$parsed" | head -n1 | cut -f1)"
  weak="$(printf '%s\n' "$parsed" | tail -n1 | cut -f1)"
  echo "== summary =="
  echo "interface : $iface"
  echo "aps_seen  : $count"
  echo "strongest : ${strong:-NA} dBm"
  echo "weakest   : ${weak:-NA} dBm   (approx sensitivity reach)"
}

# Interfaces: the ones given as arguments, or every wifi netdev the kernel knows
# (skipping p2p control devices, which cannot scan).
ifaces=("$@")
if [ "${#ifaces[@]}" -eq 0 ]; then
  mapfile -t ifaces < <(iw dev | awk '/Interface/{print $2}' | grep -v '^p2p-dev')
fi

if [ "${#ifaces[@]}" -eq 0 ]; then
  echo "wifi-survey: no wifi interfaces found" >&2
  exit 1
fi

first=1
for iface in "${ifaces[@]}"; do
  [ "$first" -eq 1 ] || { echo; echo "----------------------------------------"; echo; }
  first=0
  survey_one "$iface"
done
