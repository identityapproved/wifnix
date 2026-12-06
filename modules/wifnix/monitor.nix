{ pkgs, config, ... }:

# Monitor-mode toggles for the attacker card. The scripts default to
# wifnix.attackerInterface (injected at build time, overridable by argument) and
# anonymize the card on the way up, restoring the burned-in MAC on the way down.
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
