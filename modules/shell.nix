{ ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    initContent = builtins.readFile ../shell/zshrc;
    loginExtra = builtins.readFile ../shell/zprofile;
    envExtra = ''
      [[ -r "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"
    '';
    shellAliases = {
      ll = "ls -l";
      la = "ls -a";
      lla = "ls -la";
      cd = "z";
    };
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "sudo" ];
    };
  };

  programs.kitty = {
    enable = true;
    shellIntegration.enableZshIntegration = true;
    extraConfig = builtins.readFile ../terminal/kitty/kitty.conf;
  };
  xdg.configFile."kitty/manta.conf".source = ../terminal/kitty/manta.conf;

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  home.file.".zshenv.example".source = ../shell/zshenv.example;
}
