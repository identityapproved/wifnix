{ config, ... }:

# Interface ownership and naming, driven by options.
let
  cfg = config.wifnix;
in
{
  # Neither wireless radio is NetworkManager-managed: the AP belongs to hostapd,
  # the attacker card is driven by hand (monitor mode / injection). The wired
  # management link stays managed as the ssh lifeline.
  networking.networkmanager.unmanaged = [
    "interface-name:${cfg.attackerInterface}"
    "interface-name:${cfg.ap.interface}"
  ];

  # Rename the AP USB radio deterministically by its driver, so its name is
  # stable regardless of USB enumeration order.
  services.udev.extraRules = ''
    SUBSYSTEM=="net", ACTION=="add", DRIVERS=="${cfg.ap.driver}", NAME="${cfg.ap.interface}"
  '';
}
