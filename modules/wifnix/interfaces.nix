{ config, lib, ... }:

# Interface ownership and naming, driven by options.
let
  cfg = config.wifnix;
  # Role names are stable; swapRadioRoles only chooses which bus gets which name.
  usbName = if cfg.swapRadioRoles then cfg.ap.interface else cfg.attackerInterface;
  pciName = if cfg.swapRadioRoles then cfg.attackerInterface else cfg.ap.interface;
in
{
  # Neither wireless radio is NetworkManager-managed: the AP belongs to hostapd,
  # the attacker card is driven by hand (monitor mode / injection). The wired
  # management link stays managed as the ssh lifeline.
  networking.networkmanager.unmanaged = [
    "interface-name:${cfg.attackerInterface}"
    "interface-name:${cfg.ap.interface}"
  ];

  # Identify the radios by bus, not by driver or slot: the USB wireless radio is
  # the attacker (injectors live on USB and are hot-swappable), the built-in PCI
  # radio hosts the AP. This keeps the platform hardware-agnostic - any host with
  # that common layout needs no radio config. When the heuristic is wrong (two
  # USB radios, no built-in, ...), set autoAssignRadios = false and supply your
  # own rules in hosts/<name>/hardware-local.nix.
  #
  # SUBSYSTEMS matches ANY parent in the chain, and a USB radio's chain runs up
  # through the USB host controller, which sits on PCI - so a USB radio matches
  # SUBSYSTEMS=="pci" too. The PCI rule must exclude anything with a USB parent
  # (SUBSYSTEMS!="usb"), or the USB radio matches both rules, loses the name race
  # to the real PCI radio, and falls back to its kernel name.
  services.udev.extraRules = lib.optionalString cfg.autoAssignRadios ''
    SUBSYSTEM=="net", ACTION=="add", ENV{DEVTYPE}=="wlan", SUBSYSTEMS=="usb", NAME="${usbName}"
    SUBSYSTEM=="net", ACTION=="add", ENV{DEVTYPE}=="wlan", SUBSYSTEMS=="pci", SUBSYSTEMS!="usb", NAME="${pciName}"
  '';
}
