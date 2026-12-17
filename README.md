# Dotfiles

Personal configuration for a Wayland desktop running sway on EndeavourOS.

Components:
- sway: tiling Wayland compositor
- kanshi: output (monitor) profiles
- waybar: top bar
- vicinae: application launcher and clipboard history
- nwg-drawer: application menu (grid of installed apps)
- fuzzel: list menus (window switcher, keyboard power menu)
- wofi: list menus (waybar launcher, waybar power menu)

## Requirements

Packages used by the configs and scripts:

- sway, swayidle, kanshi, waybar, mako, autotiling
- wofi (waybar launcher and waybar power menu)
- fuzzel (window switcher and keyboard power menu)
- gtklock, swaylock (lock screen; `lockman.sh` uses swaylock)
- vicinae (launcher and clipboard history), nwg-drawer, thunar
- alacritty (terminal, used by `$term` and the waybar on-click actions), foot (foot server started at login)
- yad (key binding popup opened from the waybar keyboard-layout module)
- firefox, obsidian, planify, morgen (applications bound or auto-started)
- grim, slurp, swappy (screenshots)
- brightnessctl, playerctl, pamixer (volume and brightness keys), pactl (waybar volume module)
- blueman, pavucontrol, nmtui (waybar on-click actions)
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
  - `scripts/`: helper scripts called from sway and kanshi
- `kanshi/config`: output profiles
- `waybar/`: `config` (modules, top bar), `style.css`, `scripts/` (weather, power menu, key bindings popup, battery)
- `wofi/`: `config` (launcher), `config.power` (waybar power menu), `style.css`, `style.widgets.css`, `windows.py`

## Installation

Symlinks from this repo into `~/.config/` are created by Ansible.

## Configuration

### Weather location

`waybar/scripts/weather.sh` takes the location from the first argument, then from the `WEATHER_LOCATION` environment variable, and defaults to `Prague`.

    export WEATHER_LOCATION="Brno"

The waybar weather module runs the script with no argument, so it uses `WEATHER_LOCATION`. Set the variable in the session environment, for example in `~/.config/environment.d/`.

Spaces in the location are fine. The script encodes them.

### Menus and launchers

Each menu has one job. Which tool opens it depends on where it is opened from:

- Launcher (`$mod+d`): vicinae. Needs `vicinae server`, started at login.
- Application menu (`$mod+Shift+d`): nwg-drawer. Started resident at login.
- Window switcher (`$mod+p`): `sway/scripts/window_switcher.sh`, a fuzzel list of open windows.
- Power menu, keyboard (`$mod+Shift+e`): `sway/scripts/power_menu.sh`, a fuzzel list.
- Launcher button, waybar top left: wofi `drun`, using `wofi/config`.
- Power button, waybar right side: `waybar/scripts/power-menu.sh`, a wofi list using `wofi/config.power`.
- Clipboard history (`$mod+Ctrl+v`): vicinae.

Fuzzel and wofi are both installed. The sway keybindings use fuzzel; the waybar buttons use wofi. The two power menus are separate: the keyboard one and the waybar one.

`wofi/windows.py` is not called by any config in this repo.

Terminal: `$term` in `sway/config.d/default` is alacritty. The waybar on-click actions and `term=` in `wofi/config` also use alacritty.

### Output profiles (kanshi)

`kanshi/config` defines six profiles:

- `home_3_monitors`: laptop panel plus two BenQ GW2470 monitors
- `home_2_monitors`: laptop panel disabled, two BenQ monitors
- `home_1_monitor`: laptop panel plus one BenQ monitor
- `laptop_only`: laptop panel only
- `work_3_monitors`: laptop panel plus two HP Z24i G2 monitors
- `work_22monitors`: laptop panel disabled, two HP Z24i G2 monitors

Monitor names are EDID serial strings and are specific to this hardware. Edit them for other machines. Each profile runs `sway/scripts/map_workspaces.sh`, which assigns workspaces 1-5 to the left output and 6-10 to the right output, based on the outputs present.

Workspace-to-output mapping lives only in `map_workspaces.sh`. Sway's `output` file does not assign workspaces.

## Top bar

Waybar is the only bar. It runs at the top of each output (`layer: top`, `position: top`). Sway hands the bar to waybar through `swaybar_command waybar` in `sway/config.d/theme`.

Waybar's volume module uses `pactl`. The volume key bindings in sway use `pamixer`.

## Key bindings

See `sway/cheatsheet` for the full list. Clicking the keyboard-layout module in waybar opens a popup with the main bindings (`waybar/scripts/keyhint.sh`).

## Testing changes

- Validate the sway config without restarting: `sway -C -c ~/.config/sway/config`
- Reload sway: `swaymsg reload`
- Restart waybar: `pkill waybar; waybar &`

## Notes

- Hostnames, monitor serials, and output names are personal to this machine.
- The weather icon comes from wttr.in, which geolocates by IP. It does not use `WEATHER_LOCATION`.
