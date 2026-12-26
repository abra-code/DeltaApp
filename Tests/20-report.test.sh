. "${OMCTEST_LIB:?set OMCTEST_LIB, or run via: appletbuilder test}"
. "$OMCTEST_TESTS/lib.test.delta.sh"

make_folders "$OMCTEST_WORK"
OLD="$OMCTEST_WORK/old/App"
NEW="$OMCTEST_WORK/new/App"
REPORT="$OMCTEST_WORK/my report.tsv"

refused() { # <description> <text the alert has>
    alerts_reset
    chains_reset
    omc_run delta.validate.input
    check "$1: alert" "1" "$(alerts_mention "$2")"
    check "$1: no report" "0" "$(chain_asked delta.generate.report)"
}

section "input that is refused"
fill_window "" "$NEW" different "" None
refused "no original folder" 'specify the .*original'
fill_window "$OLD" "/" different "" None
refused "the root folder" 'specify the .*modified'
fill_window "$OLD" "$OMCTEST_WORK/nowhere" different "" None
refused "a missing folder" 'modified.* folder does not exist'
fill_window "$OLD/same.txt" "$NEW" different "" None
refused "a file" 'original.* item is not a folder'
fill_window "$OLD" "$NEW" delta "1.5" None
refused "a size that is not a whole number" 'whole number'

section "input that is accepted"
alerts_reset
chains_reset
fill_window "$OLD" "$NEW" different "1.5" None
omc_run delta.validate.input
check "no alert" "0" "$(alerts_count)"
check "the report is next" "1" "$(chain_asked delta.generate.report)"

section "the report is saved, and the choices with it"
fill_window "$OLD" "$NEW" delta 5 None
omc_dialog_answer save_as "$REPORT"
omc_run delta.generate.report
check_status "it succeeds" 0
check "the header and the rows above 5 bytes" \
"File Path${TAB}old${TAB}new${TAB}Delta
removed.txt${TAB}4${TAB}MISSING${TAB}-4
sub/grow.txt${TAB}5${TAB}15${TAB}10
added.txt${TAB}MISSING${TAB}7${TAB}7" "$(/bin/cat "$REPORT")"
check "original" "$OLD" "$(pref orig_dir)"
check "modified" "$NEW" "$(pref new_dir)"
check "mode" "delta" "$(pref mode)"
check "size" "5" "$(pref delta)"
check "application" "None" "$(pref app)"
check "nothing is opened" "0" "$(opened_count)"

section "an empty size is 0"
fill_window "$OLD" "$NEW" delta "" None
omc_dialog_answer save_as "$REPORT"
omc_run delta.generate.report
check_status "it succeeds" 0
check "a 3 byte change is in" "1" "$(/usr/bin/grep -c '^shrink.txt' "$REPORT")"

section "opening the report"
open_with() { # <open in>
    fill_window "$OLD" "$NEW" missing "" "$1"
    omc_dialog_answer save_as "$REPORT"
    omc_run delta.generate.report
}
open_with "Finder"
check "Finder reveals it" "1" "$(opened_mention '^-R.*my report.tsv')"
open_with "File Manager"
check "File Manager reveals it" "2" "$(opened_mention '^-R.*my report.tsv')"
open_with "Microsoft Excel"
check "an application gets it" "1" "$(opened_mention '^-a.*Microsoft Excel.*my report.tsv')"
open_with "Default App"
check "the default application gets it" "4" "$(opened_count)"

section "a report that cannot be written"
alerts_reset
fill_window "$OLD" "$NEW" different "" "Default App"
omc_dialog_answer save_as "$OMCTEST_WORK/no such folder/report.tsv"
omc_run delta.generate.report
check "an alert says so" "1" "$(alerts_mention 'could not be generated')"
check "nothing more is opened" "4" "$(opened_count)"

section "an earlier report"
printf 'earlier' > "$REPORT"
fill_window "$OLD" "$OMCTEST_WORK/nowhere" different "" None
omc_dialog_answer save_as "$REPORT"
omc_run delta.generate.report
check_status "a comparison that fails" 1
check "leaves it as it was" "earlier" "$(/bin/cat "$REPORT")"

section "a report saved inside a compared folder"
fill_window "$OLD" "$NEW" missing "" None
omc_dialog_answer save_as "$NEW/inside.tsv"
omc_run delta.generate.report
check_exists "it is saved" "$NEW/inside.tsv"
check "it does not list itself" "0" "$(/usr/bin/grep -c inside.tsv "$NEW/inside.tsv")"
/bin/rm -f "$NEW/inside.tsv"
check "no temporary report is left" "" "$(/usr/bin/find "${TMPDIR:-/tmp}" -maxdepth 1 -name 'delta-report.*' 2>/dev/null)"

section "a canceled save panel"
/bin/rm -f "$REPORT"
omc_dialog_answer save_as ""
omc_run delta.generate.report
check_status "is not an error" 0
check_absent "no report" "$REPORT"

omctest_end
