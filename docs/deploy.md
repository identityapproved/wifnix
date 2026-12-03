# How-to: deploy wifnix to your own box

Goal: get the wifnix platform running on a NixOS machine you control.

## Prerequisites

- NixOS with flakes enabled (`experimental-features = nix-command flakes`).
- A wifi card that supports monitor mode and injection.
- A USB radio that can run as an AP (an mt76 dongle works here).
- Ideally a wired link for management, so ssh survives the radios switching
  into monitor/AP mode.
- Internet for the first build (`hostapd` is compiled from source with WPS).

## Steps

1. Get the repo:

   ```sh
   git clone <your-wifnix-remote> wifnix
   cd wifnix
   ```

2. Create your host entry. Copy the example and edit the values:

   ```sh
   cp -r hosts/wifnix hosts/myhost
   ```

   In `hosts/myhost/default.nix` set the `wifnix.*` values for your hardware
   (`attackerInterface`, `ap.interface`, `ap.driver`, `mgmtInterface`,
   `regDomain`). Drop your real `hardware-configuration.nix` into
   `hosts/myhost/` and put your ssh public key in
   `hosts/myhost/secrets/ssh-keys.nix` (gitignored; see the `.example`).

3. Register it in `flake.nix`:

   ```nix
   nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
     system = "x86_64-linux";
     modules = [ ./hosts/myhost ];
   };
   ```

4. Build without switching, to catch eval/build errors safely (and set
   `wifnix.user` to a neutral account, or leave the `enrollee` default):

   ```sh
   sudo nixos-rebuild build --flake .#myhost
   ```

5. Switch:

   ```sh
   sudo nixos-rebuild switch --flake .#myhost
   ```

## Taking over an existing box

To rename an existing operator account (e.g. `olduser` -> `enrollee`) and keep
all their files, pin the old uid and the new home in the host entry:

```nix
users.users.${config.wifnix.user} = { uid = 1000; home = "/home/enrollee"; };
```

With `users.mutableUsers = false` (set in `modules/system/base.nix`), the old
account is retired on switch and `enrollee` takes its uid, so every file stays
owned by the operator. Rename the home directory once, from a root shell that
is not inside it, before the switch:

```sh
sudo mv /home/olduser /home/enrollee
```

Because the uid is unchanged, the moved files are already owned by `enrollee`.

## Verify

```sh
wifi-info                 # shows your interfaces and rfkill state
sudo wifi-survey          # lists visible APs
wifi-mon-up               # attacker card into monitor mode, randomized MAC
iw dev                    # confirm the card reports type monitor
wifi-mon-down             # back to managed
command -v reaver pixiewps bully   # WPS tools present
```

The lab AP (`ap.nix`) should be broadcasting SSID `wps` on 2.4 GHz.

## Next

- Options: [reference.md](reference.md).
- How it fits together: [explanation.md](explanation.md).
- Problems: [troubleshooting.md](troubleshooting.md).
