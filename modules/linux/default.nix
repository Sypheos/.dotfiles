{ config, lib, pkgs, self, home-manager, ... }:
{
  imports = [
    home-manager.nixosModules.home-manager
    ./game.nix
  ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    # Albedo is a flake input, so its own nixConfig is not applied here.
    extra-substituters = [ "https://albedo.cachix.org" "https://tg.cachix.org" ];
    extra-trusted-public-keys = [
      "albedo.cachix.org-1:IS9j0mxv++EvWfedcgFRTQFBUBL+H/ahWy0LzK67qJ0="
      "tg.cachix.org-1:e2ux5xNOJcVN2s4iA0+Q1Ptc50scVTx63EDRr8S6B+Q="
    ];
  };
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
        variant = ",dvorak";
        options = "grp:win_space_toggle";
        numlock = true;
      };
      appearance = {
        scheme = "Noctalia";
        theme_mode = "dark";
        font_family = "Atkinson Hyperlegible Next";
      };
    };
  };

  services.xserver.xkb = {
    layout = "us,us";
    variant = ",dvorak";
  };
  console.useXkbConfig = true;

  # Audio, secrets, and desktop integration
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  virtualisation.docker.enable = true;

  virtualisation.vmVariant = {
    virtualisation = {
      memorySize = 4096;
      cores = 4;
      resolution = {
        x = 1920;
        y = 1080;
      };
      qemu.options = [
        "-vga none"
        "-device virtio-vga-gl,xres=1920,yres=1080"
        "-display gtk,gl=on,zoom-to-fit=on"
      ];
    };
    users.users.sly.initialPassword = "sly";
    services.displayManager.noctalia-greeter.settings = {
      output = {
        width = 1920;
        height = 1080;
      };
    };
    home-manager.users.sly.xdg.configFile."umbriel/config.toml".source = lib.mkForce (
      pkgs.writeText "umbriel-vm-config.toml" (
        builtins.replaceStrings
          [ "[output.DP-3]\nscale = 1.25\nhdr = \"on\"\nvrr = \"fullscreen\"\nworkspaces = 4" ]
          [ "[output.Virtual-1]\nmode = \"1920x1080@60\"\nworkspaces = 4" ]
          (builtins.readFile ./umbriel.toml)
      )
    );
  };

  environment.systemPackages = with pkgs; [
    bibata-cursors
    wl-clipboard
    # pw-jack lets JACK apps opt in without a global LD_LIBRARY_PATH.
    pipewire.jack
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
      ./umbriel.nix
      ./noctalia.nix
    ];
    home.homeDirectory = "/home/sly";
  };
}
