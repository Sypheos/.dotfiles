{ config, lib, pkgs, self, home-manager, ... }:
{
  imports = [
    home-manager.darwinModules.home-manager
  ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    # Albedo is a flake input, so its own nixConfig is not applied here.
    extra-substituters = [ "https://albedo.cachix.org" "https://tg.cachix.org" ];
    extra-trusted-public-keys = [
      "albedo.cachix.org-1:IS9j0mxv++EvWfedcgFRTQFBUBL+H/ahWy0LzK67qJ0="
      "tg.cachix.org-1:e2ux5xNOJcVN2s4iA0+Q1Ptc50scVTx63EDRr8S6B+Q="
    ];
  };
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfreePredicate = pkg:
    lib.elem (lib.getName pkg) config.home-manager.users.sly.allowedUnfreePackages;

  system.primaryUser = "sly";
  users.users.sly.home = "/Users/sly";
  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = 6;

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupCommand = "${pkgs.writeShellScript "hm-backup" ''
    mv "$1" "$1.backup.$(date +%Y%m%d%H%M%S)"
  ''}";
  home-manager.extraSpecialArgs = { inherit self; };
  home-manager.users.sly = {
    imports = [
      ../home.nix
      ./wallpaper.nix
    ];
    home.homeDirectory = "/Users/sly";
  };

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
      { name = "anomalyco/tap"; trusted = true; }
    ];
    brews = [
      "mas"
      "FelixKratz/formulae/borders"
      "wallpaper"
      "anomalyco/tap/opencode-v2"
    ];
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
