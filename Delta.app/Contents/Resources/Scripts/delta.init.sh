#!/bin/sh
# Runs before the window is shown: puts back the choices of the last report.

source "$OMC_APP_BUNDLE_PATH/Contents/Resources/Scripts/lib.delta.sh"

read_pref() # <key>
{
	"$defaults" read "$prefs_domain" "$1" 2>/dev/null
}

set_value "$ORIGINAL_ID" "$(read_pref orig_dir)"
set_value "$MODIFIED_ID" "$(read_pref new_dir)"
set_value "$SIZE_DELTA_ID" "$(read_pref delta)"

# A Picker opens on its first option, so the default is set here
mode="$(read_pref mode)"
case "$mode" in
	all|different|missing|delta) ;;
	*) mode="different" ;;
esac
set_value "$MODE_ID" "$mode"
update_size_field "$mode"

open_in="$(read_pref app)"
set_value "$OPEN_IN_ID" "${open_in:-None}"
