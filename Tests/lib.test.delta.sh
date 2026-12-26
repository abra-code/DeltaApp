# Tests/lib.test.delta.sh - Delta's own test vocabulary, sourced after omctest.sh by every test.

if [ "${OMCTEST_API_VERSION:-0}" -lt 8 ]; then
    printf 'lib.test.delta: needs omctest API 8 or newer, found %s\n' "${OMCTEST_API_VERSION:-none}" >&2
    exit 1
fi

APP_SCRIPTS="$OMCTEST_APP/Contents/Resources/Scripts"
COMPARE="$APP_SCRIPTS/compare.folders.bash"
PREFS_DOMAIN="com.abracode.Delta"
TAB="$(printf '\t')"

# View ids come from the applet, never restated
eval "$(/usr/bin/sed -n 's/^\([A-Z][A-Z0-9_]*_ID\)=\([0-9][0-9]*\)$/\1=\2/p' "$APP_SCRIPTS/lib.delta.sh")"
for _name in ORIGINAL_ID MODIFIED_ID MODE_ID SIZE_DELTA_ID OPEN_IN_ID APP_NONE_ID APP_DEFAULT_ID \
             APP_FINDER_ID APP_EXCEL_ID APP_NUMBERS_ID APP_FILE_MANAGER_ID APP_CALC_ID; do
    eval "_value=\"\${$_name:-}\""
    if [ -z "$_value" ]; then
        printf 'lib.test.delta: %s was not found in lib.delta.sh\n' "$_name" >&2
        exit 1
    fi
done

# enabled, disabled or untouched: a handler that skipped the control must not pass for either
enabled_state() { # <view id>
    case "$(ui_enabled "$1")" in
        1) echo enabled ;;
        0) echo disabled ;;
        *) echo untouched ;;
    esac
}

pref() { # <key>
    "$OMC_OMC_SUPPORT_PATH/defaults" read "$PREFS_DOMAIN" "$1" 2>/dev/null
}

# The window as the user left it
fill_window() { # <original> <modified> <mode> <size delta> <open in>
    omc_control "$ORIGINAL_ID" "$1"
    omc_control "$MODIFIED_ID" "$2"
    omc_control "$MODE_ID" "$3"
    omc_control "$SIZE_DELTA_ID" "$4"
    omc_control "$OPEN_IN_ID" "$5"
}

# Two folders with one file of each kind of difference
make_folders() { # <folder to make them in>
    /bin/mkdir -p "$1/old/App/sub" "$1/new/App/sub"
    local old="$1/old/App" new="$1/new/App"
    printf 'same' > "$old/same.txt";        printf 'same' > "$new/same.txt"
    printf 'aaaa' > "$old/content.txt";     printf 'bbbb' > "$new/content.txt"
    printf '12345' > "$old/sub/grow.txt";   printf '123456789012345' > "$new/sub/grow.txt"
    printf '12345678' > "$old/shrink.txt";  printf '12345' > "$new/shrink.txt"
    printf 'gone' > "$old/removed.txt"
    printf 'new one' > "$new/added.txt"
    printf 'x' > "$old/.DS_Store"
}
