{ pkgs, config, osConfig, ... }:
let
  kittyTheme = ../../terminal/kitty/manta.conf;
  manta = pkgs.runCommand "manta-wallpaper.png"
    {
      nativeBuildInputs = [ pkgs.imagemagick ];
    } ''
    # Build a horizontal Manta-inspired light spectrum with a solid banner
    # along the top that fades into the background over roughly a quarter of
    # the image height. Use the six main accent colors from Kitty's Manta theme.
    theme_colors=()
    for name in color1 color3 color2 color6 color4 color5; do
      color="$(awk -v name="$name" '$1 == name { print $2; exit }' ${kittyTheme})"
      theme_colors+=( "$color" )
    done

    gradient_args=()
    for ((i = 0; i < ''${#theme_colors[@]} - 1; i++)); do
      gradient_args+=(
        -size 605x500
        -define gradient:direction=East
        "gradient:''${theme_colors[i]}-''${theme_colors[i + 1]}"
      )
    done

    spectrum="$TMPDIR/manta-spectrum.png"
    magick \
      "''${gradient_args[@]}" \
      +append -resize 3024x500! \
      \( -size 1x56 xc:white \
         -size 1x444 -define gradient:direction=South gradient:white-black \
         -append -resize 3024x500! \) \
      -compose CopyOpacity -composite \
      -channel A -evaluate Multiply 0.70 +channel \
      -blur 0x24 "$spectrum"

    magick -size 3024x1964 \
      -define gradient:direction=North gradient:"#2A3B6B-#0E1226" \
      "$spectrum" -gravity North -compose Screen -composite \
      -blur 0x40 -attenuate 0.10 +noise Gaussian -attenuate 0.10 \
      -depth 16 -strip PNG64:$out
  '';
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
