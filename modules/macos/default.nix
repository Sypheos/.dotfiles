{ config, lib, pkgs, self, home-manager, ... }:
{
  imports = [
    home-manager.darwinModules.home-manager
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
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
      ./keyboard.nix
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
