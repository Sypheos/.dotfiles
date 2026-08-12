{ pkgs, self, home-manager, ... }:
{
  imports = [ home-manager.darwinModules.home-manager ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (pkgs.lib.getName pkg) [
    "obsidian"
    "goland"
    "linear"
    "discord"
    "spotify"
  ];

  system.primaryUser = "sly";
  users.users.sly.home = "/Users/sly";
  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = 6;

  environment.systemPackages = with pkgs; [
    zsh
    oh-my-zsh
    starship
    fzf
    vim
    curl
    git
    ripgrep
    jq
    kitty
    zoxide
    tmux
    kubectl
    k9s
    docker
    postgresql
    zed-editor
    jetbrains.goland
    linear
    github-cli
    awscli2
    discord
    spotify
    obsidian
    proton-pass
    proton-vpn
    proton-pass-cli
    go
    golangci-lint
    rbenv
    python3
    atkinson-hyperlegible
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.fira-mono
    atkinson-hyperlegible-next
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    enableFzfCompletion = false;
    enableFzfGit = false;
    enableFzfHistory = false;
    enableAutosuggestions = true;
    enableSyntaxHighlighting = true;
    histSize = 10000;
    histFile = "$HOME/.zsh_history";
  };

  programs.ssh.extraConfig = ''
    Host *
      AddKeysToAgent yes
      UseKeychain yes
      IdentityFile ~/.ssh/id_rsa
  '';

  homebrew = {
    enable = true;
    onActivation.cleanup = "zap";
    onActivation.autoUpdate = true;
    onActivation.upgrade = true;
    enableZshIntegration = true;
    taps = [ { name = "FelixKratz/formulae"; trusted = true; } ];
    brews = [ "mas" "opencode" "borders" "pipx" ];
    casks = [
      "nikitabobko/tap/aerospace"
      "karabiner-elements"
      "zen"
      "slack"
      "orbstack"
    ];
  };
}
