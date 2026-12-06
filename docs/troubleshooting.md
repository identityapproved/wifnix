# Troubleshooting

## hostapd fails with "unknown configuration item 'wps_state'"

Cause: the stock nixpkgs `hostapd` is built without `CONFIG_WPS`, so every
`wps_*` key is rejected.

Fix: `ap.nix` already overrides the package to append `CONFIG_WPS=y` and
`CONFIG_WPS2=y`. If you see this, you are running a cached stock `hostapd`;
rebuild with internet so the from-source `hostapd` is built:

```sh
sudo nixos-rebuild switch --flake .#<host>
```

Verify: `systemctl status hostapd` is active and `iw dev` shows the AP radio in
type `AP`.

## A radio gets the wrong role, or keeps a drifting name

Cause: the default assignment is by bus - USB wireless becomes `wlan_atk`
(attacker), built-in PCI becomes `wlan_ap` (AP). If your box does not fit that
layout (two USB radios, no built-in radio), the names land on the wrong cards.

Fix: confirm what each radio is:

```sh
ls -l /sys/class/net/*/device/subsystem   # ../bus/usb vs ../bus/pci
iw dev                                     # current names
```

- Built-in card should be the attacker instead? `wifnix.swapRadioRoles = true;`.
- Anything more specific (pin by MAC or driver): set
  `wifnix.autoAssignRadios = false;` and add udev rules in
  `hosts/<host>/hardware-local.nix` (copy the `.example`, `git add -f` it so the
  flake sees it), naming the radios `wlan_atk` and `wlan_ap`.

## The attacker card associates but reaver never gets M1

Symptom: reaver repeats `Sending EAPOL START` / `Receive timeout occurred`, the
AP deauthenticates it, and it never prints `Received M1` (so Pixie Dust cannot
start). A capture on the attacker shows only its own frames (`wlan.sa` = the
attacker MAC), none sourced from the AP.

Cause: the AP hears the attacker (it associates and deauths it), so transmit
works - but the attacker card is not receiving the AP's unicast WPS/EAP frames.
Some otherwise-capable Wi-Fi chipsets have weak or broken monitor-mode
RX/injection, built-in cards especially.

Fix: use a known-good USB injector as the attacker (it is auto-assigned
`wlan_atk`) and let the built-in radio host the AP. Confirm which side of the
exchange you actually receive:

```sh
sudo tshark -i wlan_atk -w cap.pcapng -f 'ether proto 0x888e'   # while reaver runs
tshark -r cap.pcapng -Y 'eap||eapol' -T fields -e wlan.sa -e wlan.da \
  -e eap.code -e wps.message_type
```

If no row has the AP as `wlan.sa`, that card's monitor RX is the problem; swap
in a different injector, or run the attack from a second machine against the AP.

## The attacker card gets grabbed by NetworkManager

Symptom: `wifi-mon-up` fails, or the card reconnects to wifi on its own.

Cause: NetworkManager is managing the interface.

Fix: both radios are listed in `interfaces.nix` under
`networking.networkmanager.unmanaged`, keyed by `wifnix.attackerInterface` and
`wifnix.ap.interface`. Make sure those option values match the real interface
names (`iw dev`). Verify:

```sh
nmcli device status   # the attacker and AP radios should read "unmanaged"
```

## wifi-survey shows no APs

Cause: the interface is in monitor/AP mode, or rfkill-blocked. A card can only
scan in managed/station mode.

Fix:

```sh
wifi-mon-down <iface>   # return to managed
rfkill list             # ensure the card is not soft/hard blocked
sudo wifi-survey <iface>
```

## ssh drops when bringing a radio up

Cause: management was going over a wireless link.

Fix: use the wired link (the `switch-direct` profile) for ssh. It keeps its
permanent MAC and stays NetworkManager-managed on purpose, so it survives the
radios changing mode. See [explanation.md](explanation.md#stealth-model).

## Build fails: "Path '.../ssh-keys.nix' does not exist in Git repository"

Cause: the key file is gitignored and not staged, so the flake cannot see it.
A `git reset --hard` also deletes a staged copy.

Fix: recreate it (the running system holds the key) and stage it:

```sh
printf '[ "%s" ]\n' \
  "$(cat /etc/ssh/authorized_keys.d/enrollee)" \
  > hosts/<host>/secrets/ssh-keys.nix
git add -f hosts/<host>/secrets/ssh-keys.nix
```

Update with `git pull --ff-only` from then on (see
[deploy.md](deploy.md#update)).

## Boot drops to emergency mode: "Dependency failed for /sysroot"

Cause: `hardware-configuration.nix` names a filesystem UUID that no longer
exists, typically after a reinstall recreated the filesystems.

Fix: hold Space at boot, pick the last generation that worked, then point
`fileSystems` at labels (`/dev/disk/by-label/nixos`, `/dev/disk/by-label/BOOT`)
and switch. Check before switching:

```sh
grep by- hosts/<host>/hardware-configuration.nix
```

Verify: only `by-label` lines, and the new generation boots.

## The wired link stays "disconnected"

Cause: NetworkManager makes no default wired profile here
(`no-auto-default = "*"`), so only `switch-direct` can configure it. It
matches any `en*` interface; an older config pinned one USB-adapter name,
which changes with the port.

Fix: rebuild from current `main`. To get online first, at the console:

```sh
sudo nmcli connection modify switch-direct \
  connection.interface-name <iface>
sudo nmcli connection up switch-direct
```

