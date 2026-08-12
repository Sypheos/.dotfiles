{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    linear
    awscli2
    github-cli
  ];
}
