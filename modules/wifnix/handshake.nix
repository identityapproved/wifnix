{ config, pkgs, ... }:

# WPA handshake / PMKID capture and inspection. hcxdumptool captures, hcxtools
# converts to hashcat mode 22000, aircrack-ng captures EAPOL, and tcpdump /
# tshark / termshark inspect the results. Captures land under
# wifnix.paths.root/captures (see storage.nix) and are gitignored.
#
# programs.wireshark installs a setcap dumpcap and a wireshark group; the
# operator joins it so tshark/termshark/dumpcap capture without sudo and write
# operator-owned into the capture dir. (A root-run tshark drops privileges in
# its capture child, which then cannot write the operator-owned dir.)
{
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark-cli;
  };
  users.users.${config.wifnix.user}.extraGroups = [ "wireshark" ];

  environment.systemPackages = with pkgs; [
    hcxdumptool
    hcxtools
    aircrack-ng
    tcpdump
    termshark
  ];
}
