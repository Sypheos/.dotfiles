{ ... }:
{
  imports = [
    ../modules/home.nix
    ../modules/nix.nix
    ../modules/linux/keyboard.nix
  ];

  home.homeDirectory = "/home/sly";
}
