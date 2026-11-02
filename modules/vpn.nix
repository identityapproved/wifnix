{ pkgs, ... }:

# Outbound privacy: at boot, pick a random WireGuard config from a drop-in
# directory and bring it up under a fixed, provider-agnostic interface name
# (vpn0). Drop any number of provider configs (keep their own names, e.g.
# wg-KS-32.conf) into vpnDir, 0600 root -- nothing to rename or relink, and the
# interface is never named after the provider. Secrets stay out of this repo
# and off the nix store; the chosen config is copied to tmpfs for the run.
#
# Also: real per-connection MAC randomization on wifi only; wired keeps its
# permanent MAC (the AP netgear_ and attacker wlo1 are unmanaged, so randomize
# those per-use with macchanger / hostapd `bssid`).
let
  vpnDir = "/etc/wireguard/vpn.d";
  iface = "vpn0";
  runConf = "/run/vpn/${iface}.conf";

  vpnUp = pkgs.writeShellScript "vpn-up" ''
    set -eu
    pick=$(find ${vpnDir} -maxdepth 1 -type f -name '*.conf' | shuf -n1)
    [ -n "$pick" ] || { echo "no wg configs in ${vpnDir}" >&2; exit 1; }
    install -d -m 700 /run/vpn
    install -m 600 "$pick" ${runConf}
    echo "vpn: bringing up ${iface} from $(basename "$pick")"
    exec wg-quick up ${runConf}
  '';

  vpnDown = pkgs.writeShellScript "vpn-down" ''
    set -eu
    [ -f ${runConf} ] && wg-quick down ${runConf} || true
    rm -f ${runConf}
  '';
in
{
  systemd.services.vpn = {
    description = "Random WireGuard VPN on a provider-agnostic interface (${iface})";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    # wg-quick is a shell script that shells out to all of these.
    path = with pkgs; [ wireguard-tools iproute2 iptables openresolv coreutils findutils ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = vpnUp;
      ExecStop = vpnDown;
    };
  };

  networking.networkmanager.wifi.macAddress = "random";
  networking.networkmanager.ethernet.macAddress = "permanent";

  environment.systemPackages = with pkgs; [ macchanger wireguard-tools ];
}
