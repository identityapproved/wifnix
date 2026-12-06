{ config, lib, ... }:

# Box-specific layer: this machine's placement and account, expressed as
# `wifnix.*` option values. The generic system config and the wifnix platform
# are imported whole. Radio roles are assigned automatically by bus (USB =
# attacker, built-in = AP), so no radio hardware is named here; a host whose
# layout differs drops a hosts/<name>/hardware-local.nix (see the .example).
let
  sshKeys = import ./secrets/ssh-keys.nix;
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system
    ../../modules/wifnix
  ] ++ lib.optional (builtins.pathExists ./hardware-local.nix) ./hardware-local.nix;

  wifnix = {
    regDomain = "BO";
  };

  # Take over the existing account in place: keep uid 1000 so every file stays
  # owned by the operator, and point at the renamed home. Rename the home dir
  # itself once by hand before the switch (see docs/deploy.md).
  users.users.${config.wifnix.user} = {
    uid = 1000;
    home = "/home/enrollee";
    openssh.authorizedKeys.keys = sshKeys;
  };

  system.stateVersion = "25.05";
}
