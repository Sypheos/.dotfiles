{ pkgs, nixpkgs-opencode, ... }:
{
  home.packages = with pkgs; [
    vim
    curl
    git
    ripgrep
    jq
    tmux
    proton-pass-cli
    nixpkgs-opencode.legacyPackages.${stdenv.hostPlatform.system}.opencode
  ];
}
