{ pkgs, config, ... }:
let
  manta = pkgs.runCommand "manta-wallpaper.png"
    {
      nativeBuildInputs = [ pkgs.imagemagick ];
    } ''
    magick -size 3024x1964 \
      -define gradient:direction=North gradient:"#1E2541-#141A33" \
      \( -size 3024x1964 radial-gradient:"#57C7FF22"-none -gravity NorthWest \) -composite \
      \( -size 3024x1964 radial-gradient:"#5AF7B022"-none -gravity SouthEast \) -composite \
      \( -size 3024x1964 radial-gradient:"#C792EA18"-none -gravity NorthEast \) -composite \
      -blur 0x120 -attenuate 0.15 +noise Gaussian -attenuate 0.15 \
      -depth 16 -strip PNG64:$out
  '';
in
{
  # Wallpaper is applied once per login in the user's GUI session. The image
  # itself is generated at build time from the Manta palette used by Kitty,
  # so changing the colorscheme means editing this module, not a binary asset.
  home.file.".config/wallpapers/manta.png".source = manta;

  launchd.agents.dotfiles-wallpaper = {
    enable = true;
    config = {
      ProgramArguments = [
        "/opt/homebrew/bin/wallpaper"
        "set"
        "${config.home.homeDirectory}/.config/wallpapers/manta.png"
        "--screen"
        "all"
        "--scale"
        "fill"
      ];
      RunAtLoad = true;
    };
  };
}
