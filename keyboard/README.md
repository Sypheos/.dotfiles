# Unified keyboard layout

This directory is the source of truth for the macOS and NixOS (Umbriel + Noctalia) keyboard setup.

## Physical layout

The bottom row is normalized to (by physical position):

```text
Ctrl | Super | Alt | Space | Alt | Super | Ctrl
```

On Apple keyboards, Karabiner swaps the physical Option and Command keys to
achieve this layout. On macOS, Caps Lock is Backspace when tapped  and Hyper
(`Ctrl+Super+Alt+Shift`) when held, and the physical Backspace key becomes
Escape when tapped and Caps Lock when held. Linux has no physical key
remapping: Caps Lock and Backspace behave normally.

## Typing layout

The primary alphanumeric layout is Dvorak on both platforms, with US QWERTY
the default and Dvorak also configured on NixOS (`layout = "us,us"`, `variant = ",dvorak"`).
All shortcut bindings are defined by physical key position (QWERTY reference
positions), never by the characters the active layout produces:

- Karabiner and AeroSpace match hardware key codes, so the macOS configs keep
  QWERTY key names and are unaffected by the input source.
- Kitty resolves shortcut keys through the active layout and has no
  physical-key mapping, so `kitty.conf` writes each binding with the Dvorak
  letter its physical key produces (comments in the file note the physical
  key).
- Umbriel checks all configured layouts for a printable ASCII symbol on the
  same physical key, so `linux/umbriel.toml` keeps physical QWERTY key names
  and matches by physical position whether Dvorak or QWERTY is active.

Terminal control sequences remain native: `Ctrl+C`, `Ctrl+Z`, `Ctrl+R`, and
other shell chords are physical and are never translated.

## Shortcut layers

- `Super`: operating system, application switching, launcher, and workspaces
- `Alt`: focused window management
- `Ctrl`: commands in the focused application
- `Hyper`: personal/global commands

The macOS compatibility layer translates common `Ctrl` application commands to
`Cmd` only for GUI applications. Terminals are excluded so `Ctrl+C`, `Ctrl+Z`,
`Ctrl+R`, and other shell control sequences remain native. In terminals,
copy/paste is `Ctrl+Shift+C` and `Ctrl+Shift+V`.

## Core bindings

Letters below denote physical QWERTY positions, so the cluster in the first
columns stays put regardless of the typing layout.

| Action | Binding |
| --- | --- |
| Application switcher | `Super+Tab` |
| Launcher | `Super+Space` |
| Switch keyboard layout (Dvorak / QWERTY) | `Super+Shift+Space` |
| Workspace 1-9 | `Super+1` through `Super+9` |
| Move window to workspace 1-9 | `Super+Shift+1` through `Super+Shift+9` |
| Previous/next workspace | `Super+H` / `Super+L` |
| Previous/next workspace (trackpad) | Three-finger swipe right / left |
| Focus window | `Alt+H/J/K/L` |
| Move window | `Alt+Shift+H/J/K/L` |
| Resize mode | `Alt+R`, then `H/J/K/L` |
| Fullscreen | `Alt+F` |
| Close window | `Alt+Q` |
| Toggle layout | `Alt+/` |
| Copy/paste/cut | `Ctrl+C/V/X` |
| Undo/redo | `Ctrl+Z` / `Ctrl+Shift+Z` |
| Next/previous tab | `Ctrl+Tab` / `Ctrl+Shift+Tab` |
| Terminal dropdown | `Hyper+Enter` |

## Installation

The primary installation path is the repository flake. Select the profile
explicitly:

```sh
nix run ~/.dotfiles#switch-personal
nix run ~/.dotfiles#switch-work
nix run ~/.dotfiles#switch-nixos
```

Run the work switch as root:

```sh
sudo nix run ~/.dotfiles#switch-work
```

The work profile stores only `pass://` references in its generated dotenv file.
During activation, nix-darwin first activates Home Manager, then runs its
generated `brew bundle` command as `sly` through `pass-cli run --env-file`. The
resolved token exists only in Homebrew's process environment, and all Upfluence
formulae, including custom Thrift, remain managed by the private tap. Homebrew
sanitizes git's environment, so the private tap clone cannot rely on env vars;
instead `modules/work/git.nix` manages `~/.config/git/config` with a
`credential.https://github.com.helper` that resolves the GitHub PAT from Proton
Pass on demand. Activating Home Manager first ensures that helper exists before
Homebrew clones the tap. A URL-scoped `insteadOf` keeps the private tap on HTTPS
while other GitHub traffic still uses SSH. The root work wrapper repairs Proton
Pass CLI session ownership if an earlier privileged invocation created
root-owned files.

On macOS, this runs nix-darwin. The activation enables and selects the Dvorak
input source without touching other sources. Log out/in once so input device
and window manager permissions can be granted:

```sh
nix run ~/.dotfiles#switch-personal
```

On NixOS (`AuroraLinux`), `nixos-rebuild` configures Dvorak and US QWERTY XKB
layouts, Noctalia Greeter, Umbriel compositor, and Noctalia Shell
declaratively:

```sh
nix run ~/.dotfiles#switch-nixos
```

To preview the entire NixOS + Noctalia desktop in a temporary QEMU VM before
installing or activating (logs in as `sly` with password `sly`):

```sh
nix run ~/.dotfiles#test-vm
```

Home Manager automatically backs up pre-existing conflicting files with a
`.backup.<timestamp>` suffix during activation.

The scripts in `keyboard/install/` remain compatibility helpers for machines
not using this flake. They are not used by the Nix deployment.

Zsh and Kitty are also managed by Home Manager. Put personal credentials or
machine-specific overrides in `~/.zshenv.local`, `~/.zshrc.local`, or
`~/.zprofile.local`; these files are intentionally not tracked.
