{ pkgs, ... }:

let
  wifiInterface = "wlo1";

  # Helpers live as real scripts in ../scripts and are read in here, not
  # inlined. runtimeInputs pins their tools (iw was previously only on ambient
  # PATH) so they work regardless of what else is installed.
  helperTools = with pkgs; [ iproute2 iw util-linux ];
  mkHelper = name:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = helperTools;
      text = builtins.readFile (../scripts + "/${name}.sh");
    };
in
{
  # Keep the wired management path simple: DHCP on the USB Ethernet NIC.
  # Reserve the address on OpenWrt instead of hardcoding it here.
  networking.networkmanager.unmanaged = [ "interface-name:${wifiInterface}" ];

  services.udev.extraRules = ''
  SUBSYSTEM=="net", ACTION=="add", DRIVERS=="mt76x2u", NAME="netgear_"
  '';

  environment.systemPackages = with pkgs; [
    jq
    yq-go
    btop
    eza
    iproute2
    iputils
    usbutils
    pciutils
    lsof
    util-linux
    wirelesstools
    hostapd-mana
    aircrack-ng
    hcxdumptool
    hcxtools
    tcpdump
    tshark
    termshark
    hashcat
  ] ++ [
    (mkHelper "wifi-info")
    (mkHelper "wifi-mon-up")
    (mkHelper "wifi-mon-down")
  ];

  systemd.tmpfiles.rules = [
    "d /srv/wifi 0750 identityapproved users - -"
    "d /srv/wifi/captures 0750 identityapproved users - -"
    "d /srv/wifi/handshakes 0750 identityapproved users - -"
    "d /srv/wifi/wordlists 0750 identityapproved users - -"
    "d /srv/wifi/logs 0750 identityapproved users - -"
  ];
}
