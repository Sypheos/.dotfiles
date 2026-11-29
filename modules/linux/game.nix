{ pkgs, ... }:
{
  # Steam is unfree. The system-wide allowUnfreePredicate reads the
  # allowedUnfreePackages Home Manager option (see modules/linux/default.nix),
  # so the names are declared here rather than in modules/packages/.
  home-manager.users.sly.allowedUnfreePackages = [
    "steam"
    "steam-unwrapped"
    "steam-run"
  ];

  programs.steam = {
    enable = true;
    # GE-Proton as an additional compatibility tool (BSD-3, free).
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
    # Big Picture session on gamescope, offered by the greeter: the most
    # reliable HDR path on AMD.
    gamescopeSession.enable = true;
  };

  # udev rules for the Steam Controller and common gamepads.
  hardware.steam-hardware.enable = true;

  programs.gamemode.enable = true;
  # The gamemode group can renice and raise scheduling priority.
  users.users.sly.extraGroups = [ "gamemode" ];

  environment.systemPackages = with pkgs; [
    heroic
  ];
}
