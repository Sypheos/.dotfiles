# KDE Plasma shortcut import

Configure these in **System Settings > Keyboard > Shortcuts > Global
Shortcuts**. Plasma stores the final values in `~/.config/kglobalshortcutsrc`,
which is version- and desktop-state-dependent, so this file intentionally lists
the semantic bindings instead of replacing that database.

Use `Meta` for the logical `Super` key and `Alt` for window management.

## Keyboard layout

Set the typing layout to **English (Dvorak)** first, in **System Settings >
Input Devices > Keyboard > Layouts**. Plasma records shortcuts using the
letters of the active layout, so configure the shortcuts below while Dvorak is
active and press the **physical keys** listed. Plasma then displays the Dvorak
letters those keys produce, shown in the third column.

Physical positions are QWERTY reference positions. The Dvorak letters at the
positions used below are:

| QWERTY physical key | Dvorak letter |
| --- | --- |
| H / J / K / L | d / h / t / n |
| F | u |
| Q | `'` |
| R | p |

## Shortcuts

| KDE action | Physical keys to press | Displayed shortcut (Dvorak) |
| --- | --- | --- |
| KRunner | `Meta+Space` | `Meta+Space` |
| Walk through windows | `Meta+Tab` | `Meta+Tab` |
| Switch to Desktop 1-9 | `Meta+1` through `Meta+9` | `Meta+1` through `Meta+9` |
| Switch to previous desktop | `Meta+H` | `Meta+D` |
| Switch to next desktop | `Meta+L` | `Meta+N` |
| Move window left/down/up/right | `Alt+Shift+H/J/K/L` | `Alt+Shift+D/H/T/N` |
| Quick tile left/right | `Alt+Shift+H/L` | `Alt+Shift+D/N` |
| Close window | `Alt+Q` | `Alt+'` |
| Fullscreen | `Alt+F` | `Alt+U` |

For focus and resize, use KWin scripts or the built-in directional actions and
assign the physical `Alt+H/J/K/L` and `Alt+R` keys respectively; Plasma
displays them as `Alt+D/H/T/N` and `Alt+P`. Do not bind `Meta+C/V/X/Z` as
global shortcuts; those remain application commands.
