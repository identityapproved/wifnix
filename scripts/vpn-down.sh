#!/usr/bin/env bash
# Tear down the vpn0 tunnel that vpn-up brought up.
# Read into the `vpn-down` command and vpn.service by modules/vpn.nix.
set -euo pipefail

run_conf=/run/vpn/vpn0.conf

if [ -f "$run_conf" ]; then
  wg-quick down "$run_conf" || true
fi
rm -f "$run_conf"
