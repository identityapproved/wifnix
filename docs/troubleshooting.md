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

## The AP radio keeps a wrong or drifting interface name

Cause: USB radios enumerate in different order across boots.

Fix: `interfaces.nix` renames the radio by driver
(`DRIVERS=="${wifnix.ap.driver}"`), not by slot. Confirm your radio's driver:

```sh
ethtool -i <iface> | grep driver
```

Set `wifnix.ap.driver` to that value in your host entry.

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

Fix: use the wired link (the `switch-direct` profile) for ssh. It keeps its permanent MAC
and stays NetworkManager-managed on purpose, so it survives the radios changing
mode. See [explanation.md](explanation.md#stealth-model).
