#!/bin/sh
# A folder was dropped on one of the two folder fields.

source "$OMC_APP_BUNDLE_PATH/Contents/Resources/Scripts/lib.delta.sh"

case "$OMC_ACTIONUI_TRIGGER_VIEW_ID" in
	"$ORIGINAL_ID"|"$MODIFIED_ID") ;;
	*) exit 1 ;;
esac

# The context is {"items":["/path", ...],"location":{...}}. The character after the bracket tells
# an item from an empty array.
items="$(printf '%s' "$OMC_ACTIONUI_TRIGGER_CONTEXT" | \
	LC_ALL=C /usr/bin/sed -e 's/^.*"items"[^[]*\[//' -e 's/^[[:space:]]*//')"
path=""
case "$items" in
	'"'*)
		# The first string, up to a quote that no backslash escapes, then its JSON escapes undone
		path="$(printf '%s' "$items" | LC_ALL=C /usr/bin/sed -E \
			-e 's/^"(([^"\\]|\\.)*)".*$/\1/' -e 's/\\(["\\/])/\1/g')"
		;;
esac

# Dropped text arrives here too, and is not a path
case "$path" in
	/*) ;;
	*) exit 1 ;;
esac

# A name with a JSON escape not undone above, such as a tab: its parent would be the wrong folder
if [ ! -e "$path" ]; then
	exit 1
fi

# A file stands for the folder it is in
if [ ! -d "$path" ]; then
	path="$(/usr/bin/dirname "$path")"
fi
set_value "$OMC_ACTIONUI_TRIGGER_VIEW_ID" "$path"
