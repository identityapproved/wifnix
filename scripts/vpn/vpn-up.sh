#!/usr/bin/env bash
# Pick a random WireGuard config from /etc/wireguard and bring it up as vpn0.
# Read into the `vpn-up` command and vpn.service by modules/vpn.nix; PATH is
# injected there. Run `sudo vpn-up` to test by hand.
set -euo pipefail

vpn_dir=/etc/wireguard
run_conf=/run/vpn/vpn0.conf

pick=$(find "$vpn_dir" -maxdepth 1 -type f -name '*.conf' | shuf -n1)
[ -n "$pick" ] || { echo "vpn-up: no *.conf in $vpn_dir" >&2; exit 1; }

install -d -m 700 /run/vpn
install -m 600 "$pick" "$run_conf"
echo "vpn-up: bringing up vpn0 from $(basename "$pick")"
exec wg-quick up "$run_conf"
