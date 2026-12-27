#!/bin/bash
# Checks Delta itself, installed by install-applet.sh: a comparison of two folders with this system's own
# tools (find, sort, awk, cmp), where one file differs and one is equal.
#
# Usage: check-delta.sh

app="$HOME/Applications/Delta.app"
work="$(/usr/bin/mktemp -d)" || exit 1
/bin/mkdir "$work/old" "$work/new" || exit 1
printf 'same' | /usr/bin/tee "$work/old/same.txt" > "$work/new/same.txt"
printf 'aaaa' > "$work/old/content.txt"
printf 'bbbb' > "$work/new/content.txt"
report="$(/bin/bash "$app/Contents/Resources/Scripts/compare.folders.bash" "$work/old" "$work/new" different)" || exit 1
printf '%s\n' "$report"
case "$report" in
    *same.txt*) echo "::error::Delta reports equal files as different"; exit 1 ;;
    *content.txt*) ;;
    *) echo "::error::Delta does not report the file that differs"; exit 1 ;;
esac
echo "Delta checked"
