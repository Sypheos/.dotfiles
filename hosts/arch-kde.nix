{ ... }:
{
  imports = [
    ../modules/common/home.nix
    ../modules/keyboard/linux.nix
  ];

  home.username = "sly";
  home.homeDirectory = "/home/sly";
  home.stateVersion = "26.05";

  home.packages = [ ];
  programs.home-manager.enable = true;
}
