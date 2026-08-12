{ ... }:
{
  imports = [
    ../modules/platform/macos.nix
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users.sly = {
    imports = [
      ../modules/common/home.nix
      ../modules/keyboard/macos.nix
    ];
    home.username = "sly";
    home.homeDirectory = "/Users/sly";
    home.stateVersion = "26.05";
  };
}
