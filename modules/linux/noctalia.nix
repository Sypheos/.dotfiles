{ pkgs, config, ... }:
let
  inherit (import ../wallpaper.nix { inherit pkgs; }) manta;
in
{
  xdg.configFile."wallpapers/manta.png".source = manta;

  programs.noctalia = {
    enable = true;
    # Umbriel autostarts Noctalia inside its session scope, so we leave the
    # separate systemd user unit disabled here.
    systemd.enable = false;

    customPalettes.Manta = {
      version = 2;
      dark = {
        primary = "#F0719B";
        on_primary = "#1E2541";
        secondary = "#57C7FF";
        on_secondary = "#1E2541";
        tertiary = "#5AF7B0";
        on_tertiary = "#1E2541";
        error = "#F02E6E";
        on_error = "#EEFFFF";
        surface = "#1E2541";
        on_surface = "#EEFFFF";
        surface_container = "#2A345B";
        on_surface_variant = "#89DDFF";
        outline_variant = "#354274";
        shadow = "#0E1226";
        hover = "#354274";
        on_hover = "#EEFFFF";
        terminal = {
          background = "#1E2541";
          foreground = "#EEFFFF";
          cursor = "#EEFFFF";
          cursor_text = "#1E2541";
          selection_bg = "#FFFACD";
          selection_fg = "#000000";
          normal = {
            black = "#1E2541";
            red = "#F0719B";
            green = "#5AF7B0";
            yellow = "#FFA56B";
            blue = "#57C7FF";
            magenta = "#C792EA";
            cyan = "#89DDFF";
            white = "#EEFFFF";
          };
          bright = {
            black = "#354274";
            red = "#F02E6E";
            green = "#2CE592";
            yellow = "#FF8537";
            blue = "#1DA0E2";
            magenta = "#A742EA";
            cyan = "#47BAE8";
            white = "#DEE6E7";
          };
        };
      };
    };

    settings = {
      shell = {
        font_family = "Atkinson Hyperlegible Next";
        setup_wizard_enabled = false;
        telemetry_enabled = false;
        polkit_agent = true;
        umbriel_overview_type_to_launch_enabled = true;
        umbriel_overview_close_on_launch_enabled = true;
        keyboard_layout.custom_labels = {
          "English (Dvorak)" = "DV";
          "English (US)" = "US";
        };
      };

      bar.default = {
        end = [
          "media"
          "tray"
          "keyboard_layout"
          "notifications"
          "clipboard"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "battery"
          "control-center"
          "session"
        ];
      };

      theme = {
        mode = "dark";
        shell_mode = "follow";
        source = "custom";
        custom_palette = "Manta";
        sync_color_scheme = true;
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [ "umbriel" ];
        };
      };

      wallpaper = {
        enabled = true;
        fill_mode = "crop";
        default.path = "${config.xdg.configHome}/wallpapers/manta.png";
      };

      dock = {
        enabled = true;
        position = "bottom";
        smart_auto_hide = true;
        show_running = true;
        pinned = [
          "kitty"
          "obsidian"
          "discord"
          "spotify"
        ];
      };
    };
  };
}
