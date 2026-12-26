#!/bin/sh
# lib.delta.sh - tools, view ids and helpers shared by Delta's handlers.
#
# The engine runs .sh handlers with bash in POSIX mode (3.2 on macOS): validate with "sh -n".

dialog="$OMC_OMC_SUPPORT_PATH/omc_dialog_control"
next_command="$OMC_OMC_SUPPORT_PATH/omc_next_command"
alert="$OMC_OMC_SUPPORT_PATH/alert"
defaults="$OMC_OMC_SUPPORT_PATH/defaults"
open_tool="$OMC_OMC_SUPPORT_PATH/open"

window_uuid="$OMC_ACTIONUI_WINDOW_UUID"
scripts_dir="$OMC_APP_BUNDLE_PATH/Contents/Resources/Scripts"
prefs_domain="com.abracode.Delta"

# View ids in Delta.json. 1 to 5 are the tags the controls had in the nib.
ORIGINAL_ID=1
MODIFIED_ID=2
MODE_ID=3
SIZE_DELTA_ID=4
OPEN_IN_ID=5
APP_NONE_ID=51
APP_DEFAULT_ID=52
APP_FINDER_ID=53
APP_EXCEL_ID=54
APP_NUMBERS_ID=55
APP_FILE_MANAGER_ID=56
APP_CALC_ID=57

set_value() # <view id> <value>
{
	"$dialog" "$window_uuid" "$1" "$2"
}

# The size field applies to the "delta" mode only
update_size_field() # <mode>
{
	if [ "$1" = "delta" ]; then
		"$dialog" "$window_uuid" "$SIZE_DELTA_ID" omc_enable
	else
		"$dialog" "$window_uuid" "$SIZE_DELTA_ID" omc_disable
	fi
}

show_error() # <title> <message>
{
	"$alert" --level stop --title "$1" "$2"
}

# A folder as typed: a leading ~ is the home folder
expand_home() # <path>
{
	case "$1" in
		"~") printf '%s' "$HOME" ;;
		"~/"*) printf '%s/%s' "$HOME" "${1#\~/}" ;;
		*) printf '%s' "$1" ;;
	esac
}
