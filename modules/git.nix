{ lib, ... }:
{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Sylvain Prost";
        email = lib.mkDefault "sly.ark@proton.me";
      };
      url = {
        "git@github.com:".insteadOf = "https://github.com/";
        "https://github.com/upfluence/homebrew-private-tap".insteadOf = "https://github.com/upfluence/homebrew-private-tap";
      };
    };
  };
}
