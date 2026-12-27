#!/bin/sh
# Your own sentence, on your own Mac. Asks for it, saves it, then shows you the page.
#   sh mine.sh
# It never leaves your Mac. To give a line to strangers instead, use say.sh.
cd "$(dirname "$0")" || exit 1
data="${CLONE_ME_HOME:-$HOME/.clone-me-before-i-die}"
if [ $# -gt 0 ]; then line=$*
else
  echo 'What should I say when I am dying? Type it and press Enter.'
  echo 'Nothing to say? Just press Enter. Strangers will speak for me.'
  IFS= read -r line || [ -n "$line" ] || exit 1
fi
if [ "$(printf '%s\n' "$line" | wc -l)" -ne 1 ]; then
  echo 'One line. I will not live to hear a second one.'; exit 1
fi

mkdir -p "$data" || exit 1
[ -f "$data/config" ] || cp app/config.example "$data/config" || exit 1
# The config is a shell file, so the line goes in single quotes and can never run as a command.
quoted=$(printf '%s' "$line" | sed "s/'/'\\\\''/g")
new=$(LINE="MESSAGE='$quoted'" awk '
  /^[ \t]*MESSAGE=/ { if (!done) print ENVIRON["LINE"]; done = 1; next }
  { print }
  END { if (!done) print ENVIRON["LINE"] }
' "$data/config") || exit 1
if ! printf '%s\n' "$new" | sh -n 2>/dev/null; then
  echo "I cannot read my own config. Please look at $data/config"; exit 1
fi
printf '%s\n' "$new" > "$data/config" || exit 1

if [ -n "$line" ]; then echo 'Noted. Those will be my last words.'
else echo 'Fine. Strangers will speak for me.'; fi
sh app/charge_alert.sh preview
