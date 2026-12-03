{ pkgs, ... }:

# Outbound privacy. vpn-up picks a random WireGuard config from /etc/wireguard
# and brings it up under a fixed, provider-agnostic interface (vpn0), so any
# number of provider configs can sit there under their own names with nothing to
# rename or relink. Secrets stay off the repo and off the nix store (the chosen
# config is copied to tmpfs for the run).
#
# The service is defined but NOT autostarted: run `sudo vpn-up` (or
# `systemctl start vpn`) to test first, then add wantedBy to enable at boot.
#
# MAC: the wired management link keeps its permanent MAC (stable ssh path).
# Both wireless radios are unmanaged (see interfaces.nix) and anonymized
# per-use instead (ap.nix preStart, wifi-mon-up).
let
  deps = with pkgs; [ wireguard-tools iproute2 iptables openresolv coreutils findutils ];

  vpnUp = pkgs.writeShellApplication {
    name = "vpn-up";
    runtimeInputs = deps;
    text = builtins.readFile ../../scripts/vpn/vpn-up.sh;
  };

  vpnDown = pkgs.writeShellApplication {
    name = "vpn-down";
    runtimeInputs = deps;
    text = builtins.readFile ../../scripts/vpn/vpn-down.sh;
  };
in
{
  systemd.services.vpn = {
    description = "Random WireGuard VPN on vpn0 (manual start until enabled)";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    # Intentionally no wantedBy: start by hand to test, then add
    #   wantedBy = [ "multi-user.target" ];
    # to autostart at boot.
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${vpnUp}/bin/vpn-up";
      ExecStop = "${vpnDown}/bin/vpn-down";
    };
  };

  networking.networkmanager.ethernet.macAddress = "permanent";

  environment.systemPackages = [ vpnUp vpnDown pkgs.macchanger ];
}
