{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    jetbrains.goland
    spotify
    obsidian
    proton-pass
    proton-vpn
  ];
}
