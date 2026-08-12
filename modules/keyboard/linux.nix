{ pkgs, lib, ... }:
{
  home.packages = [ pkgs.kanata ];

  xdg.configFile."kanata/kanata.kbd".source = ../../keyboard/linux/kanata.kbd;

  systemd.user.services.kanata = {
    Unit = {
      Description = "Unified keyboard layout";
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe pkgs.kanata} --cfg %h/.config/kanata/kanata.kbd";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
