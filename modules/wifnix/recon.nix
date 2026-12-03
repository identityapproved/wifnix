{ pkgs, config, ... }:

# Recon: radio/link overview and an RF survey. Helpers are real scripts in
# scripts/recon, read in here with their tools pinned. wifi-info's hardcoded
# management interface is replaced with wifnix.mgmtInterface at build time.
let
  cfg = config.wifnix;
  tools = with pkgs; [ iproute2 iw util-linux coreutils gnugrep gawk ];

  wifiInfo = pkgs.writeShellApplication {
    name = "wifi-info";
    runtimeInputs = tools;
    text = builtins.replaceStrings
      [ "mgmt=enp0s21f0u2u4" ] [ "mgmt=${cfg.mgmtInterface}" ]
      (builtins.readFile ../../scripts/recon/wifi-info.sh);
  };

  wifiSurvey = pkgs.writeShellApplication {
    name = "wifi-survey";
    runtimeInputs = tools;
    text = builtins.readFile ../../scripts/recon/wifi-survey.sh;
  };
in
{
  environment.systemPackages = [ pkgs.wirelesstools wifiInfo wifiSurvey ];
}
