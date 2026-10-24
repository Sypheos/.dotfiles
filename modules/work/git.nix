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
  programs.git.settings = {
    user.email = "sylvain.prost@upfluence.com";

    credential."https://github.com".helper = "${gitCredentialHelper}";
  };
}
