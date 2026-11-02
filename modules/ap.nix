{ ... }:

# Wi-Fi lab AP target: a deliberately WPS-weak WPA2 access point on the MT76
# USB adapter (netgear_), for practising online PIN and Pixie-Dust attacks from
# wlo1 on the same box. Lab-only -- never point this at a real network. The
# box's own internet stays on the wired link; this radio is dedicated to the AP.
{
  # hostapd needs the adapter to itself, so keep NetworkManager off it. This
  # list merges with wifi.nix's wlo1 entry rather than replacing it.
  networking.networkmanager.unmanaged = [ "interface-name:netgear_" ];

  services.hostapd = {
    enable = true;
    radios.netgear_ = {
      # One USB radio = one band at a time. 2.4 GHz is the right choice for a
      # WPS target: WPS is a 2.4 GHz-era feature and that is where real
      # consumer routers expose it. For other modules flip to band = "5g",
      # channel = 36; true simultaneous dual-band needs a second AP adapter.
      # 802.11n (wifi4) makes it behave like a real modern AP, not bare b/g.
      band = "2g";
      channel = 1;
      wifi4.enable = true;
      # Most permissive regdomain in wireless-regdb: full 2.4/5 GHz width, 1 W,
      # no DFS/indoor limits. Deliberately NOT the real location, so it leaks
      # nothing in this public repo while keeping every channel available.
      countryCode = "BO";
      networks.netgear_ = {
        ssid = "wps-lab";
        authentication = {
          mode = "wpa2-sha1";
          wpaPassword = "labtest12345";
        };
        # WPS external registrar, fixed known PIN, no lockout: the reaver target.
        # On success WPS hands back the WPA2 PSK, which is the whole point.
        # settings is freeform hostapd.conf (key = value).
        settings = {
          eap_server = 1;
          wps_state = 2;
          ap_setup_locked = 0;
          ap_pin = "12345670";
          config_methods = "label virtual_display virtual_push_button";
          device_name = "wps-lab";
          manufacturer = "lab";
          model_name = "lab-ap";
          model_number = "1";
          serial_number = "1";
          device_type = "6-0050F204-1";
        };
      };
    };
  };
}
