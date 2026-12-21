{ ... }:
{
  programs.opencode = {
    enable = true;

    # Packages stay where they already are: nixpkgs in modules/packages/dev.nix
    # on Linux and the anomalyco Homebrew tap on macOS. Manage config only.
    package = null;

    # OpenCode rewrites cli.json when settings change from the TUI. Keep that
    # file app-owned and layer declarative settings on top through
    # OPENCODE_CLI_CONFIG_CONTENT instead of replacing it on activation.
    mutableSettings = true;

    cli = {
      theme.name = "system";
      keybinds."variant.cycle" = "<leader>v";
    };
  };
}
