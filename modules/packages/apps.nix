{ pkgs, lib, self, ... }:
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
    luciole
    proton-pass
    #proton-vpn
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    discord
    opencode-desktop
    # macOS installs Zen via the Homebrew cask instead.
    self.inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta
  ];
}
