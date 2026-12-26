#!/bin/sh
# An item of the menu beside "Open in:" was chosen: its application goes into the field.

source "$OMC_APP_BUNDLE_PATH/Contents/Resources/Scripts/lib.delta.sh"

case "$OMC_ACTIONUI_TRIGGER_VIEW_ID" in
	"$APP_NONE_ID") set_value "$OPEN_IN_ID" "None" ;;
	"$APP_DEFAULT_ID") set_value "$OPEN_IN_ID" "Default App" ;;
	"$APP_FINDER_ID") set_value "$OPEN_IN_ID" "Finder" ;;
	"$APP_EXCEL_ID") set_value "$OPEN_IN_ID" "Microsoft Excel" ;;
	"$APP_NUMBERS_ID") set_value "$OPEN_IN_ID" "Numbers" ;;
	"$APP_FILE_MANAGER_ID") set_value "$OPEN_IN_ID" "File Manager" ;;
	"$APP_CALC_ID") set_value "$OPEN_IN_ID" "localc" ;; # LibreOffice Calc's command
esac
