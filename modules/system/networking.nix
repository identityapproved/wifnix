{ ... }:

{
  networking.firewall.allowedTCPPorts = [
    80
    8080
    5000
  ];

  # Declare the wired profiles so NetworkManager never auto-spawns
  # "Wired connection N" again; only these named profiles exist.
  networking.networkmanager.settings.main.no-auto-default = "*";

  networking.networkmanager.ensureProfiles.profiles = {
    # The single wired NIC carries two things at once: the DHCP uplink toward
    # the switch, and the IPv6 link-local management path the ssh lifeline uses.
    # A high route-metric makes the wifi uplink (lower default metric) win for
    # the default route whenever it is up; this is the default only when wifi is
    # down. IPv6 link-local MUST stay up or the direct-cable ssh path dies.
    switch-direct = {
      connection = {
        id = "switch-direct";
        type = "ethernet";
        autoconnect = true;
      };
      # Bind to whatever wired NIC exists: a USB adapter's name follows the
      # port it is plugged into, so a fixed interface-name breaks on replug.
      match.interface-name = "en*";
      ipv4 = {
        method = "auto";
        route-metric = 700;
      };
      ipv6.method = "link-local";
    };
  };
}
