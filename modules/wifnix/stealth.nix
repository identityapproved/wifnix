{ pkgs, lib, config, ... }:

# Central stealth policy. Per-use MAC randomization already happens in the AP
# preStart (ap.nix) and wifi-mon-up (monitor.nix), gated by
# wifnix.stealth.macRandomization. This module adds log hygiene and an on-demand
# cleaner. Nothing here runs automatically beyond journald storage.
let
  cfg = config.wifnix;

  wifnixClean = pkgs.writeShellApplication {
    name = "wifnix-clean";
    runtimeInputs = with pkgs; [ systemd coreutils util-linux findutils ];
    text = builtins.replaceStrings [ "@ROOT@" ] [ cfg.paths.root ]
      (builtins.readFile ../../scripts/stealth/wifnix-clean.sh);
  };
in
{
  # Keep the journal in RAM only, so a power-off leaves no on-disk log trail.
  services.journald.settings = lib.mkIf cfg.stealth.volatileLogs {
    Journal.Storage = "volatile";
  };

  environment.systemPackages = [ wifnixClean ];
}
