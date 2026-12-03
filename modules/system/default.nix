{ ... }:

# Generic host configuration, independent of the wifi-pentest platform and of
# any one machine's hardware. Imported whole by each host.
{
  imports = [
    ./base.nix
    ./boot.nix
    ./ssh.nix
    ./shell.nix
    ./tmux.nix
    ./neovim.nix
    ./networking.nix
    ./packages.nix
    ./docker.nix
    ./k3s.nix
  ];
}
