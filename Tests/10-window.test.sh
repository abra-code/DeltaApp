. "${OMCTEST_LIB:?set OMCTEST_LIB, or run via: appletbuilder test}"
. "$OMCTEST_TESTS/lib.test.delta.sh"

section "first launch: the defaults"
omc_run delta.init
check "only different files" "different" "$(ui_value "$MODE_ID")"
check "nothing opens the report" "None" "$(ui_value "$OPEN_IN_ID")"
check "the size field does not apply" "disabled" "$(enabled_state "$SIZE_DELTA_ID")"

section "the last report's choices come back"
write_pref() { "$OMC_OMC_SUPPORT_PATH/defaults" write "$PREFS_DOMAIN" "$1" -string "$2"; }
write_pref orig_dir "/tmp/it's old"
write_pref new_dir "/tmp/new"
write_pref mode delta
write_pref delta 16
write_pref app "Microsoft Excel"
omc_run delta.init
check "original" "/tmp/it's old" "$(ui_value "$ORIGINAL_ID")"
check "modified" "/tmp/new" "$(ui_value "$MODIFIED_ID")"
check "mode" "delta" "$(ui_value "$MODE_ID")"
check "size" "16" "$(ui_value "$SIZE_DELTA_ID")"
check "application" "Microsoft Excel" "$(ui_value "$OPEN_IN_ID")"
check "the size field applies" "enabled" "$(enabled_state "$SIZE_DELTA_ID")"

section "a saved mode the menu does not have"
write_pref mode bogus
omc_run delta.init
check "falls back to the default" "different" "$(ui_value "$MODE_ID")"

section "the report menu switches the size field"
omc_fire delta.mode.choice.change "$MODE_ID" delta
check "on for a size delta" "enabled" "$(enabled_state "$SIZE_DELTA_ID")"
omc_fire delta.mode.choice.change "$MODE_ID" missing
check "off otherwise" "disabled" "$(enabled_state "$SIZE_DELTA_ID")"

section "choosing folders"
omc_dialog_answer choose_folder "$OMCTEST_WORK/one"
omc_run delta.choose.original
omc_dialog_answer choose_folder "$OMCTEST_WORK/two"
omc_run delta.choose.modified
check "original" "$OMCTEST_WORK/one" "$(ui_value "$ORIGINAL_ID")"
check "modified" "$OMCTEST_WORK/two" "$(ui_value "$MODIFIED_ID")"
omc_dialog_answer choose_folder ""
omc_run delta.choose.original
check "a canceled panel changes nothing" "$OMCTEST_WORK/one" "$(ui_value "$ORIGINAL_ID")"

section "dropping folders"
quoted="$OMCTEST_WORK/a \"b\" c"
/bin/mkdir -p "$quoted"
printf 1 > "$quoted/file"
omc_trigger "$MODIFIED_ID"
omc_drop "$quoted"
omc_run delta.folder.dropped
check "goes to the field it was dropped on" "$quoted" "$(ui_value "$MODIFIED_ID")"
omc_trigger "$ORIGINAL_ID"
omc_drop "$quoted/file"
omc_run delta.folder.dropped
check "a file stands for its folder" "$quoted" "$(ui_value "$ORIGINAL_ID")"
omc_trigger "$ORIGINAL_ID" "" '{"items":["some text"],"location":{"x":0,"y":0}}'
omc_run delta.folder.dropped
check_status "text is refused" 1
omc_trigger "$ORIGINAL_ID" "" '{"items":[],"location":{"x":0,"y":0}}'
omc_run delta.folder.dropped
check_status "an empty drop is refused" 1
omc_trigger "$ORIGINAL_ID" "" "{\"items\":[\"$OMCTEST_WORK/no\\tsuch\"],\"location\":{\"x\":0,\"y\":0}}"
omc_run delta.folder.dropped
check_status "a path that does not exist is refused" 1
check "and the field keeps its folder" "$quoted" "$(ui_value "$ORIGINAL_ID")"

section "the application menu"
pick() { omc_trigger "$1"; omc_run delta.app.pick; ui_value "$OPEN_IN_ID"; }
check "None" "None" "$(pick "$APP_NONE_ID")"
check "Default App" "Default App" "$(pick "$APP_DEFAULT_ID")"
check "Finder" "Finder" "$(pick "$APP_FINDER_ID")"
check "Excel" "Microsoft Excel" "$(pick "$APP_EXCEL_ID")"
check "Numbers" "Numbers" "$(pick "$APP_NUMBERS_ID")"
check "File Manager" "File Manager" "$(pick "$APP_FILE_MANAGER_ID")"
check "Calc is its command" "localc" "$(pick "$APP_CALC_ID")"

section "no writes to undeclared view ids"
check "no undeclared ids" "" "$(ui_unknown_writes)"

omctest_end
