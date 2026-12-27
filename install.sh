#!/bin/sh
# Copies the app to ~/.clone-me-before-i-die and checks the battery every minute.
# It copies because macOS does not let background jobs read Downloads, Desktop or Documents.
# Safe to run again: your config is kept.
set -e
cd "$(dirname "$0")"
app="$HOME/.clone-me-before-i-die"
label=io.github.clone-me-before-i-die
plist="$HOME/Library/LaunchAgents/$label.plist"
mkdir -p "$app" "$HOME/Library/LaunchAgents"
cp app/charge_alert.sh app/page.html "$app/"
awk 1 last_words/*.txt > "$app/last_words.txt"
[ -f "$app/config" ] || cp app/config.example "$app/config"
cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$label</string>
<key>ProgramArguments</key><array><string>/bin/sh</string><string>$app/charge_alert.sh</string></array>
<key>StartInterval</key><integer>60</integer>
<key>RunAtLoad</key><true/>
<key>StandardErrorPath</key><string>$app/error.log</string>
</dict></plist>
EOF
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$plist"
echo "Installed. I will be watching the battery."
echo "Want to choose my last words? sh mine.sh"
echo "Settings: $app/config"
echo "See it now: sh $app/charge_alert.sh preview"
