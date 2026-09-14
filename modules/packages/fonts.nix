{ pkgs, ... }:
{
  home.packages = with pkgs; [
    atkinson-hyperlegible
    atkinson-hyperlegible-next
    nerd-fonts.fira-code
    nerd-fonts.fira-mono
  ];

  fonts.fontconfig.enable = pkgs.stdenv.hostPlatform.isLinux;
}
