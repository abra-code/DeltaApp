#!/bin/sh
# Compares the two folders into the file chosen in the save panel, then opens the report.

source "$OMC_APP_BUNDLE_PATH/Contents/Resources/Scripts/lib.delta.sh"

report="$OMC_DLG_SAVE_AS_PATH"
if [ -z "$report" ]; then
	exit 0
fi

orig_dir="$(expand_home "$OMC_ACTIONUI_VIEW_1_VALUE")"
new_dir="$(expand_home "$OMC_ACTIONUI_VIEW_2_VALUE")"
mode="$OMC_ACTIONUI_VIEW_3_VALUE"
size_delta="$OMC_ACTIONUI_VIEW_4_VALUE"
open_in="$OMC_ACTIONUI_VIEW_5_VALUE"

"$defaults" write "$prefs_domain" orig_dir -string "$orig_dir"
"$defaults" write "$prefs_domain" new_dir -string "$new_dir"
"$defaults" write "$prefs_domain" mode -string "$mode"
"$defaults" write "$prefs_domain" delta -string "$size_delta"
"$defaults" write "$prefs_domain" app -string "$open_in"

report_mode="$mode"
if [ "$mode" = "delta" ]; then
	report_mode="${size_delta:-0}"
fi

# Made in a temporary file, so that a failed comparison leaves an earlier report as it was and a
# report saved inside a compared folder does not list itself
new_report="$(/usr/bin/mktemp "${TMPDIR:-/tmp}/delta-report.XXXXXX")"
if [ -z "$new_report" ]; then
	show_error "Delta Error" "A temporary file for the report could not be made."
	exit 1
fi
/bin/bash "$scripts_dir/compare.folders.bash" "$orig_dir" "$new_dir" "$report_mode" > "$new_report"
status=$?
if [ "$status" -eq 0 ] || [ "$status" -eq 3 ]; then
	/bin/cat "$new_report" > "$report"
	copy_status=$?
	if [ "$copy_status" -ne 0 ]; then
		status=1
	fi
fi
/bin/rm -f "$new_report"
if [ "$status" -eq 3 ]; then
	"$alert" --level caution --title "Incomplete Report" "Some files or folders could not be read. The report may be missing them or list them as different."
elif [ "$status" -ne 0 ]; then
	show_error "Delta Error" "The report could not be generated: $report"
	exit "$status"
fi

case "$open_in" in
	""|None)
		;;
	Finder|"File Manager")
		"$open_tool" -R "$report"
		;;
	"Default App")
		"$open_tool" "$report"
		;;
	*)
		"$open_tool" -a "$open_in" "$report"
		;;
esac
status=$?
if [ "$status" -ne 0 ]; then
	show_error "Delta Error" "The report was saved but could not be opened in \"$open_in\": $report"
	exit "$status"
fi
