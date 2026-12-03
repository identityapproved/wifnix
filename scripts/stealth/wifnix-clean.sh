#!/usr/bin/env bash
# On-demand stealth cleanup for the wifnix box. MANUAL ONLY -- never wired into a
# service or timer. Vacuums the journal, truncates login records, clears the
# invoking user's shell history, and (with --wipe) shreds capture artifacts
# under the wifnix data root. Read into `wifnix-clean` by modules/wifnix/stealth.nix;
# @ROOT@ is replaced with wifnix.paths.root at build time.
set -euo pipefail

root="@ROOT@"
wipe=0
[ "${1:-}" = "--wipe" ] && wipe=1

echo "[*] vacuuming journal"
journalctl --rotate || true
journalctl --vacuum-time=1s || true

echo "[*] truncating login records"
for f in /var/log/wtmp /var/log/btmp /var/log/lastlog; do
  if [ -e "$f" ]; then : > "$f"; fi
done

echo "[*] clearing shell history"
rm -f "${HOME}/.bash_history" "${HOME}/.zsh_history" 2>/dev/null || true

if [ "$wipe" -eq 1 ]; then
  echo "[*] shredding capture artifacts under $root"
  for d in captures handshakes logs; do
    [ -d "$root/$d" ] || continue
    find "$root/$d" -type f -exec shred -u {} + 2>/dev/null || true
  done
fi

echo "[+] wifnix-clean done"
