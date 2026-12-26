#!/bin/sh
# Stops the battery check. Your config stays until you delete the folder yourself.
app="$HOME/.clone-me-before-i-die"
label=io.github.clone-me-before-i-die
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null
[ -f "$HOME/Library/LaunchAgents/$label.plist" ] && mv "$HOME/Library/LaunchAgents/$label.plist" "$app/"
echo "Stopped. So this is goodbye."
echo "To remove everything else, delete $app"
