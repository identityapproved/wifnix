{ pkgs, ... }:

# Attacker-side WPS tooling: online PIN brute force (reaver, bully) and offline
# Pixie-Dust (pixiewps). Exercised against wifnix's own WPS-weak lab AP (ap.nix)
# from the attacker card -- a self-contained, authorized target only.
{
  environment.systemPackages = with pkgs; [ reaverwps-t6x pixiewps bully ];
}
