{ pkgs, config, ... }:

# Monitor-mode toggles for the attacker card. wifi-mon-up creates a dedicated
# monitor vif (mon0) on the card's radio, randomizes the MAC, and leaves the
# base interface down; wifi-mon-down removes the vif and restores the burned-in
# MAC. A separate vif is what mt76 and similar drivers need - their monitor RX
# is dead when the primary interface itself is flipped to monitor. The scripts
# default to wifnix.attackerInterface (injected at build time, overridable by
# argument).
let
  cfg = config.wifnix;
  tools = with pkgs; [ iproute2 iw macchanger coreutils ];

  mkMon = name: pkgs.writeShellApplication {
    inherit name;
    runtimeInputs = tools;
    text = builtins.replaceStrings
      [ ''"''${1:-wlan_atk}"'' ] [ ''"''${1:-${cfg.attackerInterface}}"'' ]
      (builtins.readFile (../../scripts/monitor + "/${name}.sh"));
  };
in
{
  environment.systemPackages = [ (mkMon "wifi-mon-up") (mkMon "wifi-mon-down") ];
}
