{ pkgs, lib, ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = lib.optional pkgs.stdenv.hostPlatform.isDarwin "~/.orbstack/ssh/config";
    settings."*" = {
      AddKeysToAgent = "yes";
      IdentityFile = "~/.ssh/id_rsa";
    } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      UseKeychain = "yes";
    };
  };
}
