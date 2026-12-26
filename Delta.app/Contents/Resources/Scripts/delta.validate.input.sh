#!/bin/sh
# Generate Report was clicked: checks the input, then runs delta.generate.report, which asks where
# to save the report.

source "$OMC_APP_BUNDLE_PATH/Contents/Resources/Scripts/lib.delta.sh"

check_folder() # <path> <"original" or "modified">
{
	# "/" was the empty value of the path controls Delta had before, and is still refused
	if [ -z "$1" ] || [ "$1" = "/" ]; then
		show_error "Incorrect Input" "Please specify the \"$2\" folder: drag a folder to its field or choose one."
		exit 1
	fi
	if [ ! -e "$1" ]; then
		show_error "Incorrect Input" "Specified \"$2\" folder does not exist: $1"
		exit 1
	fi
	if [ ! -d "$1" ]; then
		show_error "Incorrect Input" "Specified \"$2\" item is not a folder: $1"
		exit 1
	fi
}

check_folder "$(expand_home "$OMC_ACTIONUI_VIEW_1_VALUE")" "original"
check_folder "$(expand_home "$OMC_ACTIONUI_VIEW_2_VALUE")" "modified"

if [ "$OMC_ACTIONUI_VIEW_3_VALUE" = "delta" ]; then
	case "$OMC_ACTIONUI_VIEW_4_VALUE" in
		*[!0-9]*)
			show_error "Incorrect Input" "The size delta must be a whole number of bytes: $OMC_ACTIONUI_VIEW_4_VALUE"
			exit 1
			;;
	esac
fi

"$next_command" "$OMC_CURRENT_COMMAND_GUID" "delta.generate.report"
