#!/bin/bash

# Script to set Hyprland's active border color
# Can either extract colors from DankMatugen.colors file or use passed arguments

# Check if primary color is passed as argument
if [ "$1" != "" ] && [ "$2" != "" ]; then
    primary_color="$1"
    second_color="$2"
else
    # Fallback to reading from color file
    COLOR_FILE="$HOME/.local/share/color-schemes/DankMatugen.colors"

    if [ ! -f "$COLOR_FILE" ]; then
        echo "Error: Color file not found at $COLOR_FILE" >&2
        exit 1
    fi

    # Extract the DecorationFocus color from the file
    # This is typically the primary accent color in KDE color schemes
    primary_color=$(grep -m 1 "DecorationFocus=" "$COLOR_FILE" | cut -d'=' -f2)

    if [ -z "$primary_color" ]; then
        echo "Error: Could not find DecorationFocus color in the file" >&2
        exit 1
    fi

    # Extract the ForegroundLink color for our second gradient color
    # This typically provides good contrast with the primary color
    second_color=$(grep -m 1 "ForegroundLink=" "$COLOR_FILE" | cut -d'=' -f2)

    if [ -z "$second_color" ]; then
        echo "Warning: Could not find ForegroundLink color, using a fallback" >&2
        second_color="0,0,255"  # Fallback to blue
    fi
fi

# Format colors for hyprctl (rgb format)
rgb_primary="rgb($primary_color)"
rgb_second="rgb($second_color)"

# Convert the RGB comma-separated format to hex for display
IFS=',' read -r r g b <<< "$primary_color"
hex_primary=$(printf "#%02x%02x%02x" "$r" "$g" "$b")

IFS=',' read -r r g b <<< "$second_color"
hex_second=$(printf "#%02x%02x%02x" "$r" "$g" "$b")

echo "Setting Hyprland active border colors:"
echo "Primary: $hex_primary ($rgb_primary)"
echo "Secondary: $hex_second ($rgb_second)"

# Set Hyprland active border color with the extracted colors
hyprctl keyword general:col.active_border "$rgb_primary $rgb_second 45deg"

# Exit with the status of the hyprctl command
exit $?
