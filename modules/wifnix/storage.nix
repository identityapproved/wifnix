{ config, ... }:

# Working directories for captures, handshakes, wordlists and logs, rooted at
# wifnix.paths.root. Owned by the operator, group-readable, nothing world.
let
  root = config.wifnix.paths.root;
  user = config.wifnix.user;
in
{
  systemd.tmpfiles.rules = [
    "d ${root} 0750 ${user} users - -"
    "d ${root}/captures 0750 ${user} users - -"
    "d ${root}/handshakes 0750 ${user} users - -"
    "d ${root}/wordlists 0750 ${user} users - -"
    "d ${root}/logs 0750 ${user} users - -"
  ];
}
