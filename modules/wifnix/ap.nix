{ pkgs, lib, config, ... }:

# Deliberately WPS-weak WPA2 access point on the AP radio, for practising online
# PIN and Pixie-Dust attacks from the attacker card on the same box. Test-only
# -- never point this at a real network. The box's own internet stays on the
# wired link; this radio is dedicated to the AP. Interface, regdomain and MAC
# policy come from wifnix.* options.
let
  cfg = config.wifnix;
  iface = cfg.ap.interface;
in
{
  # BSSID = the netdev MAC. On mac80211 the primary BSS always takes the
  # interface address, so set the MAC here, while the link is down, before
  # hostapd binds. -A draws a fresh random real-vendor MAC on every (re)start,
  # so the AP ties to no device. hostapd brings the link back up.
  systemd.services.hostapd.preStart = lib.optionalString cfg.stealth.macRandomization ''
    ${pkgs.iproute2}/bin/ip link set dev ${iface} down
    ${pkgs.macchanger}/bin/macchanger -A ${iface}
  '';

  services.hostapd = {
    enable = true;
    # nixpkgs' hostapd is built without CONFIG_WPS, so every wps_* key is
    # rejected as "unknown configuration item". Append WPS to its build config.
    # This is a from-source build (not cached), so the rebuild needs internet.
    package = pkgs.hostapd.overrideAttrs (prev: {
      extraConfig = prev.extraConfig + ''
        CONFIG_WPS=y
        CONFIG_WPS2=y
      '';
    });
    radios.${iface} = {
      # One USB radio = one band at a time. 2.4 GHz is the right choice for a
      # WPS target: WPS is a 2.4 GHz-era feature and that is where real consumer
      # routers expose it. 802.11n makes it behave like a modern AP, not bare
      # b/g. True simultaneous dual-band needs a second AP adapter.
      band = "2g";
      channel = 1;
      wifi4.enable = true;
      countryCode = cfg.regDomain;
      networks.${iface} = {
        ssid = "wps";
        authentication = {
          mode = "wpa2-sha1";
          wpaPassword = "wpstest12345";
        };
        # WPS external registrar, fixed known PIN, no lockout: the reaver target.
        # On success WPS hands back the WPA2 PSK, which is the whole point.
        settings = {
          eap_server = 1;
          wps_state = 2;
          ap_setup_locked = 0;
          ap_pin = "12345670";
          config_methods = "label virtual_display virtual_push_button";
          device_name = "wps";
          manufacturer = "wps";
          model_name = "wps-ap";
          model_number = "1";
          serial_number = "1";
          device_type = "6-0050F204-1";
        };
      };
    };
  };

  # Rogue-AP engine, kept available for the planned evil-twin work (roadmap).
  environment.systemPackages = [ pkgs.hostapd-mana ];
}
