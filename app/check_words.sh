#!/bin/sh
# Checks the last words: one file each, one line each, under 80 characters, no repeats.
# Whether a line is funny and kind is for a human to decide.
#   sh check_words.sh            everything in last_words/
#   sh check_words.sh FILE...    only these, - reads from the pipe
if [ $# = 0 ]; then
  dir=$(dirname "$0")/../last_words
  set -- "$dir"/*
fi
export LC_ALL=C
bad=0
for f in "$@"; do
  case "$f" in
    -) continue ;;
    *.txt) [ -f "$f" ] && [ -s "$f" ] || { echo "$f: empty. Say something."; bad=1; } ;;
    *) echo "$f: the file name has to end in .txt"; bad=1 ;;
  esac
done
# awk on a Mac counts bytes, so drop the extra bytes of an emoji before counting.
awk '
  function no(why) { print (FILENAME == "-" || FILENAME == "" ? "" : FILENAME ": ") why; failed = 1 }
  { sub(/\r$/, "") }
  FNR == 2 { no("One line. I will not live to hear a second one.") }
  FNR > 1 { next }
  !NF { no("Blank. Say something."); next }
  { short = $0; gsub(/[\200-\277]/, "", short); n = length(short) }
  n >= 80 { no("Too long. I will be dead before you finish. " n " characters, 79 is the most.") }
  /[[:cntrl:]]|\342\200[\252-\256]|\342\201[\246-\251]/ { no("There is a hidden control character in there.") }
  seen[tolower($0)]++ { no("Somebody already said that: " $0) }
  END { exit failed }
' "$@" || bad=1
exit $bad
