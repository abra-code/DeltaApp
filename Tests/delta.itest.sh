# Tests/delta.itest.sh - Delta through the real engine (appletbuilder itest): the launch chain, the
# controls' actionIDs, the folder and save panels, and the report made from the window.

eval "$(/usr/bin/sed -n 's/^\([A-Z][A-Z0-9_]*_ID\)=\([0-9][0-9]*\)$/\1=\2/p' \
    "$ITEST_APP/Contents/Resources/Scripts/lib.delta.sh")"
GENERATE_ID=10
CHOOSE_ORIGINAL_ID=11
CHOOSE_MODIFIED_ID=12

/bin/mkdir -p "$ITEST_WORK/old" "$ITEST_WORK/new"
printf '12345' > "$ITEST_WORK/old/grow.txt"
printf '1234567890' > "$ITEST_WORK/new/grow.txt"
printf 'gone' > "$ITEST_WORK/old/removed.txt"
REPORT="$ITEST_WORK/report.tsv"

section "The launch opens a filled-in window"
itest_wait_idle 60
window="$(itest_windows | /usr/bin/head -1)"
check "one window" "1" "$(itest_windows | /usr/bin/grep -c .)"
check "the default mode" "different" "$(itest_value "$window" "$MODE_ID")"
check "the default application" "None" "$(itest_value "$window" "$OPEN_IN_ID")"

section "The Choose buttons"
itest_answer_open "$ITEST_WORK/old"
itest_click "$window" "$CHOOSE_ORIGINAL_ID" > /dev/null
itest_wait_idle 60
itest_answer_open "$ITEST_WORK/new"
itest_click "$window" "$CHOOSE_MODIFIED_ID" > /dev/null
itest_wait_idle 60
check_contains "original" "/old" "$(itest_value "$window" "$ORIGINAL_ID")"
check_contains "modified" "/new" "$(itest_value "$window" "$MODIFIED_ID")"

section "The application menu"
itest_click "$window" "$APP_DEFAULT_ID" > /dev/null
itest_wait_idle 60
check "Default App" "Default App" "$(itest_value "$window" "$OPEN_IN_ID")"
itest_click "$window" "$APP_NONE_ID" > /dev/null
itest_wait_idle 60
check "None" "None" "$(itest_value "$window" "$OPEN_IN_ID")"

section "Generate Report"
itest_answer_save "$REPORT"
itest_click "$window" "$GENERATE_ID" > /dev/null
itest_wait_idle 60
check "the save panel's file name" "delta-report.tsv" "$(itest_panel last defaultName)"
check "the report" "File Path	old	new	Delta
grow.txt	5	10	5
removed.txt	4	MISSING	-4" "$(/bin/cat "$REPORT" 2>/dev/null)"

section "A canceled save panel makes no report"
/bin/rm -f "$REPORT"
itest_answer_cancel
itest_click "$window" "$GENERATE_ID" > /dev/null
itest_wait_idle 60
check "no file" "no" "$([ -e "$REPORT" ] && echo yes || echo no)"

itest_close "$window" > /dev/null
itest_wait_idle 60
