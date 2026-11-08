{ pkgs, lib, ... }:
{
  xdg.configFile."umbriel/config.toml".source = lib.mkDefault (
    pkgs.runCommand "umbriel-config.toml" { } ''
      ${lib.getExe pkgs.umbriel} config validate -c ${../../keyboard/linux/umbriel.toml}
      cp ${../../keyboard/linux/umbriel.toml} $out
    ''
  );
}
