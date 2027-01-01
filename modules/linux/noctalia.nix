{ ... }:
{
  programs.noctalia = {
    enable = true;
    # Umbriel autostarts Noctalia inside its session scope, so we leave the
    # separate systemd user unit disabled here.
    systemd.enable = false;

    settings = {
      shell = {
        font_family = "Atkinson Hyperlegible Next";
        setup_wizard_enabled = false;
        telemetry_enabled = false;
        polkit_agent = true;
        umbriel_overview_type_to_launch_enabled = true;
        keyboard_layout.custom_labels = {
          "English (Dvorak)" = "DV";
          "English (US)" = "US";
        };
      };

      bar.default = {
        end = [
          "sysmon-cpu"
          "sysmon-ram"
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

      widget = {
        sysmon-cpu = {
          type = "sysmon";
          stat = "cpu_usage";
          visualization = "graph";
          actions.left = "panel-toggle yahya637/process-monitor:panel";
        };
        sysmon-ram = {
          type = "sysmon";
          stat = "ram_used";
          visualization = "gauge";
          actions.left = "panel-toggle yahya637/process-monitor:panel";
        };
      };

      plugins = {
        enabled = [ "yahya637/process-monitor" ];
      };

      theme = {
        mode = "dark";
        shell_mode = "follow";
        source = "builtin";
        builtin = "Noctalia";
        sync_color_scheme = true;
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [ "umbriel" ];
        };
      };

      wallpaper = {
        enabled = true;
        fill_mode = "crop";
        default.path = "${../hulkenberg.jpg}";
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
          "zen-beta"
        ];
      };
    };
  };
}
