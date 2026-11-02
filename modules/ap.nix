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
      band = "2g";
      channel = 1;
      countryCode = "UA";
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
