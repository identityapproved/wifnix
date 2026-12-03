{ pkgs, ... }:

# WPA handshake / PMKID capture and inspection. hcxdumptool captures, hcxtools
# converts to hashcat mode 22000, aircrack-ng captures EAPOL, and tcpdump /
# tshark / termshark inspect the results. Captures land under
# wifnix.paths.root/captures (see storage.nix) and are gitignored.
{
  environment.systemPackages = with pkgs; [
    hcxdumptool
    hcxtools
    aircrack-ng
    tcpdump
    tshark
    termshark
  ];
}
