{ pkgs, ... }:
{
  home.packages = with pkgs; [
    vim
    curl
    git
    ripgrep
    jq
    tmux
    proton-pass-cli
  ];
}
