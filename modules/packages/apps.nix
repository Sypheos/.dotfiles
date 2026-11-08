{ pkgs, lib, ... }:
{
  allowedUnfreePackages = [
    "spotify"
    "obsidian"
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    "discord"
    "discord-unwrapped"
  ];

  home.packages = with pkgs; [
    spotify
    obsidian
    proton-pass
    proton-vpn
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    discord
    opencode-desktop
  ];
}
