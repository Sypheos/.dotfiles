{ pkgs, config, ... }:
let
  manta = pkgs.runCommand "manta-wallpaper.png"
    {
      nativeBuildInputs = [ pkgs.imagemagick ];
    } ''
    # Curated Manta accents; randomization only ever draws from these.
    accents=( 57C7FF 5AF7B0 C792EA F0719B )

    # Pick three accent colors per build (i0 and i1 are always distinct).
    i0=$(( RANDOM % 4 ))
    i1=$(( (i0 + 1 + RANDOM % 3) % 4 ))
    i2=$(( (i1 + 1 + RANDOM % 3) % 4 ))
    c0="''${accents[i0]}"
    c1="''${accents[i1]}"
    c2="''${accents[i2]}"

    # Glow opacity between ~45% and ~70%.
    a0=$(( 115 + RANDOM % 64 ))
    a1=$(( 115 + RANDOM % 64 ))
    a2=$(( 115 + RANDOM % 64 ))

    magick -size 3024x1964 \
      -define gradient:direction=North gradient:"#2A3B6B-#0E1226" \
      \( -size 1600x1400 radial-gradient:"#$c0$(printf '%02X' $a0)"-none \) -gravity NorthWest -composite \
      \( -size 1600x1400 radial-gradient:"#$c1$(printf '%02X' $a1)"-none \) -gravity SouthEast -composite \
      \( -size 1600x1400 radial-gradient:"#$c2$(printf '%02X' $a2)"-none \) -gravity NorthEast -composite \
      -blur 0x40 -attenuate 0.10 +noise Gaussian -attenuate 0.10 \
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
