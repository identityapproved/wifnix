{ pkgs, config, ... }:

{
  programs.zsh = {
    enable = true;

    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    ohMyZsh = {
      enable = true;
      theme = "random";
      plugins = [
        "git"
        "rust"
        "history"
        "python"
        "zoxide"
        "docker"
        "tmux"
        "docker-compose"
        "vi-mode"
      ];
    };

    loginShellInit = ''
      # Auto-start tmux on login (SSH or TTY)
      if command -v tmux >/dev/null 2>&1; then
        if [ -z "$TMUX" ] && [ -n "$PS1" ]; then
          exec tmux new-session -A -s main
        fi
      fi
    '';
  };

  users.defaultUserShell = pkgs.zsh;

  # zsh runs zsh-newuser-install whenever ~/.zshrc is missing; config lives in
  # /etc/zshrc, so seed an empty one. "f" only creates, never overwrites.
  systemd.tmpfiles.rules =
    let u = config.users.users.${config.wifnix.user}; in
    [ "f ${u.home}/.zshrc 0644 ${u.name} ${u.group} -" ];
}
