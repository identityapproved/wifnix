{ pkgs, ... }:

# Offline cracking. hashcat runs mode 22000 (PMKID/EAPOL) against wordlists kept
# under wifnix.paths.root/wordlists (see storage.nix). aircrack-ng (in
# handshake.nix) also cracks captures directly.
{
  environment.systemPackages = [ pkgs.hashcat ];
}
