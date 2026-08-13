{ config, lib, pkgs, ... }:
let
  gitCredentialHelper = pkgs.writeShellScript "upfluence-github-credential-helper" ''
    if [ "$1" = "get" ]; then
      export HOME=${lib.escapeShellArg config.home.homeDirectory}
      token="$(${pkgs.proton-pass-cli}/bin/pass-cli item view \
        --vault-name Upfluence \
        --item-title GHPAT \
        --field "API Key" 2>/dev/null)"
      printf 'username=x-access-token\n'
      printf 'password=%s\n' "''${token}"
    fi
  '';
in
{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Sylvain Prost";
        email = "sylvain.prost@upfluence.com";
      };
      url = {
        "git@github.com:".insteadOf = "https://github.com/";
        "https://github.com/upfluence/homebrew-private-tap".insteadOf = "https://github.com/upfluence/homebrew-private-tap";
      };
      credential."https://github.com".helper = "${gitCredentialHelper}";
    };
  };
}
