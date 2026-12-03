{ ... }:

# The wifnix platform: typed options plus one module per capability. Every
# capability reads `config.wifnix.*`; no interface name, regdomain or path is
# hardcoded in a capability module. Exposed as `nixosModules.wifnix` so other
# hardware can import this directory and set its own option values.
{
  imports = [
    ./options.nix
    ./interfaces.nix
    ./storage.nix
    ./recon.nix
    ./monitor.nix
    ./ap.nix
    ./wps.nix
    ./handshake.nix
    ./cracking.nix
    ./vpn.nix
    ./stealth.nix
  ];
}
