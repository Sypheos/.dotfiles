{ ... }:
{
  imports = [
    ./macos-personal.nix
    ../modules/work/upfluence.nix
  ];

  home-manager.users.sly.imports = [
    ../modules/work/packages.nix
    ../modules/work/git.nix
    ../modules/work/shell.nix
  ];
}
