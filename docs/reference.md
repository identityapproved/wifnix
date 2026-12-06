# Reference: wifnix options and commands

The `wifnix.*` NixOS options parameterize the platform. Set them in a host entry
(`hosts/<name>/default.nix`); every capability module reads them, so no
interface name, regdomain or path is hardcoded in `modules/wifnix/`.

## Options

| Option | Type | Default | Meaning |
| :--- | :--- | :--- | :--- |
| `wifnix.user` | str | `enrollee` | Primary account name. Neutral by default so the built system carries no personal identity. |
| `wifnix.attackerInterface` | str | `wlan_atk` | Role name of the attack card (managed / monitor / injection). A stable name, not a device; tooling targets it so swapping hardware changes no command. |
| `wifnix.ap.interface` | str | `wlan_ap` | Role name of the radio that hosts the lab AP. |
| `wifnix.autoAssignRadios` | bool | `true` | Assign the role names by bus: USB wireless = attacker, built-in PCI = AP. |
| `wifnix.swapRadioRoles` | bool | `false` | Invert the bus-to-role mapping (built-in = attacker, USB = AP). Names stay put; the physical cards trade places. |
| `wifnix.regDomain` | str | `BO` | Wireless regulatory domain. BO is the most permissive in wireless-regdb and non-locating. |
| `wifnix.paths.root` | str | `/srv/wifi` | Root for captures, handshakes, wordlists and logs. |
| `wifnix.stealth.macRandomization` | bool | `true` | Randomize wireless MACs per use (AP preStart and `wifi-mon-up`). |
| `wifnix.stealth.volatileLogs` | bool | `true` | Keep the systemd journal in RAM only (`Storage=volatile`). |

### Derived paths

With `wifnix.paths.root = "/srv/wifi"` (the default), `storage.nix` creates
`/srv/wifi/{captures,handshakes,wordlists,logs}`, mode 0750, owned by the
operator.

The operator is in the `wireshark` group (via `programs.wireshark`), so
`tshark`, `termshark` and `dumpcap` capture without `sudo` and write there
operator-owned.

### Radio assignment

With `autoAssignRadios = true` (the default), `interfaces.nix` writes two udev
rules that name the USB wireless radio `wlan_atk` (attacker) and the built-in
PCI radio `wlan_ap` (AP). Any host with that common layout needs no radio
config. `swapRadioRoles = true` flips which bus gets which name.

When the heuristic does not fit (two USB radios, no built-in radio, pinning by
MAC), set `autoAssignRadios = false` and add your own udev rules in
`hosts/<name>/hardware-local.nix` (gitignored; `git add -f` it so the flake sees
it). See `hosts/wifnix/hardware-local.example.nix`.

## Commands

Provided as real binaries on `PATH` (built with `writeShellApplication`, tools
pinned). Host defaults are injected at build time; an argument overrides them.

| Command | Arguments | Effect |
| :--- | :--- | :--- |
| `wifi-info` | - | Prints `ip -br address`, management carrier, `iw dev`, `rfkill list`. |
| `wifi-survey` | `[iface ...]` | Capability/power header plus visible APs, strongest first. No arg surveys every wifi interface. Needs root. |
| `wifi-mon-up` | `[iface]` | Creates a monitor vif `mon0` on the attack card's radio, randomizes the MAC, leaves the base down. Attack and capture tools target `mon0`. Base defaults to `wifnix.attackerInterface`. |
| `wifi-mon-down` | `[iface]` | Removes `mon0` and restores the base card to managed mode with its burned-in MAC. |
| `vpn-up` | - | Picks a random `*.conf` from `/etc/wireguard`, copies it to tmpfs, brings up `vpn0`. Run with `sudo`. |
| `vpn-down` | - | Tears down `vpn0`. |
| `wifnix-clean` | `[--wipe]` | Vacuums the journal, truncates `wtmp`/`btmp`/`lastlog`, removes shell history. `--wipe` also shreds files under `captures`/`handshakes`/`logs`. Manual only. |

## Lab AP

`ap.nix` runs a deliberately WPS-weak WPA2 AP on `wifnix.ap.interface`:

- SSID `wps`, PSK `wpstest12345`, band 2.4 GHz, channel 1, 802.11n.
- WPS external registrar on, fixed PIN `12345670`, lockout off (`ap_setup_locked = 0`).
- `hostapd` is rebuilt from source with `CONFIG_WPS=y` / `CONFIG_WPS2=y`.

This is a target to practise against, never to point at a real network.
