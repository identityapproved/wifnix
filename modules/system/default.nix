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
    # Disabled: container runtimes that create veth/bridge interfaces not
    # needed on wifnix. Re-add with the "docker" group in base.nix to restore.
    # ./docker.nix
    # ./k3s.nix
  ];
}
