{ pkgs, lib, ... }:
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
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    # macOS installs opencode v2 via the anomalyco Homebrew tap instead.
    opencode
  ];
}
