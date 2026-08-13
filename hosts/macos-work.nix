{ ... }:
{
  imports = [
    ./macos-personal.nix
    ../modules/work/upfluence.nix
    ../modules/work/packages.nix
  ];

  home-manager.users.sly.imports = [
    ../modules/work/git.nix
    ../modules/work/ssh.nix
  ];
}
