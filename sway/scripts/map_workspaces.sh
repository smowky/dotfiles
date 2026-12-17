#!/usr/bin/env bash
# Put workspaces 1-5 on the left output and 6-9,0 on the right output.
# Run from kanshi (`exec` in every profile) after an output configuration change.
#
# Output choice (by physical position, .rect.x):
#   2+ externals         -> left = leftmost external, right = rightmost external
#   1 external + laptop  -> left = laptop, right = external
#   1 external only      -> everything on the external
#   laptop only          -> everything on the laptop

LAPTOP="eDP-1"
LEFT_WS=(1 2 3 4 5)
RIGHT_WS=(6 7 8 9 0)
LOG="${XDG_RUNTIME_DIR:-/tmp}/map_workspaces.log"

log() { echo "$(date '+%F %T') $*" >> "$LOG"; }

# Only one instance at a time; kanshi can fire several times in a row
exec 9> "${XDG_RUNTIME_DIR:-/tmp}/map_workspaces.lock"
flock -n 9 || { log "already running, skipping"; exit 0; }

# Wait until the output layout stops changing (max ~3s)
prev=""
for _ in {1..10}; do
    cur=$(swaymsg -t get_outputs | jq -c '[.[] | select(.active) | {name, x: .rect.x}]')
    [[ -n "$prev" && "$cur" == "$prev" ]] && break
    prev="$cur"
    sleep 0.3
done

mapfile -t externals < <(swaymsg -t get_outputs |
    jq -r --arg l "$LAPTOP" '[.[] | select(.active and .name != $l)] | sort_by(.rect.x, .rect.y) | .[].name')
laptop_active=$(swaymsg -t get_outputs | jq -r --arg l "$LAPTOP" 'any(.[]; .active and .name == $l)')

if (( ${#externals[@]} >= 2 )); then
    LEFT="${externals[0]}"
    RIGHT="${externals[-1]}"
elif (( ${#externals[@]} == 1 )); then
    RIGHT="${externals[0]}"
    [[ "$laptop_active" == true ]] && LEFT="$LAPTOP" || LEFT="$RIGHT"
else
    LEFT="$LAPTOP"
    RIGHT="$LAPTOP"
fi
log "left=$LEFT right=$RIGHT (externals: ${externals[*]:-none}, laptop active: $laptop_active)"

# Assignments for workspaces created later. Set them before moving, so that when an
# output loses its last workspace, sway names the replacement after one assigned to it.
for ws in "${LEFT_WS[@]}";  do swaymsg -q "workspace $ws output \"$LEFT\" \"$LAPTOP\""; done
for ws in "${RIGHT_WS[@]}"; do swaymsg -q "workspace $ws output \"$RIGHT\" \"$LAPTOP\""; done

# Remember what is visible/focused so it can be restored afterwards
focused=$(swaymsg -t get_workspaces | jq -r '.[] | select(.focused) | .name')
mapfile -t visible < <(swaymsg -t get_workspaces | jq -r '.[] | select(.visible and (.focused | not)) | .name')

target_for() {
    local n=$1 ws
    for ws in "${LEFT_WS[@]}";  do [[ "$n" == "$ws" ]] && { echo "$LEFT";  return; }; done
    for ws in "${RIGHT_WS[@]}"; do [[ "$n" == "$ws" ]] && { echo "$RIGHT"; return; }; done
}

# Move only existing workspaces; match by .num so renamed ones ("3:web") are included
while IFS=$'\t' read -r num output name; do
    target=$(target_for "$num")
    [[ -z "$target" || "$target" == "$output" ]] && continue
    log "moving '$name' from $output to $target"
    swaymsg -q "workspace --no-auto-back-and-forth \"$name\"; move workspace to output \"$target\""
done < <(swaymsg -t get_workspaces | jq -r '.[] | [.num, .output, .name] | @tsv')

# Restore visible workspaces on each output, then the original focus
for ws in "${visible[@]}"; do
    swaymsg -q "workspace --no-auto-back-and-forth \"$ws\""
done
[[ -n "$focused" ]] && swaymsg -q "workspace --no-auto-back-and-forth \"$focused\""

log "done"
