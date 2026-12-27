#!/bin/sh
# Fakes the battery, the browser and launchctl. Never touches your real setup.
# Prints ok, or what went wrong.
cd "$(dirname "$0")/.." || exit 1
t=$(mktemp -d); bad=0
fail() { echo "FAIL $1"; bad=1; }
printf '#!/bin/sh\necho "$1" >> "%s/opened"\n' "$t" > "$t/browser"; chmod +x "$t/browser"
export CLONE_ME_OPEN="$t/browser" CLONE_ME_HOME="$t/data"
mkdir -p "$t/data"

run() { CLONE_ME_PMSET="Now drawing from '$1'
 -InternalBattery-0	$2%; x" sh ./app/charge_alert.sh; }
want() { n=$(cat "$t/opened" 2>/dev/null | wc -l | tr -d ' '); [ "$n" = "$1" ] || fail "$2: opened $n times, want $1"; }
page() { grep -qF -- "$1" "$t/data/now.html" || fail "$2: page does not contain $1"; }

run "Battery Power" 40; want 0 "40 percent"
run "Battery Power" 11; want 0 "11 percent"
run "Battery Power" 10; want 1 "10 percent"
page "<p>10% left.</p>" "percent on the page"
run "Battery Power" 9;  want 1 "9 percent, no repeat"
run "Battery Power" 5;  want 2 "5 percent"
run "Battery Power" 2;  want 3 "2 percent"
run "Battery Power" 1;  want 3 "1 percent, no repeat"
run "AC Power" 1;       want 3 "plugged in"
run "Battery Power" 8;  want 4 "unplugged again"

# With no message set, the page shows a real line from the file.
line=$(sed -n 's/^<h1>\(.*\)<\/h1>$/\1/p' "$t/data/now.html")
cat last_words/*.txt | grep -qxF -- "$line" || fail "random line: got '$line', which is not in last_words/"

# A line can never become HTML, and & and backslashes survive.
printf '%s\n' "MESSAGE='<script>x</script> & a\\nb'" > "$t/data/config"
sh ./app/charge_alert.sh preview; want 5 "preview"
page '<h1>&lt;script&gt;x&lt;/script&gt; &amp; a\nb</h1>' "escaping"

# The screen shouts, the words stay as they were typed.
grep -q '^h1{.*text-transform:uppercase' app/page.html || fail "the page does not shout"

# The page's moods: begging, plugged in, unplugged again.
mood=$(osascript -l JavaScript app/page.test.js app/page.html 2>&1); [ "$mood" = ok ] || fail "page moods: $mood"

# LEVELS works in any order.
echo 'LEVELS="3 20"' > "$t/data/config"
run "AC Power" 50; run "Battery Power" 20; want 6 "own level, 20 percent"
run "Battery Power" 10; want 6 "10 is no longer a level"
run "Battery Power" 3; want 7 "own level, 3 percent"

# The word list, and the checker itself.
sh ./app/check_words.sh || fail "last_words/"
reject() { printf "$1" > "$t/w.txt"; sh ./app/check_words.sh last_words/*.txt "$t/w.txt" >/dev/null && fail "checker let through: $2"; }
accept() { printf "$1" > "$t/w.txt"; sh ./app/check_words.sh last_words/*.txt "$t/w.txt" >/dev/null || fail "checker refused: $2"; }
reject '' "an empty file"
reject '\n' "a blank line"
reject 'a\nb\n' "two lines"
reject 'LAST CALL.\n' "a repeat"
reject 'a\033[31mb\n' "a control character"
reject 'ab\342\200\256cd\n' "a character that flips the text"
reject "$(printf 'x%.0s' $(seq 80))\n" "80 characters"
reject "$(printf '\360\237\224\213%.0s' $(seq 80))\n" "80 emoji"
accept "$(printf 'x%.0s' $(seq 79))" "79 characters, no line break at the end"
accept 'From Windows.\r\n' "a Windows line ending"
accept "$(printf '\360\237\224\213%.0s' $(seq 40))\n" "40 emoji"
echo hi > "$t/w.md"; sh ./app/check_words.sh "$t/w.md" >/dev/null && fail "checker let through: a file that is not .txt"

# say.sh opens GitHub with exactly the line that was typed, or refuses and opens nothing.
urls() { cat "$t/opened" | wc -l | tr -d ' '; }
said() { n=$(urls); sh ./say.sh "$1" >/dev/null || fail "say refused: $1"; [ "$(urls)" = $((n+1)) ] || fail "say opened nothing: $1"
  u=$(tail -1 "$t/opened"); back=$(printf "$(printf '%s' "$u" | sed 's/.*&value=//; s/%/\\x/g')")
  [ "$back" = "$1" ] || fail "say sent '$back', want '$1'"
  case "$u" in "https://github.com/akashmahalik/clone-me-before-i-die/new/main?filename=last_words/"$2".txt&value="*) ;; *) fail "say, file name for '$1': $u" ;; esac; }
silent() { n=$(urls); sh ./say.sh "$1" >/dev/null && fail "say accepted $2"; [ "$(urls)" = "$n" ] || fail "say opened the browser for $2"; }
said 'I was at 100 once. People clapped.' 'i-was-at-100-once-people-clapped'
said '50% & "more"? #1 + $HOME \ <b>' '50-more-1-home-b'
said 'Last call!' 'last-call-*'
said "$(printf '\360\237\224\213')" 'words-*'
# The example people will copy has to work.
example=$(sed -n 's/^ *sh say.sh "\(.*\)"$/\1/p' README.md)
[ -n "$example" ] && sh ./say.sh "$example" >/dev/null || fail "the README example is refused: $example"
silent '' "nothing"
silent 'last call.' "a repeat"
silent "$(printf 'x%.0s' $(seq 80))" "80 characters"
silent "$(printf 'a\nb')" "two lines"

# mine.sh saves exactly what was typed, shows it, and leaves the other settings alone.
mine() { CLONE_ME_HOME="$t/mine" sh ./mine.sh "$@" >/dev/null; }
saved() { got=$(. "$t/mine/config"; printf '%s' "$MESSAGE"); [ "$got" = "$1" ] || fail "mine saved '$got', want '$1'"; }
shown() { grep -qF -- "<h1>$1</h1>" "$t/mine/now.html" || fail "mine: page does not say $1"; }
n=$(urls); echo "I'm dying & you're scrolling." | mine || fail "mine refused a typed line"
saved "I'm dying & you're scrolling."; shown "I'm dying &amp; you're scrolling."
[ "$(urls)" = $((n+1)) ] || fail "mine did not show the page"
printf 'LEVELS="42"\nMESSAGE="old"\n' > "$t/mine/config"
tricky="it's \$(touch $t/ran) \`touch $t/ran\` \"\\n\" 100%"
mine "$tricky" || fail "mine refused quotes and symbols"
saved "$tricky"; [ ! -e "$t/ran" ] || fail "mine ran the sentence as a command"
grep -q '^LEVELS="42"$' "$t/mine/config" || fail "mine lost the other settings"
[ "$(grep -c MESSAGE= "$t/mine/config")" = 1 ] || fail "mine left the old message behind"
mine "$(printf 'a\nb')" && fail "mine accepted two lines"; saved "$tricky"
mine </dev/null && fail "mine went on without an answer"; saved "$tricky"
echo | mine || fail "mine refused an empty answer"; saved ''
line=$(sed -n 's/^<h1>\(.*\)<\/h1>$/\1/p' "$t/mine/now.html")
cat last_words/*.txt | grep -qxF -- "$line" || fail "mine, nothing typed: got '$line', which is not in last_words/"
grep -q '^    sh mine.sh$' README.md || fail "the README does not mention mine.sh"

# Install into a fake home, keep the config on a second install, then uninstall.
mkdir -p "$t/bin" "$t/home"
printf '#!/bin/sh\necho "$1" >> "%s/launchctl"\n' "$t" > "$t/bin/launchctl"; chmod +x "$t/bin/launchctl"
inhome() { HOME="$t/home" PATH="$t/bin:$PATH" sh "$1" >/dev/null || fail "$1 exited with an error"; }
app="$t/home/.clone-me-before-i-die"; pl="$t/home/Library/LaunchAgents/io.github.clone-me-before-i-die.plist"
inhome ./install.sh
for f in charge_alert.sh page.html last_words.txt config; do [ -s "$app/$f" ] || fail "install: no $f"; done
grep -qF "$app/charge_alert.sh" "$pl" || fail "install: plist does not run the installed copy"
CLONE_ME_HOME="$app" sh "$app/charge_alert.sh" preview
line=$(sed -n 's/^<h1>\(.*\)<\/h1>$/\1/p' "$app/now.html")
cat last_words/*.txt | grep -qxF -- "$line" || fail "installed copy: got '$line', which is not in last_words/"
[ "$(wc -l < "$app/last_words.txt")" -eq "$(ls last_words | wc -l)" ] || fail "install: some last words are missing"
echo 'MESSAGE="mine"' > "$app/config"; inhome ./install.sh
grep -q mine "$app/config" || fail "second install overwrote the config"
grep -q bootstrap "$t/launchctl" || fail "install never started the job"
inhome ./uninstall.sh
[ ! -e "$pl" ] || fail "uninstall left the plist, it would start again at login"

[ $bad = 0 ] && echo ok; exit $bad
