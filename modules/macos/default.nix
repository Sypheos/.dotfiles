{ pkgs, lib, self, home-manager, ... }:
{
  imports = [ home-manager.darwinModules.home-manager ./apps.nix ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfreePredicate = pkg: lib.elem (lib.getName pkg) [
    "obsidian"
    "goland"
    "linear"
    "spotify"
  ];

  system.primaryUser = "sly";
  users.users.sly.home = "/Users/sly";
  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = 6;

  programs.zsh = {
    enable = true;
    enableCompletion = false;
    histSize = 10000;
    histFile = "$HOME/.zsh_history";
  };

  programs.ssh.extraConfig = ''
    Host *
      AddKeysToAgent yes
      UseKeychain yes
      IdentityFile ~/.ssh/id_rsa
  '';

  homebrew = {
    enable = true;
    onActivation.cleanup = "zap";
    onActivation.autoUpdate = true;
    onActivation.upgrade = true;
    enableZshIntegration = true;
    taps = [
      { name = "FelixKratz/formulae"; trusted = true; }
      { name = "nikitabobko/tap"; trusted = true; }
    ];
    brews = [ "mas" "opencode" "borders" "pipx" ];
    casks = [
      "nikitabobko/tap/aerospace"
      "karabiner-elements"
      "zen"
      "slack"
      "orbstack"
      "discord"
    ];
  };
}
