#!/bin/sh

# Get config directory
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

# Get workspace ID
if [ -n "$1" ]; then
  WORKSPACE_ID="$1"
else
  WORKSPACE_ID="${NAME#space.}"
fi

# Get focused workspace
FOCUSED=$(/opt/homebrew/bin/omniwmctl query workspaces --focused --fields display-name --format tsv 2>/dev/null | tail -n +2 | head -1 | cut -f2)

# Determine which apps are in the workspace
APPS=$(/opt/homebrew/bin/omniwmctl query windows --workspace "$WORKSPACE_ID" --fields app --format text 2>/dev/null | tail -n +2)

ICON=$(get_icon "$APPS")

# Set the icon
sketchybar --set "$NAME" icon="$ICON"

# Highlight if focused
if [ "$WORKSPACE_ID" = "$FOCUSED" ]; then
  sketchybar --set $NAME \
    background.color=$MAUVE \
    label.color=$CRUST \
    icon.color=$CRUST
else
  sketchybar --set $NAME \
    background.drawing=off \
    label.color=$TEXT \
    icon.color=$TEXT
fi
