{ pkgs, ... }:
{
  home.packages = with pkgs; [
    vim
    curl
    ripgrep
    jq
    tmux
    proton-pass-cli
  ];
}
