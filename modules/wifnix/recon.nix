{ pkgs, ... }:

# Recon: radio/link overview and an RF survey. Helpers are real scripts in
# scripts/recon, read in here with their tools pinned.
let
  tools = with pkgs; [ iproute2 iw util-linux coreutils gnugrep gawk ];

  wifiInfo = pkgs.writeShellApplication {
    name = "wifi-info";
    runtimeInputs = tools;
    text = builtins.readFile ../../scripts/recon/wifi-info.sh;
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
