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
      default = "wlo1";
      description = "Wireless card used for attacks (managed / monitor / injection).";
    };

    mgmtInterface = lib.mkOption {
      type = lib.types.str;
      default = "enp0s21f0u2u4";
      description = "Wired management interface, the ssh lifeline; keeps its permanent MAC.";
    };

    regDomain = lib.mkOption {
      type = lib.types.str;
      default = "BO";
      description = "Wireless regulatory domain. BO is the most permissive, non-locating choice.";
    };

    ap = {
      interface = lib.mkOption {
        type = lib.types.str;
        default = "netgear_";
        description = "AP radio interface name (assigned by the udev rename below).";
      };
      driver = lib.mkOption {
        type = lib.types.str;
        default = "mt76x2u";
        description = "Kernel driver of the AP USB radio, matched by udev to rename the interface.";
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
