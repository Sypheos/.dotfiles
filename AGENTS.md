# Dotfiles Contribution Guide

This repository is the source of truth for portable workstation configuration.

## Structure

- `flake.nix` exposes platform-specific deployments and commands.
- `hosts/` contains explicit personal, work, and platform machine profiles.
- `modules/` contains reusable Home Manager, NixOS, and nix-darwin modules.
  Shared Home Manager modules live at its root (`home.nix`, `shell.nix`,
  `packages/`).
- `modules/macos/` contains macOS-specific nix-darwin and Home Manager modules.
- `modules/linux/` contains NixOS and Linux-specific Home Manager modules
  (Noctalia Shell, Umbriel compositor, Noctalia Greeter, Steam/Heroic gaming).
- `modules/work/` contains opt-in employer-specific tooling and private taps.
- `keyboard/` contains the human-readable shortcut contract and native config
  files consumed by those modules.
- `shell/` contains portable Zsh startup files and safe credential examples.
- `terminal/` contains terminal emulator configuration.

## Invariants

- Normalize the physical bottom row to `Ctrl | Super | Alt` on both platforms.
- On macOS, Caps Lock is Backspace when tapped and Hyper when held; Backspace
  is Escape when tapped and Caps Lock when held. Linux has no physical key
  remapping.
- Super is reserved for system, application switching, and workspaces.
- Alt is reserved for window management.
- Ctrl is reserved for the focused application.
- Terminal control sequences must remain native. Do not translate Ctrl chords
  in Kitty, Terminal, iTerm2, WezTerm, SSH sessions, or TTYs.
- Keyboard bindings are defined by physical key position, never by layout
  characters. Kitty mappings are written with the Dvorak letters their
  physical keys produce, while Karabiner, AeroSpace, and Umbriel (configured
  with both Dvorak and US QWERTY layouts) use physical QWERTY key names.
- Shared bindings must have equivalent macOS and Linux (Umbriel + Noctalia)
  behavior; platform-specific differences belong in platform modules, not in
  the shared contract.
- Never import `modules/work/` into a personal host profile.

## Change Rules

- Prefer declarative Nix modules over imperative install scripts.
- Keep scripts only for operations requiring root privileges or external GUI
  permissions, and make them idempotent.
- Never overwrite user configuration without making a timestamped backup.
- Do not commit generated state, secrets, machine-specific tokens, or hardware
  paths that are not stable across machines.
- Keep credentials in local files such as `~/.zshenv.local`, which are sourced
  by the managed shell but never tracked.
- Work-profile wrappers rely on the caller to invoke Proton Pass before
  privileged activation only when the command requires it. For Homebrew, keep
  `pass://` references in a generated dotenv file and resolve them around
  `brew bundle` with `pass-cli run --env-file`; never put resolved credentials
  in Nix expressions or `builtins.getEnv`.
- Update `keyboard/README.md` whenever a shortcut or installation step changes.
- Use ASCII unless a file already requires other characters.

## Validation

Run from this directory:

```sh
jq empty keyboard/macos/karabiner.json
bash -n keyboard/install/*.sh
nix flake check --all-systems
```

Build without activating:

```sh
nix build .#darwinConfigurations.macos-personal.system
nix build .#darwinConfigurations.macos-work.system
nix build .#nixosConfigurations.AuroraLinux.config.system.build.toplevel
```

Never run an activation command as validation. Review the diff first and test
keyboard changes interactively on each target platform.
