{ pkgs, ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    initContent = builtins.readFile ../shell/zshrc;
    loginExtra = builtins.readFile ../shell/zprofile;
    envExtra = ''
      [[ -r "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"

      # pass-cli's default Linux kernel keyring backend fails with
      # NoStorageAccess on NixOS desktop sessions (nixpkgs#497155).
      # Prefer GNOME Keyring's D-Bus Secret Service when a session bus exists;
      # headless/SSH sessions keep the kernel-keyring default.
      if [[ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
        export PROTON_PASS_LINUX_KEYRING=dbus
      fi
    '';
    shellAliases = {
      ll = "ls -l";
      la = "ls -a";
      lla = "ls -la";
      cd = "z";
      update = "nix flake update /home/sly/.dotfiles";
      rebuild =
        if pkgs.stdenv.hostPlatform.isDarwin
        then "nix run /home/sly/.dotfiles#switch-personal"
        else "nix run /home/sly/.dotfiles#switch-nixos";
    };
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "sudo" ];
    };
  };

  programs.kitty = {
    enable = true;
    shellIntegration.enableZshIntegration = true;
    extraConfig = builtins.readFile ../terminal/kitty/kitty.conf;
  };
  xdg.configFile."kitty/manta.conf".source = ../terminal/kitty/manta.conf;

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };

  home.file.".zshenv.example".source = ../shell/zshenv.example;
}
