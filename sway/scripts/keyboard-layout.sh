#!/bin/sh
# Apply the system X11 keyboard layout/variant (localectl) to sway keyboards.
layout=$(localectl status | sed -n 's/^ *X11 Layout: *//p')
variant=$(localectl status | sed -n 's/^ *X11 Variant: *//p')
[ -n "$layout" ] && swaymsg input type:keyboard xkb_layout "$layout"
[ -n "$variant" ] && swaymsg input type:keyboard xkb_variant "$variant"
exit 0
