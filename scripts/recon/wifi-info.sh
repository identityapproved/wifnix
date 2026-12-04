#!/usr/bin/env bash
# Quick radio / link overview for the wifi box.
# Read into the `wifi-info` command by modules/wifi.nix; PATH is injected there.
set -eu

echo "== ip -br address =="
ip -br address || true
echo
echo "== management carrier (wired en*) =="
ip -br link | grep '^en' || true
echo
echo "== iw dev =="
iw dev || true
echo
echo "== rfkill =="
rfkill list || true
