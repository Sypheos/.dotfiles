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
  };

  homebrew = {
    enable = true;
    onActivation.cleanup = "zap";
    onActivation.autoUpdate = true;
    onActivation.upgrade = true;
    enableZshIntegration = true;
    taps = [
      { name = "FelixKratz/formulae"; trusted = true; }
      { name = "nikitabobko/tap"; trusted = true; }
      { name = "mediosz/tap"; trusted = true; }
      { name = "anomalyco/tap"; trusted = true; }
    ];
    brews = [ "mas" "borders" "wallpaper" "opencode-v2" ];
    casks = [
      "nikitabobko/tap/aerospace"
      # "mediosz/tap/swipeaerospace"
      "karabiner-elements"
      "zen"
      "slack"
      "orbstack"
      "discord"
    ];
  };
}
