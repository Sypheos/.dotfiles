{ pkgs, ... }:
{
  home.packages = with pkgs; [
    docker
    kubectl
    postgresql
    go
    golangci-lint
    python3
    pipx
  ];
}
