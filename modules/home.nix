{ ... }:
{
  imports = [
    ./git.nix
    ./shell.nix
    ./ssh.nix
    ./packages/unfree.nix
    ./packages/apps.nix
    ./packages/essentials.nix
    ./packages/dev.nix
    ./packages/fonts.nix
  ];

  home.username = "sly";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
}
