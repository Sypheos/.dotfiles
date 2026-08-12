{ ... }:
{
  imports = [
    ../modules/home.nix
    ../modules/linux/apps.nix
    ../modules/linux/keyboard.nix
  ];

  home.username = "sly";
  home.homeDirectory = "/home/sly";
  home.stateVersion = "26.05";

  home.packages = [ ];
  programs.home-manager.enable = true;
}
