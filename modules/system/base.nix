{ pkgs, config, ... }:

{
  networking.hostName = "wifnix";

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Kyiv";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "uk_UA.UTF-8";
    LC_IDENTIFICATION = "uk_UA.UTF-8";
    LC_MEASUREMENT = "uk_UA.UTF-8";
    LC_MONETARY = "uk_UA.UTF-8";
    LC_NAME = "uk_UA.UTF-8";
    LC_NUMERIC = "uk_UA.UTF-8";
    LC_PAPER = "uk_UA.UTF-8";
    LC_TELEPHONE = "uk_UA.UTF-8";
    LC_TIME = "uk_UA.UTF-8";
  };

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

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  environment.enableAllTerminfo = true;
}
