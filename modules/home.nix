{ ... }:
{
  imports = [
    ./shell.nix
    ./ssh.nix
    ./nix.nix
    ./packages/essentials.nix
    ./packages/dev.nix
    ./packages/fonts.nix
  ];
}
