{ config, lib, pkgs, self, home-manager, ... }:
let
  inherit (import ../wallpaper.nix { inherit pkgs; }) manta;
in
{
  imports = [
    home-manager.nixosModules.home-manager
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfreePredicate = pkg:
    lib.elem (lib.getName pkg) config.home-manager.users.sly.allowedUnfreePackages;

  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = "26.05";

  users.users.sly = {
    isNormalUser = true;
    description = "Sylvain Prost";
    home = "/home/sly";
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "input"
      "uinput"
      "video"
      "audio"
      "docker"
      "plugdev"
    ];
  };

  programs.zsh.enable = true;

  # System-wide font availability so Noctalia Greeter and Wayland sessions
  # resolve the same typefaces.
  fonts.packages = with pkgs; [
    atkinson-hyperlegible
    atkinson-hyperlegible-next
    nerd-fonts.fira-code
    nerd-fonts.fira-mono
  ];

  # Noctalia family: Shell, Umbriel compositor, and Noctalia Greeter
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  programs.umbriel.enable = true;

  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordlessSyncUsers = [ "sly" ];
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
    };
    settings = {
      user.default = "sly";
      session.default = "Umbriel";
      cursor.size = 24;
      keyboard = {
        layout = "us,us";
        variant = "dvorak,";
        options = "grp:win_space_toggle";
        numlock = true;
      };
      appearance = {
        theme_mode = "dark";
        font_family = "Atkinson Hyperlegible Next";
        wallpaper = {
          path = "${manta}";
          fill_mode = "crop";
        };
      };
    };
  };

  # Unified physical keyboard layer: Caps tap = Backspace, hold = Hyper;
  # Backspace tap = Escape, hold = Caps Lock.
  services.kanata = {
    enable = true;
    keyboards.default = {
      extraDefCfg = "process-unmapped-keys yes";
      config = ''
        (defsrc
          caps bspc lctl lmet lalt ralt rmet rctl
        )

        (defalias
          cap  (tap-hold 200 200 bspc (multi lctl lmet lalt lsft))
          bspc (tap-hold 200 200 esc caps)
        )

        (deflayer base
          @cap @bspc lctl lmet lalt ralt rmet rctl
        )
      '';
    };
  };

  services.xserver.xkb = {
    layout = "us,us";
    variant = "dvorak,";
  };
  console.useXkbConfig = true;

  # Audio, secrets, and desktop integration
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  virtualisation.docker.enable = true;

  environment.systemPackages = with pkgs; [
    bibata-cursors
    wl-clipboard
  ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    TERMINAL = "kitty";
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "24";
  };

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupCommand = "${pkgs.writeShellScript "hm-backup" ''
    mv "$1" "$1.backup.$(date +%Y%m%d%H%M%S)"
  ''}";
  home-manager.extraSpecialArgs = { inherit self; };
  home-manager.users.sly = {
    imports = [
      ../home.nix
      ./keyboard.nix
      ./noctalia.nix
    ];
    home.homeDirectory = "/home/sly";
  };
}
