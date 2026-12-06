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

   In `hosts/myhost/default.nix` set `wifnix.regDomain` for your location. The
   two radios are assigned automatically by bus (USB = attacker, built-in = AP),
   so no radio options are needed for the common layout; use
   `wifnix.swapRadioRoles = true` to make the built-in card the attacker, or a
   `hardware-local.nix` for anything more specific (see the `.example`). Drop
   your real `hardware-configuration.nix` into `hosts/myhost/` and put your ssh
   public key in `hosts/myhost/secrets/ssh-keys.nix` (gitignored; see the
   `.example`).

   Mount filesystems by label (`/dev/disk/by-label/nixos`,
   `/dev/disk/by-label/BOOT`), not by UUID: a reinstall that recreates them
   with `mkfs.ext4 -L nixos` and `mkfs.fat -n BOOT` then needs no edit, while
   a stale UUID leaves the box unbootable.

   A flake only sees files git tracks or has staged, so stage the gitignored
   key file once (it stays out of every commit unless you commit it):

   ```sh
   git add -f hosts/myhost/secrets/ssh-keys.nix
   ```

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

## Update

```sh
git pull --ff-only
sudo nixos-rebuild switch --flake .#myhost
```

Use `git pull --ff-only`, never `git reset --hard origin/main`: the reset
deletes the staged `ssh-keys.nix` and restores tracked files over your local
copies, and the next build fails or, worse, boots with the wrong hardware
config. `pull --ff-only` keeps the staged file and refuses rather than
overwrite.

## VPN configs

`vpn-up` picks a random `*.conf` from `/etc/wireguard` and brings it up as
`vpn0`. The configs hold private keys, so they are never in the repo; copy
them in by hand, root-owned and mode 600:

```sh
sudo install -m600 -o root -g root ~/wg-*.conf /etc/wireguard/
rm ~/wg-*.conf
```

No rebuild is needed; the next `vpn-up` sees them.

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

## Access without passwords

No account has a password: ssh is key-only, the console autologs the operator,
`sudo` needs no password for `wheel`, and root is locked. A failed boot still
gives a console root shell (`boot.initrd.systemd.emergencyAccess`). If you add
a declarative password instead, keep `users.mutableUsers = false` paired with
`hashedPasswordFile`; with neither, the switch locks every way to escalate.
Before closing the session that ran a switch, check a second login path:

```sh
ssh <box> 'sudo -n true && echo SUDO_OK'
```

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
