{ pkgs, config, ... }:

{
  networking.hostName = "wifnix";

  networking.networkmanager.enable = true;

  # Neutral on purpose: a public repo and a pentest box should not reveal
  # where the operator is. UTC clock, plain en_US locale throughout.
  time.timeZone = "UTC";

  i18n.defaultLocale = "en_US.UTF-8";

  services.getty.autologinUser = config.wifnix.user;
  systemd.oomd.enable = true;

  # Headless box: never suspend. Ignore the lid and mask all sleep targets
  # so neither logind nor anything else can power it down mid-session.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  users.users.${config.wifnix.user} = {
    isNormalUser = true;
    description = "wifnix operator";
    extraGroups = [ "wheel" "networkmanager" ];  # add "docker" back with docker.nix
  };

  # Fully declarative accounts: no imperatively-created users, and the old
  # pre-rename account is retired on switch (frees its uid). Safe here -- SSH is
  # key-only and the console autologs the operator, so there are no passwords to
  # manage declaratively.
  users.mutableUsers = false;

  # Because the operator has no declarative password, sudo must not demand one;
  # access is already gated by the SSH key and the physical console. Without
  # this, mutableUsers = false locks the password and sudo-over-ssh dies.
  security.sudo.wheelNeedsPassword = false;

  # root is locked too, so the initrd emergency shell must not ask for it;
  # otherwise a failed root mount leaves no shell at all. Console only.
  boot.initrd.systemd.emergencyAccess = true;

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  environment.enableAllTerminfo = true;

  # Flake repo: enable the modern nix CLI (nixos-rebuild --flake, nix run).
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
