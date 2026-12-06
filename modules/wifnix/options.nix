{ lib, ... }:

# The platform's knobs. Setting these (in a host entry) is how wifnix targets
# different hardware without touching any capability module.
{
  options.wifnix = {
    user = lib.mkOption {
      type = lib.types.str;
      default = "enrollee";
      description = "Primary account name. Neutral by default so the repo and the built system carry no personal identity.";
    };

    attackerInterface = lib.mkOption {
      type = lib.types.str;
      default = "wlan_atk";
      description = "Role name of the card used for attacks (managed / monitor / injection). A stable name, not a physical device: attack tooling always targets it, so swapping hardware changes no command.";
    };

    autoAssignRadios = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Assign the two radio role names automatically by bus: the USB wireless radio becomes the attacker, the built-in PCI radio the AP. Set false and supply your own udev rules (see hosts/<name>/hardware-local.nix) when that heuristic is wrong.";
    };

    swapRadioRoles = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Invert the bus-to-role mapping: the built-in PCI radio becomes the attacker and the USB radio the AP. The role names stay put, so this flips the physical cards without changing any downstream command. Only meaningful when autoAssignRadios is true.";
    };

    regDomain = lib.mkOption {
      type = lib.types.str;
      default = "BO";
      description = "Wireless regulatory domain. BO is the most permissive, non-locating choice.";
    };

    ap = {
      interface = lib.mkOption {
        type = lib.types.str;
        default = "wlan_ap";
        description = "Role name of the radio that hosts the lab AP. A stable name assigned by the bus rules (or your override), not a physical device.";
      };
    };

    paths.root = lib.mkOption {
      type = lib.types.str;
      default = "/srv/wifi";
      description = "Root directory for captures, handshakes, wordlists and logs.";
    };

    stealth = {
      macRandomization = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Randomize wireless MACs per use (AP preStart and wifi-mon-up).";
      };
      volatileLogs = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Keep the systemd journal in RAM only (Storage=volatile), leaving no on-disk log trail.";
      };
    };
  };
}
