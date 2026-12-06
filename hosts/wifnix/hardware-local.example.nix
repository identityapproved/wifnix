{ ... }:

# Per-host radio override. You need this ONLY when the default bus heuristic
# (USB wireless = attacker, built-in PCI = AP) is wrong for your machine, e.g.
# two USB radios, no built-in radio, or you want the built-in card as attacker.
# For the last case prefer the one-liner `wifnix.swapRadioRoles = true;` in the
# host entry instead of this file.
#
# To use:
#   cp hosts/<host>/hardware-local.example.nix hosts/<host>/hardware-local.nix
#   $EDITOR hosts/<host>/hardware-local.nix
#   git add -f hosts/<host>/hardware-local.nix   # flakes only see tracked files
#   sudo nixos-rebuild switch --flake .#<host>
#
# hardware-local.nix is gitignored, so it stays local and is never pushed.
# The host entry imports it automatically when it exists.

{
  # Turn off the generic bus-based assignment and pin the two role names
  # yourself. Role names are the defaults wlan_atk (attacker) and wlan_ap (AP);
  # downstream config and your commands reference those names, never the device.
  wifnix.autoAssignRadios = false;

  # Pin by whatever is stable on your box. Match by driver (find each with
  # `ethtool -i <iface> | grep driver`) when the two radios use different
  # drivers, or by the permanent MAC: ATTR{address} at ACTION=="add" is the
  # burned-in MAC, read before macchanger randomizes it at use time, so it is
  # stable. Replace every <...> below with your own values.
  services.udev.extraRules = ''
    SUBSYSTEM=="net", ACTION=="add", ENV{DEVTYPE}=="wlan", DRIVERS=="<usb-wifi-driver>", NAME="wlan_atk"
    SUBSYSTEM=="net", ACTION=="add", ENV{DEVTYPE}=="wlan", DRIVERS=="<builtin-wifi-driver>", NAME="wlan_ap"
    # by MAC instead:
    # SUBSYSTEM=="net", ACTION=="add", ENV{DEVTYPE}=="wlan", ATTR{address}=="<permanent-mac>", NAME="wlan_atk"
  '';
}
