<h3 align="center">
	wifnix
</h3>

<p align="center"><em>
	One flake that turns a box into a wifi auditing rig: recon, monitor mode,
	a WPS-weak lab AP to practise on, handshake/PMKID capture, cracking, VPN and
	stealth &mdash; all declarative, all driven by a handful of options.
</em></p>

This is my own rig, built to replicate and automate wifi techniques on hardware
I own. It is a standalone project, not tied to any course or lab service. Use it
only against networks you own or are authorized to test.

## (｡ᵕ °ㅁ° ).ᐟ.ᐟ.ᐟ Requirements

- NixOS with flakes enabled.
- A USB wifi radio that does **monitor mode + injection** (the attacker,
  auto-assigned `wlan_atk`). USB injectors are the reliable choice here.
- A second radio that can host an **AP** on 2.4 GHz for the lab target
  (a built-in card works, auto-assigned `wlan_ap`).
- Recommended: a wired link for management, so ssh survives the wireless radios
  going into monitor/AP mode.

## ⿻ Installation

Build it without switching first (safe, just evaluates and compiles):

```sh
sudo nixos-rebuild build --flake .#wifnix
```

Then switch when happy:

```sh
sudo nixos-rebuild switch --flake .#wifnix
```

The `hostapd` package is rebuilt from source with `CONFIG_WPS`, so the first
build needs internet. Your own box lives in `hosts/<name>/`; copy `hosts/wifnix`,
drop in your `hardware-configuration.nix` and ssh key, and add a
`nixosConfigurations.<name>` line in `flake.nix`. The two radios are assigned
automatically by bus (USB = attacker, built-in = AP), so most boxes set no radio
options; see the [reference](docs/reference.md) for `swapRadioRoles` and the
per-host override.

## (✿ᴗ͈ˬᴗ͈)⁾⁾ Usage

Commands land on `PATH` after a switch:

| Command | Does |
| :--- | :--- |
| `wifi-info` | radio / link / rfkill overview |
| `wifi-survey [iface]` | capability + power header and a scan of visible APs |
| `wifi-mon-up [iface]` | attacker card into monitor mode (randomized MAC) |
| `wifi-mon-down [iface]` | back to managed mode (restores the burned-in MAC) |
| `sudo vpn-up` / `sudo vpn-down` | random WireGuard config up/down on `vpn0` |
| `wifnix-clean [--wipe]` | journal vacuum + login-record/history wipe; `--wipe` shreds captures |

Interfaces default to the ones set in `hosts/wifnix`; pass an argument to
override.

### Supported interfaces

| Role | Mode | Assigned |
| :--- | :--- | :--- |
| Attacker (`wlan_atk`) | managed / monitor / injection | USB wireless radio (auto by bus) |
| AP (`wlan_ap`) | hostapd AP + WPS | built-in PCI radio (auto by bus) |
| Management | wired, permanent MAC | any `en*` NIC (auto) |

### Supported modes

| Capability | Status |
| :--- | :--- |
| Recon (survey / info) | done |
| Monitor mode | done |
| WPS attack tools (reaver, pixiewps, bully) | done |
| Handshake / PMKID capture (hcxdumptool, aircrack-ng) | done |
| Cracking (hashcat mode 22000) | done |
| WPS-weak lab AP (hostapd) | done |
| WireGuard VPN (`vpn0`) | done |
| Stealth (per-use MAC, volatile logs, cleaner) | done |
| Evil-twin / rogue AP | planned |
| Layer-2 mesh | planned |
| Quick NAT hotspot | planned |
| one-command orchestrator | planned |

Options are documented in [docs/reference.md](docs/reference.md); the
architecture is in [docs/explanation.md](docs/explanation.md).

## ┬┴┬┴┤･ω･)ﾉ Roadmap

- Layer-2 mesh (batman-adv / 802.11s) and a quick NAT hotspot.
- Evil-twin via `hostapd-mana` / `bettercap`.
- A one-command orchestrator over the stack (script vs native TBD).
- Travel-router targets as portable hardware: GL.iNet MT3000, Cudy TR3000.

## ❏ Documentation

- [deploy](docs/deploy.md): put wifnix on your own box
- [reference](docs/reference.md): every `wifnix.*` option and command
- [explanation](docs/explanation.md): how the flake and modules fit together
- [troubleshooting](docs/troubleshooting.md): fixes for common symptoms

## ⎙ Credits

- wiflux &mdash; the orchestrator this project takes after.
- aircrack-ng, hcxdumptool/hcxtools, reaver, pixiewps, bully, hashcat &mdash; the
  tools wifnix wires together.
- wifite2, airgeddon &mdash; benchmarks for the automation to come.

## (╭ರ_•́) License

wifnix is licensed under the GPL-3.0. Check the [LICENSE](LICENSE) file for more details.
