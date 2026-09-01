{ lib, ... }:
{
  home.file.".config/karabiner/karabiner.json".source = ../../keyboard/macos/karabiner.json;
  home.file.".aerospace.toml".source = ../../keyboard/macos/aerospace.toml;

  # SwipeAeroSpace translates three-finger trackpad swipes into AeroSpace
  # workspace changes. Start it at login; leave its in-app launch-at-login
  # toggle off since launchd already owns it. Quitting from the menu bar is
  # still possible, so no KeepAlive.
  launchd.agents.swipeaerospace = {
    enable = true;
    config = {
      ProgramArguments = [ "/usr/bin/open" "-ga" "SwipeAeroSpace" ];
      RunAtLoad = true;
    };
  };

  # Keep the Dvorak input source enabled and selected. Idempotent and
  # additive: existing input sources are never removed or reordered.
  home.activation.setDvorakInputSource = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    defaults=/usr/bin/defaults

    enabled=$($defaults read com.apple.HIToolbox AppleEnabledInputSources 2>/dev/null || true)
    if ! printf '%s' "$enabled" | grep -q 'KeyboardLayout Name" = Dvorak'; then
      $defaults write com.apple.HIToolbox AppleEnabledInputSources -array-add '{ "InputSourceKind" = "Keyboard Layout"; "KeyboardLayout ID" = 16300; "KeyboardLayout Name" = Dvorak; }'
    fi

    selected=$($defaults read com.apple.HIToolbox AppleSelectedInputSources 2>/dev/null || true)
    if [ -z "$selected" ]; then
      $defaults write com.apple.HIToolbox AppleSelectedInputSources -array '{ "InputSourceKind" = "Keyboard Layout"; "KeyboardLayout ID" = 16300; "KeyboardLayout Name" = Dvorak; }'
    elif ! printf '%s' "$selected" | grep -q 'KeyboardLayout Name" = Dvorak'; then
      $defaults write com.apple.HIToolbox AppleSelectedInputSources -array-add '{ "InputSourceKind" = "Keyboard Layout"; "KeyboardLayout ID" = 16300; "KeyboardLayout Name" = Dvorak; }'
    fi

    $defaults write com.apple.HIToolbox AppleCurrentKeyboardLayoutInputSourceID -string "com.apple.keylayout.Dvorak"
  '';
}
