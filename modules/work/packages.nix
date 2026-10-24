{ pkgs, ... }:
{
  allowedUnfreePackages = [ "linear" ];

  home.packages = with pkgs; [
    linear
    awscli2
    github-cli
  ];
}
