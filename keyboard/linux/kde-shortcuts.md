# KDE Plasma shortcut import

Configure these in **System Settings > Keyboard > Shortcuts > Global
Shortcuts**. Plasma stores the final values in `~/.config/kglobalshortcutsrc`,
which is version- and desktop-state-dependent, so this file intentionally lists
the semantic bindings instead of replacing that database.

Use `Meta` for the logical `Super` key and `Alt` for window management.

| KDE action | Shortcut |
| --- | --- |
| KRunner | `Meta+Space` |
| Walk through windows | `Meta+Tab` |
| Switch to Desktop 1-9 | `Meta+1` through `Meta+9` |
| Switch to next desktop | `Meta+L` |
| Switch to previous desktop | `Meta+H` |
| Move window left/down/up/right | `Alt+Shift+H/J/K/L` |
| Quick tile left/right | `Alt+Shift+H/L` |
| Close window | `Alt+Q` |
| Fullscreen | `Alt+F` |

For focus and resize, use KWin scripts or the built-in directional actions and
assign `Alt+H/J/K/L` and `Alt+R` respectively. Do not bind `Meta+C/V/X/Z` as
global shortcuts; those remain application commands.
