#!/usr/bin/env bash
# Quick radio / link overview for the wifi lab box.
# Read into the `wifi-info` command by modules/wifi.nix; PATH is injected there.
set -eu

mgmt=enp0s21f0u2u4

echo "== ip -br address =="
ip -br address || true
echo
echo "== management carrier ($mgmt) =="
ip -br link show "$mgmt" || true
echo
echo "== iw dev =="
iw dev || true
echo
echo "== rfkill =="
rfkill list || true
