{ config, ... }:

# Box-specific layer: this machine's hardware and placement, expressed as
# `wifnix.*` option values. The generic system config and the wifnix platform
# are imported whole; everything hardware-specific lives here so other hosts
# reuse the platform unchanged.
let
  sshKeys = import ./secrets/ssh-keys.nix;
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system
    ../../modules/wifnix
  ];

  # What this box physically is. Other hosts override these.
  wifnix = {
    attackerInterface = "wlo1";          # managed/monitor/injection card
    mgmtInterface = "enp0s21f0u2u4";     # wired ssh lifeline (keeps permanent MAC)
    regDomain = "BO";                    # most permissive, non-locating
    ap = {
      interface = "netgear_";            # AP radio (renamed by udev)
      driver = "mt76x2u";                # its kernel driver, matched for the rename
    };
  };

  # Take over the existing account in place: keep uid 1000 so every file stays
  # owned by the operator, and point at the renamed home. Rename the home dir
  # itself once by hand before the switch (see docs/deploy.md).
  users.users.${config.wifnix.user} = {
    uid = 1000;
    home = "/home/enrollee";
  };

  users.users.${config.wifnix.user}.openssh.authorizedKeys.keys = sshKeys;

  system.stateVersion = "25.05";
}
