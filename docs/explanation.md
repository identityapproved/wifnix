# Explanation: how wifnix is put together

wifnix is a NixOS flake split into a reusable platform and a thin per-box layer.
The goal is to describe a wifi rig once and point it at different hardware by
changing values, not code.

## The layers

- `flake.nix` pins nixpkgs (`nixos-25.05`) and exposes two things:
  `nixosConfigurations.wifnix` (this box) and `nixosModules.wifnix` (the
  platform, importable by any host).
- `hosts/<name>/` is one machine: its `hardware-configuration.nix`, its secrets,
  and the `wifnix.*` option values for its hardware. Nothing hardware-specific
  lives anywhere else.
- `modules/system/` is generic host config (users, ssh, shell, networking;
  docker and k3s ship but are disabled by default). It knows nothing about wifi.
- `modules/wifnix/` is the platform. `options.nix` declares the knobs; each
  other file is one capability that reads `config.wifnix.*`.
- `scripts/<group>/` holds the helper scripts, grouped by capability.

## Why options instead of hardcoded names

The old config hardcoded specific interface names across several modules.
Moving them into `wifnix.*` options (and assigning the radios by bus, below)
means a second machine with different adapters only needs its own
`hosts/<name>/` entry; the capability modules are untouched. The wired management link needs no option at all:
the `switch-direct` profile matches any `en*` NIC, because a USB adapter's
name changes with the port it is plugged into. That is the whole
extensibility story: the platform is hardware-agnostic, the host entry
supplies the facts.

## Radio roles and quick swap

The two radios are not even named in the host entry. `interfaces.nix` assigns
roles by bus: the USB wireless radio becomes `wlan_atk` (attacker - injectors
live on USB and are hot-swappable) and the built-in PCI radio becomes `wlan_ap`
(the AP). The names are roles, not devices, so attack tooling and `hostapd`
always target `wlan_atk` / `wlan_ap` and never a chipset.

That makes swapping hardware cheap. Unplug one USB injector and plug another:
udev renames it `wlan_atk` on `add`, and every command is unchanged. To flip
which bus plays which role (built-in card as attacker), set
`wifnix.swapRadioRoles = true` - one boolean, the names stay put, the physical
cards trade places. Only genuinely odd layouts (two USB radios, no built-in)
need an explicit `hosts/<name>/hardware-local.nix` with `autoAssignRadios =
false` and hand-written udev rules. Nothing about a specific box's chipsets
lives in the tracked platform or host source.

## How scripts get host values

Scripts stay plain and argument-driven, so they also work by hand. The module
injects the host default at build time with `builtins.replaceStrings` before
`writeShellApplication` wraps the text: `wifi-info`'s management interface and
the monitor scripts' default interface are substituted from options. Beyond
those, scripts take an interface argument.

## Stealth model

- MAC randomization is per use, not a NetworkManager setting, because both
  radios are unmanaged. The AP draws a fresh MAC in `hostapd`'s `preStart`;
  the attacker card draws one in `wifi-mon-up`, on the `mon0` monitor vif it
  creates. The wired management link keeps
  its permanent MAC so ssh never moves. The toggle is
  `wifnix.stealth.macRandomization`.
- Logs default to RAM only (`journald Storage=volatile`), so a power-off leaves
  no on-disk trail. `wifnix-clean` is an explicit, manual cleaner; it is never
  wired into a service or timer.

## Trade-offs

- One USB radio does one band at a time, so the lab AP is 2.4 GHz only;
  simultaneous dual-band needs a second AP adapter.
- `hostapd` with WPS is a from-source build (not in the binary cache), so any
  rebuild that touches it needs internet.
- `BO` is not the real location; it is chosen for the widest channel set and to
  leak nothing in a public repo. Real location-correct behaviour would need the
  true regdomain, set per host.

## Example: adding a second box

Copy `hosts/wifnix` to `hosts/laptop`, drop in its
`hardware-configuration.nix`, and add `nixosConfigurations.laptop` to
`flake.nix`. If the laptop has one USB injector and a built-in card, the radios
need no config at all - the bus rules assign them. Only an unusual layout needs
`wifnix.swapRadioRoles` or a `hardware-local.nix`. The platform modules do not
change.
