{ ... }:
{
  imports = [
    ../modules/macos
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users.sly = {
    imports = [
      ../modules/home.nix
      ../modules/macos/keyboard.nix
      ../modules/macos/vorssaint.nix
      ../modules/macos/wallpaper.nix
    ];
    home.username = "sly";
    home.homeDirectory = "/Users/sly";
    home.stateVersion = "26.05";
  };
}
