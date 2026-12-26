#!/bin/sh
# Turns your line into a pull request: checks it, then opens GitHub with it filled in.
#   sh say.sh "I was at 100 once. People clapped."
# Nothing is sent until you click the green button in your browser.
cd "$(dirname "$0")" || exit 1
repo=https://github.com/akashmahalik/clone-me-before-i-die
line=$*
if [ -z "$line" ]; then
  echo 'Say something. Anything. I am dying here.'
  echo 'Like this: sh say.sh "I was at 100 once. People clapped."'
  exit 1
fi
printf '%s\n' "$line" | sh app/check_words.sh last_words/*.txt - || exit 1

# The file is named after the line. A line with no plain letters gets a number instead.
name=$(printf '%s' "$line" | tr 'A-Z' 'a-z' | LC_ALL=C sed 's/[^a-z0-9][^a-z0-9]*/-/g; s/^-//' | cut -c1-40 | sed 's/-$//')
[ -n "$name" ] || name=words-$(printf '%s' "$line" | cksum | cut -d' ' -f1)
[ ! -e "last_words/$name.txt" ] || name=$name-$(printf '%s' "$line" | cksum | cut -d' ' -f1)

encoded=$(printf '%s' "$line" | od -An -v -tx1 | tr -d ' \n' | sed 's/../%&/g')
echo 'Beautiful. Opening your browser. Go click the green button.'
"${CLONE_ME_OPEN:-open}" "$repo/new/main?filename=last_words/$name.txt&value=$encoded"
