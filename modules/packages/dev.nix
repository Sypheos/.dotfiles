{ pkgs, ... }:
{
  allowedUnfreePackages = [ "goland" ];

  home.packages = with pkgs; [
    jetbrains.goland
    docker
    kubectl
    postgresql
    go
    golangci-lint
    python3
    pipx
  ];
}
