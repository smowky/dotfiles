#!/bin/sh
# Key binding popup, opened from the waybar keyboard-layout module.
# Keep in sync with sway/config.d/default and sway/cheatsheet.
yad --title="Sway key bindings" --no-buttons --geometry=520x640-15-40 --list \
  --column=Key --column=Action \
  "Mod4 (Super)" "Mod key" \
  "Mod+Return" "Terminal (alacritty)" \
  "Mod+d" "Launcher (vicinae)" \
  "Mod+Shift+d" "Application menu (nwg-drawer)" \
  "Mod+Tab" "Window switcher (vicinae)" \
  "Mod+Shift+e" "Power menu (vicinae)" \
  "Mod+Escape" "Lock screen (gtklock)" \
  "Mod+Ctrl+v" "Clipboard history (vicinae)" \
  "Mod+o" "Firefox" \
  "Mod+n" "New workspace" \
  "Mod+Shift+r" "Rename workspace" \
  "Mod+q" "Close window" \
  "Mod+Shift+c" "Reload sway config" \
  "Mod+h/j/k/l or arrows" "Focus window" \
  "Mod+Shift+h/j/k/l or arrows" "Move window" \
  "Mod+1 ... 0" "Switch workspace 1-10" \
  "Mod+Shift+1 ... 0" "Move window to workspace 1-10" \
  "Mod+v / Mod+b" "Split vertical / horizontal" \
  "Mod+s / Mod+w / Mod+e" "Stacking / tabbed / toggle split" \
  "Mod+f" "Fullscreen" \
  "Mod+Shift+space" "Toggle floating" \
  "Mod+space" "Switch tiling / floating focus" \
  "Mod+a" "Focus parent" \
  "Mod+Shift+minus / Mod+minus" "Send to / show scratchpad" \
  "Mod+f1 / f2 / f3" "Morgen / Planify / Obsidian scratchpad" \
  "Mod+Ctrl+h/j/k/l or arrows" "Resize" \
  "Mod+scroll" "Resize floating window" \
  "Mod1 (Alt)+arrows" "Focus monitor" \
  "Mod1+Shift+arrows" "Move window to monitor" \
  "Print" "Screenshot: area select (swappy)" \
  "Ctrl+Print" "Screenshot: window" \
  "Shift+Print" "Screenshot: display" \
  "Volume / media / brightness keys" "pamixer, playerctl, brightnessctl"
