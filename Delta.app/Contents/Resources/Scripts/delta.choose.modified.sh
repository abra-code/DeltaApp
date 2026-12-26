#!/bin/sh

source "$OMC_APP_BUNDLE_PATH/Contents/Resources/Scripts/lib.delta.sh"

if [ -n "$OMC_DLG_CHOOSE_FOLDER_PATH" ]; then
	set_value "$MODIFIED_ID" "$OMC_DLG_CHOOSE_FOLDER_PATH"
fi
