{ pkgs, ... }:

# Outbound privacy for this box: a Proton WireGuard tunnel as the default
# route, plus real per-connection MAC randomization on wifi only (wired keeps
# its real MAC). The Proton secret is NOT in this repo: wg-quick reads the full
# config from a file on disk (0600 root), placed from lainland-private so it
# survives rebuilds; restore it on a fresh install.
{
  networking.wg-quick.interfaces.proton = {
    configFile = "/etc/wireguard/proton.conf";
    autostart = true;
  };

  # MAC randomization: wifi only, real randomization each connection; the wired
  # management/uplink NIC keeps its permanent MAC. This applies only to
  # NetworkManager-managed wifi -- the AP (netgear_) and attacker (wlo1) are
  # unmanaged, so randomize those per-use with macchanger / hostapd `bssid`.
  networking.networkmanager.wifi.macAddress = "random";
  networking.networkmanager.ethernet.macAddress = "permanent";

  environment.systemPackages = with pkgs; [ macchanger wireguard-tools ];
}
