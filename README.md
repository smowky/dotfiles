# Dotfiles

Personal configuration for a Wayland desktop running sway on EndevourOS.

Components:
- sway: tiling Wayland compositor
- kanshi: dynamic output (monitor) profiles
- waybar: top bar only
- wofi: menus (power, screenshot, window switcher, keyhints)
- vicinae: application launcher (toggled from sway)
- nwg-drawer: application menu

## Requirements

Packages used by the configs and scripts:

- sway, swayidle, kanshi, waybar, wofi, mako, autotiling
- gtklock, swaylock (lock screen; `lockman.sh` uses swaylock)
- vicinae (launcher and clipboard history), nwg-drawer, thunar
- alacritty (default terminal), foot (foot server started at login)
- firefox, obsidian, planify, morgen (applications bound or auto-started)
- grim, slurp, swappy (screenshots)
- brightnessctl, playerctl, pamixer (volume keys), pactl (waybar volume module)
- nm-applet, firewall-applet, eos-welcome (EndeavourOS)
- jq, curl, python3, localectl (keyboard layout script)
- polkit-gnome (authentication agent)

Prerequisites: install the base setup from the sway bootstrap demo:
https://github.com/smowky/sway-bootstrap

## Layout

Each top-level directory maps to a directory under `~/.config/`:

- `sway/`: `config` includes everything in `config.d/`
  - `config.d/default`: variables, key bindings, `$launcher`, `$menu`, `$term`
  - `config.d/autostart_applications`: `exec` lines run at login
  - `config.d/input`, `output`, `theme`, `clamshell`, `application_defaults`, `50-systemd-user.conf`
  - `keyboard.conf`: reference list of XKB layouts. Not included by the config; kept for lookup.
  - `cheatsheet`: key binding reference
  - `scripts/`: helper scripts called from sway and kanshi (`map_workspaces.sh`, `keyboard-layout.sh`, and others)
- `kanshi/config`: output profiles
- `waybar/`: `config` (modules, top bar), `style.css`, `scripts/`
- `wofi/`: `config`, `config.power`, `config.screenshot`, `style.css`, `style.widgets.css`, `windows.py`

## Installation

Symlinks from this repo into `~/.config/` are created by Ansible.

Manual step: `sway/config` runs `exec ~/set_once.sh` on startup. That script is not in this repo. Create it, or remove the line, before starting sway.

## Configuration

### Weather location

`sway/scripts/weather.sh` and `waybar/scripts/weather.sh` take the location from the first argument, then from the `WEATHER_LOCATION` environment variable, and default to `Prague`.

    export WEATHER_LOCATION="Brno"

The waybar weather module runs the script with no argument, so it uses `WEATHER_LOCATION`. Set the variable in the session environment, for example in `~/.config/environment.d/`.

Spaces in the location are fine. The script encodes them.

### Terminal and launchers

- Terminal: `$term` in `sway/config.d/default` (alacritty)
- App launcher: `$launcher = vicinae toggle`. Fuzzel is available as a commented-out alternative.
- Clipboard history: `vicinae` (`$mod+Ctrl+v`)
- Application menu: `$menu = nwg-drawer`
- Power menu: `sway/scripts/power_menu.sh` (wofi)

### Output profiles (kanshi)

`kanshi/config` defines five profiles:

- `home_3_monitors`: laptop panel plus two BenQ GW2470 monitors
- `home_2_monitors`: laptop panel disabled, two BenQ monitors
- `laptop_only`: laptop panel only
- `work_3_monitors`: laptop panel plus two HP Z24i G2 monitors
- `work_22monitors`: laptop panel disabled, two HP Z24i G2 monitors

Monitor names are EDID serial strings and are specific to this hardware. Edit them for other machines. Each profile runs `sway/scripts/map_workspaces.sh`, which assigns workspaces 1-5 to the left output and 6-10 to the right output, based on the outputs present.

Workspace-to-output mapping lives only in `map_workspaces.sh`. Sway's `output` file does not assign workspaces.

## Top bar

Waybar is the only bar. It runs at the top of each output (`layer: top`, `position: top`). Sway hands the bar to waybar through `swaybar_command waybar` in `sway/config.d/theme`.

Waybar's volume module uses `pactl`. The volume key bindings in sway use `pamixer`.

## Key bindings

See `sway/cheatsheet` for the full list.

## Testing changes

- Validate the sway config without restarting: `sway -C -c ~/.config/sway/config`
- Reload sway: `swaymsg reload`
- Restart waybar: `pkill waybar; waybar &`

## Notes

- Hostnames, monitor serials, and output names are personal to this machine.
- The weather icon comes from wttr.in, which geolocates by IP. It does not use `WEATHER_LOCATION`.
