{ pkgs, lib, config, ... }:
{
  nix = {
    enable = true;
    package = lib.mkDefault pkgs.nix;
    settings.experimental-features = [ "nix-command" "flakes" ];
  };

  nixpkgs.config.allowUnfreePredicate = pkg:
    lib.elem (lib.getName pkg) config.allowedUnfreePackages;
}
