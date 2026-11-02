{ pkgs, ... }:

{
  networking.hostName = "nixos";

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

  services.getty.autologinUser = "identityapproved";
  systemd.oomd.enable = true;

  # Headless lab box: never suspend. Ignore the lid and mask all sleep targets
  # so neither logind nor anything else can power it down mid-session.
  services.logind.lidSwitch = "ignore";
  services.logind.lidSwitchExternalPower = "ignore";
  services.logind.lidSwitchDocked = "ignore";
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  users.users.identityapproved = {
    isNormalUser = true;
    description = "identityapproved";
    extraGroups = [ "wheel" "networkmanager" "docker" ];
  };

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  environment.enableAllTerminfo = true;
}
