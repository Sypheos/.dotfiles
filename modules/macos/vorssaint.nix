{ lib, ... }:
{
  # Vorssaint is the catch-all menu bar utility. Features that overlap with
  # AeroSpace, Karabiner, or nix-darwin's Homebrew ownership are pinned off
  # here so they can never fight the unified input contract.
  launchd.agents.vorssaint = {
    enable = true;
    config = {
      ProgramArguments = [ "/usr/bin/open" "-ga" "Vorssaint" ];
      RunAtLoad = true;
    };
  };

  # featureAvailable.<id> = true marks a feature unavailable (uninstalled)
  # in Vorssaint's Features hub. Ids verified against v3.3.2.
  home.activation.setVorssaintDefaults = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    defaults=/usr/bin/defaults
    domain=com.vorssaint.utils

    for feature in superKey windowLayout windowMaximizer autoQuit focusFollowsMouse homebrew switcher middleClick appUpdates; do
      $defaults write "$domain" "featureAvailable.$feature" -bool true
    done

    # Safety toggles for features whose availability key alone is not enough.
    $defaults write "$domain" superKeyEnabled -bool false
    $defaults write "$domain" focusFollowsMouseEnabled -bool false
  '';
}
