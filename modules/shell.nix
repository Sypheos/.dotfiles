{ pkgs, ... }:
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
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "sudo" ];
    };
  };

  home.file.".zshenv.example".source = ../shell/zshenv.example;

  home.packages = with pkgs; [
    kitty
    starship
    fzf
    zoxide
    rbenv
  ];
}
