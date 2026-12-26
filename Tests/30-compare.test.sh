. "${OMCTEST_LIB:?set OMCTEST_LIB, or run via: appletbuilder test}"
. "$OMCTEST_TESTS/lib.test.delta.sh"

make_folders "$OMCTEST_WORK"
OLD="$OMCTEST_WORK/old/App"
NEW="$OMCTEST_WORK/new/App"
compare() { /bin/bash "$COMPARE" "$@" 2>/dev/null; }

section "every file"
check "all" \
"File Path${TAB}old${TAB}new${TAB}Delta${TAB}Identical?
content.txt${TAB}4${TAB}4${TAB}0${TAB}false
removed.txt${TAB}4${TAB}MISSING${TAB}-4${TAB}false
same.txt${TAB}4${TAB}4${TAB}0${TAB}true
shrink.txt${TAB}8${TAB}5${TAB}-3${TAB}false
sub/grow.txt${TAB}5${TAB}15${TAB}10${TAB}false
added.txt${TAB}MISSING${TAB}7${TAB}7${TAB}false" "$(compare "$OLD" "$NEW" all)"
check "all is the default" "$(compare "$OLD" "$NEW" all)" "$(compare "$OLD" "$NEW")"

section "only different"
check "a changed content of the same size is in, an identical file is not" \
"File Path${TAB}old${TAB}new${TAB}Delta
content.txt${TAB}4${TAB}4${TAB}0
removed.txt${TAB}4${TAB}MISSING${TAB}-4
shrink.txt${TAB}8${TAB}5${TAB}-3
sub/grow.txt${TAB}5${TAB}15${TAB}10
added.txt${TAB}MISSING${TAB}7${TAB}7" "$(compare "$OLD" "$NEW" different)"

section "only missing"
check "missing" \
"File Path${TAB}old${TAB}new${TAB}Delta
removed.txt${TAB}4${TAB}MISSING${TAB}-4
added.txt${TAB}MISSING${TAB}7${TAB}7" "$(compare "$OLD" "$NEW" missing)"

section "a size threshold"
rows() { compare "$OLD" "$NEW" "$1" | /usr/bin/cut -f 1 | /usr/bin/tr '\n' ' '; }
check "a delta equal to it is out" "File Path removed.txt sub/grow.txt added.txt " "$(rows 3)"
check "one above it is in" "File Path removed.txt shrink.txt sub/grow.txt added.txt " "$(rows 2)"

section "names that need care"
/bin/mkdir -p "$OMCTEST_WORK/names/one/a" "$OMCTEST_WORK/names/two"
printf 1 > "$OMCTEST_WORK/names/one/100%d \$HOME 'q' \"d\" \\n.txt"
printf 1 > "$OMCTEST_WORK/names/one/za żółć.txt"
printf 1 > "$OMCTEST_WORK/names/one/a.txt"
printf 1 > "$OMCTEST_WORK/names/one/a/z"
check "kept as they are, a folder's files together" \
"100%d \$HOME 'q' \"d\" \\n.txt
a/z
a.txt
za żółć.txt" "$(compare "$OMCTEST_WORK/names/one" "$OMCTEST_WORK/names/two" missing | /usr/bin/sed 1d | /usr/bin/cut -f 1)"
/bin/cp -R "$OMCTEST_WORK/names/one/." "$OMCTEST_WORK/names/two"
check "and their contents are compared" "4" \
    "$(compare "$OMCTEST_WORK/names/one" "$OMCTEST_WORK/names/two" all | /usr/bin/grep -c "${TAB}true$")"

/bin/mkdir -p "$OMCTEST_WORK/names/with${TAB}tab"
check "a tab in a folder's name adds no column" "File Path${TAB}with tab${TAB}two${TAB}Delta" \
    "$(compare "$OMCTEST_WORK/names/with${TAB}tab" "$OMCTEST_WORK/names/two" missing | /usr/bin/head -1)"

section "the results of one batch"
/bin/mkdir "$OMCTEST_WORK/results"
/bin/bash -c 'printf "earlier\n" > "$4/$$"; exec /bin/bash "$1" "$2" "$3" "$4" same.txt' - \
    "$APP_SCRIPTS/compare.contents.bash" "$OLD" "$NEW" "$OMCTEST_WORK/results"
check "are added to those of an earlier batch with the same process id" "earlier same.txt " \
    "$(/bin/cat "$OMCTEST_WORK/results/"* | /usr/bin/tr '\n' ' ')"
/bin/bash "$APP_SCRIPTS/compare.contents.bash" "$OLD" "$NEW" "$OMCTEST_WORK/nowhere" same.txt 2>/dev/null
check "status 1 when they cannot be written" "1" "$?"

section "more files than one batch"
/bin/mkdir -p "$OMCTEST_WORK/many/one"
count=0
while [ "$count" -lt 250 ]; do
    printf '%03d' "$count" > "$OMCTEST_WORK/many/one/$count"
    count=$((count + 1))
done
/bin/cp -R "$OMCTEST_WORK/many/one" "$OMCTEST_WORK/many/two"
printf 'xxx' > "$OMCTEST_WORK/many/two/199"
check "249 identical" "249" "$(compare "$OMCTEST_WORK/many/one" "$OMCTEST_WORK/many/two" all | /usr/bin/grep -c "${TAB}true$")"
check "one different" "199" "$(compare "$OMCTEST_WORK/many/one" "$OMCTEST_WORK/many/two" different | /usr/bin/sed 1d | /usr/bin/cut -f 1)"

section "empty folders and large files"
/bin/mkdir -p "$OMCTEST_WORK/empty/one" "$OMCTEST_WORK/empty/two"
check "two empty folders: only the header" "1" "$(compare "$OMCTEST_WORK/empty/one" "$OMCTEST_WORK/empty/two" all | /usr/bin/wc -l | /usr/bin/tr -d ' ')"
check "all files added" "249 " "$(compare "$OMCTEST_WORK/empty/one" "$OMCTEST_WORK/many/one" missing | /usr/bin/sed 1d | /usr/bin/sort -n | /usr/bin/tail -1 | /usr/bin/cut -f 1) "
/usr/bin/python3 -c 'import sys; open(sys.argv[1], "wb").truncate(5000000001)' "$OMCTEST_WORK/empty/two/big"
check "a size above 4 GB is exact" "big${TAB}MISSING${TAB}5000000001${TAB}5000000001" \
    "$(compare "$OMCTEST_WORK/empty/one" "$OMCTEST_WORK/empty/two" missing | /usr/bin/sed 1d)"

section "exit status"
compare "$OLD" "$NEW" all > /dev/null
check "0 when done" "0" "$?"
compare "$OLD" "$OMCTEST_WORK/nowhere" all > /dev/null
check "1 for a missing folder" "1" "$?"
compare "$OLD" "$NEW" sideways > /dev/null
check "1 for an unknown mode" "1" "$?"
if [ "$(/usr/bin/id -u)" -ne 0 ]; then
    /bin/chmod 000 "$NEW/same.txt"
    compare "$OLD" "$NEW" all > /dev/null
    check "3 for a file that cannot be read" "3" "$?"
    /bin/chmod 644 "$NEW/same.txt"
    /bin/chmod 000 "$NEW/sub"
    compare "$OLD" "$NEW" missing > /dev/null
    check "3 for a folder that cannot be read" "3" "$?"
    /bin/chmod 755 "$NEW/sub"
fi
check "no temporary folder is left" "" "$(/usr/bin/find "${TMPDIR:-/tmp}" -maxdepth 1 -name 'delta.*' 2>/dev/null)"

omctest_end
