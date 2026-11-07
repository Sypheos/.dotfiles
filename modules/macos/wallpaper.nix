{ pkgs, config, osConfig, ... }:
let
  inherit (import ../wallpaper.nix { inherit pkgs; }) manta;
in
{
  # Wallpaper is applied once per login in the user's GUI session. The image
  # itself is generated at build time from the Manta palette used by Kitty,
  # so changing the colorscheme means editing this module, not a binary asset.
  xdg.configFile."wallpapers/manta.png".source = manta;

  launchd.agents.dotfiles-wallpaper = {
    enable = true;
    config = {
      ProgramArguments = [
        "${osConfig.homebrew.prefix}/bin/wallpaper"
        "set"
        "${config.xdg.configHome}/wallpapers/manta.png"
        "--screen"
        "all"
        "--scale"
        "fill"
      ];
      RunAtLoad = true;
    };
  };
}
