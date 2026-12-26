#!/bin/sh
# Opens a full page with someone's last words when the battery is nearly empty.
# launchd runs this every 60 seconds. Each level fires once; plugging in resets it.
#   ./charge_alert.sh           check the battery
#   ./charge_alert.sh preview   show the page now, whatever the battery says
dir=$(cd "$(dirname "$0")" && pwd)
# install.sh puts all the words in one file next to this script. In the repo they are one file each.
if [ -f "$dir/last_words.txt" ]; then set -- "$1" "$dir/last_words.txt"
else set -- "$1" "$dir"/../last_words/*.txt; fi
mode=$1; shift
data="${CLONE_ME_HOME:-$HOME/.clone-me-before-i-die}"
mkdir -p "$data" || exit 1

LEVELS="10 5 3"
MESSAGE=""
BROWSER=""
[ -f "$data/config" ] && . "$data/config"

show() { # $1 = battery percent, the rest = files with last words
  left=$1; shift
  words=$MESSAGE
  if [ -z "$words" ]; then
    words=$(awk -v seed="$$$(date +%s)" 'BEGIN{srand(seed)} {sub(/\r$/,"")} NF{line[++n]=$0} END{if(n)print line[int(rand()*n)+1]}' "$@")
  fi
  [ -n "$words" ] || words="CHARGE. NOW."
  # Escaped, because these lines come from strangers on the internet.
  safe=$(printf '%s' "$words" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
  WORDS=$safe PCT=$left awk '
    function put(s, key, val,  i) {
      i = index(s, key)
      return i ? substr(s, 1, i-1) val substr(s, i+length(key)) : s
    }
    { print put(put($0, "{{WORDS}}", ENVIRON["WORDS"]), "{{PCT}}", ENVIRON["PCT"]) }
  ' "$dir/page.html" > "$data/now.html" || return 1
  if [ -n "$CLONE_ME_OPEN" ]; then "$CLONE_ME_OPEN" "$data/now.html"
  elif [ -n "$BROWSER" ]; then open -a "$BROWSER" "$data/now.html"
  else open "$data/now.html"; fi
}

if [ "$mode" = preview ]; then show 3 "$@"; exit; fi

battery="${CLONE_ME_PMSET:-$(/usr/bin/pmset -g batt)}"
case "$battery" in
  *"'Battery Power'"*) ;;
  *) echo 101 > "$data/last"; exit 0 ;;
esac
pct=$(printf '%s\n' "$battery" | grep -oE '[0-9]+%' | head -1 | tr -d '%')
[ -n "$pct" ] || exit 0

# The lowest level we have reached, in whatever order LEVELS is written.
level=101
for l in $LEVELS; do
  [ "$pct" -le "$l" ] && [ "$l" -lt "$level" ] && level=$l
done
last=$(cat "$data/last" 2>/dev/null)
[ "$level" -lt "${last:-101}" ] || exit 0
show "$pct" "$@" && echo "$level" > "$data/last"
