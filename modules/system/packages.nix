{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git
    vim
    zoxide
    curl
    wget
    htop
    bat
    ripgrep
    fd
    tmux
    tree
    lazydocker
    ethtool
    iw
    nil
    pyright
    bash-language-server
    marksman

    # general diagnostics (wifi-specific tools live in modules/wifnix/*)
    jq
    yq-go
    btop
    eza
    iproute2
    iputils
    usbutils
    pciutils
    lsof
    util-linux
  ];
}
