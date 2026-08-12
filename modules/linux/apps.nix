{ pkgs, ... }:
{
  home.packages = with pkgs; [
    jetbrains.goland
    discord
    spotify
    obsidian
    proton-pass
    proton-vpn
  ];
}
