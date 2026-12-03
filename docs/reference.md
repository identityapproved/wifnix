# Reference: wifnix options and commands

The `wifnix.*` NixOS options parameterize the platform. Set them in a host entry
(`hosts/<name>/default.nix`); every capability module reads them, so no
interface name, regdomain or path is hardcoded in `modules/wifnix/`.

## Options

| Option | Type | Default | Meaning |
| :--- | :--- | :--- | :--- |
| `wifnix.user` | str | `enrollee` | Primary account name. Neutral by default so the built system carries no personal identity. |
| `wifnix.attackerInterface` | str | `wlo1` | Card used for attacks (managed / monitor / injection). |
| `wifnix.mgmtInterface` | str | `enp0s21f0u2u4` | Wired management interface, the ssh lifeline; keeps its permanent MAC. |
| `wifnix.regDomain` | str | `BO` | Wireless regulatory domain. BO is the most permissive in wireless-regdb and non-locating. |
| `wifnix.ap.interface` | str | `netgear_` | AP radio interface name (assigned by the udev rename). |
| `wifnix.ap.driver` | str | `mt76x2u` | Kernel driver of the AP USB radio, matched by udev to rename the interface. |
| `wifnix.paths.root` | str | `/srv/wifi` | Root for captures, handshakes, wordlists and logs. |
| `wifnix.stealth.macRandomization` | bool | `true` | Randomize wireless MACs per use (AP preStart and `wifi-mon-up`). |
| `wifnix.stealth.volatileLogs` | bool | `true` | Keep the systemd journal in RAM only (`Storage=volatile`). |

### Derived paths

With `wifnix.paths.root = "/srv/wifi"` (the default), `storage.nix` creates
`/srv/wifi/{captures,handshakes,wordlists,logs}`, mode 0750, owned by the
operator.

## Commands

Provided as real binaries on `PATH` (built with `writeShellApplication`, tools
pinned). Host defaults are injected at build time; an argument overrides them.

| Command | Arguments | Effect |
| :--- | :--- | :--- |
| `wifi-info` | - | Prints `ip -br address`, management carrier, `iw dev`, `rfkill list`. |
| `wifi-survey` | `[iface ...]` | Capability/power header plus visible APs, strongest first. No arg surveys every wifi interface. Needs root. |
| `wifi-mon-up` | `[iface]` | Brings the card down, randomizes its MAC, sets monitor mode, brings it up. Defaults to `wifnix.attackerInterface`. |
| `wifi-mon-down` | `[iface]` | Restores the burned-in MAC and managed mode. |
| `vpn-up` | - | Picks a random `*.conf` from `/etc/wireguard`, copies it to tmpfs, brings up `vpn0`. Run with `sudo`. |
| `vpn-down` | - | Tears down `vpn0`. |
| `wifnix-clean` | `[--wipe]` | Vacuums the journal, truncates `wtmp`/`btmp`/`lastlog`, removes shell history. `--wipe` also shreds files under `captures`/`handshakes`/`logs`. Manual only. |

## Lab AP

`ap.nix` runs a deliberately WPS-weak WPA2 AP on `wifnix.ap.interface`:

- SSID `wps`, PSK `wpstest12345`, band 2.4 GHz, channel 1, 802.11n.
- WPS external registrar on, fixed PIN `12345670`, lockout off (`ap_setup_locked = 0`).
- `hostapd` is rebuilt from source with `CONFIG_WPS=y` / `CONFIG_WPS2=y`.

This is a target to practise against, never to point at a real network.
