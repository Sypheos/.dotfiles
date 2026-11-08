{ pkgs, ... }:
{
  home.packages = with pkgs; [
    vim
    curl
    ripgrep
    jq
    tmux
    fastfetch
    proton-pass-cli
  ];
}
