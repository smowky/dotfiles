#!/bin/bash
# Single power menu: Mod+Shift+e and the waybar power button both run this script.
# Every action except Lock asks for confirmation; the default answer is No.

SELECTION="$(printf "󰌾 Lock\n󰤄 Suspend\n󰍃 Log out\n Reboot\n Reboot to UEFI\n󰐥 Shutdown" | vicinae dmenu -p "Select an option:")"

confirm_action() {
    local action="$1"
    CONFIRMATION="$(printf "No\nYes" | vicinae dmenu -p "$action?")"
    [[ "$CONFIRMATION" == "Yes" ]]
}

case "$SELECTION" in
    *Lock*)
        gtklock;;
    *Suspend*)
        if confirm_action "Suspend"; then systemctl suspend; fi;;
    *"Log out"*)
        if confirm_action "Log out"; then swaymsg exit; fi;;
    *"Reboot to UEFI"*)
        if confirm_action "Reboot to UEFI"; then systemctl reboot --firmware-setup; fi;;
    *Reboot*)
        if confirm_action "Reboot"; then systemctl reboot; fi;;
    *Shutdown*)
        if confirm_action "Shutdown"; then systemctl poweroff; fi;;
esac
