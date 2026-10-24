{ ... }:
{
  programs.rbenv = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh.shellAliases = {
    go = "okta-go-mod -- go";
  };
}
