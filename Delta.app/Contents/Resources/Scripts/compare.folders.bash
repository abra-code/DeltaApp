#!/bin/bash
# compare.folders.bash - compares the files of two folders and prints a report in TSV format.
#
# It lists both folders with one find each, joins the lists (compare.folders.awk) and compares the
# content only of files of the same size, in parallel (compare.contents.bash). It uses only
# tools that macOS and Linux have.

show_help()
{
	/bin/cat <<'HELP'
Usage: compare.folders.bash <original folder> <modified folder> [<mode>]

mode is one of:
    all        every file (the default; "full" means the same)
    different  only files that differ, and added or removed ones
    missing    only added or removed files
    <number>   only files whose size differs by more than this many bytes, and added or removed ones

The report goes to stdout as tab separated values. A file that is only in one folder has MISSING
as its size in the other. .DS_Store files are left out.

Exit status: 0 done, 1 error, 3 done but some files or folders could not be read.
HELP
}

orig_dir="$1"
new_dir="$2"
mode="${3:-all}"

if [ -z "$orig_dir" ] || [ -z "$new_dir" ] || [ "$orig_dir" = "-h" ] || [ "$orig_dir" = "--help" ]; then
	show_help
	exit 0
fi

threshold=""
case "$mode" in
	full) mode="all" ;;
	all|different|missing) ;;
	*[!0-9]*)
		printf 'Error: unknown mode: %s\n' "$mode" >&2
		exit 1
		;;
	*) threshold="$mode"; mode="delta" ;;
esac

for dir in "$orig_dir" "$new_dir"; do
	if [ ! -d "$dir" ]; then
		printf 'Error: specified folder does not exist: %s\n' "$dir" >&2
		exit 1
	fi
done

orig_dir="$(CDPATH= cd -- "$orig_dir" && pwd)"
new_dir="$(CDPATH= cd -- "$new_dir" && pwd)"
if [ -z "$orig_dir" ] || [ -z "$new_dir" ]; then
	printf 'Error: a folder could not be entered\n' >&2
	exit 1
fi

script_dir="$(CDPATH= cd -- "$(/usr/bin/dirname "$0")" && pwd)"
work_dir="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/delta.XXXXXX")"
if [ -z "$work_dir" ]; then
	printf 'Error: a temporary folder could not be made\n' >&2
	exit 1
fi
trap '/bin/rm -rf "$work_dir"' EXIT

# File names are bytes to every tool below, whatever their encoding
export LC_ALL=C

# The column titles are the last parts of the two paths that differ
orig_name="$(/usr/bin/basename "$orig_dir")"
new_name="$(/usr/bin/basename "$new_dir")"
orig_parent="$(/usr/bin/dirname "$orig_dir")"
new_parent="$(/usr/bin/dirname "$new_dir")"
while [ "$orig_name" = "$new_name" ] && [ "$orig_parent" != "$new_parent" ]; do
	orig_name="$(/usr/bin/basename "$orig_parent")"
	new_name="$(/usr/bin/basename "$new_parent")"
	orig_parent="$(/usr/bin/dirname "$orig_parent")"
	new_parent="$(/usr/bin/dirname "$new_parent")"
done
# As in the rows: a tab would add a column
orig_name="${orig_name//$'\t'/ }"
new_name="${new_name//$'\t'/ }"

# Prints "<size><tab>./<relative path>" for every file in a folder
list_files() # <folder>
{
	CDPATH= cd -- "$1" || return 1
	case "$OSTYPE" in
		darwin*) /usr/bin/find . -type f ! -name .DS_Store -exec /usr/bin/stat -f '%z%t%N' {} + ;;
		*) /usr/bin/find . -type f ! -name .DS_Store -printf '%s\t%p\n' ;;
	esac
}

incomplete=0
( list_files "$orig_dir" ) > "$work_dir/orig"
status=$?
if [ "$status" -ne 0 ]; then
	incomplete=1
fi
( list_files "$new_dir" ) > "$work_dir/new"
status=$?
if [ "$status" -ne 0 ]; then
	incomplete=1
fi

: > "$work_dir/identical"
if [ "$mode" = "all" ] || [ "$mode" = "different" ]; then
	/usr/bin/awk -v step=pairs -f "$script_dir/compare.folders.awk" "$work_dir/new" "$work_dir/orig" > "$work_dir/pairs"
	status=$?
	if [ "$status" -ne 0 ]; then
		printf 'Error: the file lists could not be compared\n' >&2
		exit 1
	fi
	jobs="$(/usr/bin/getconf _NPROCESSORS_ONLN 2>/dev/null)"
	case "$jobs" in
		''|*[!0-9]*) jobs=4 ;;
	esac
	/bin/mkdir "$work_dir/results"
	# Batches of files, so that a few shells do the work, not one for each file
	/usr/bin/tr '\n' '\0' < "$work_dir/pairs" | \
		/usr/bin/xargs -0 -n 100 -P "$jobs" /bin/bash "$script_dir/compare.contents.bash" "$orig_dir" "$new_dir" "$work_dir/results"
	xargs_status="${PIPESTATUS[1]}"
	if [ "$xargs_status" -ne 0 ]; then
		incomplete=1
	fi
	/usr/bin/find "$work_dir/results" -type f -exec /bin/cat {} + > "$work_dir/identical"
	status=$?
	if [ "$status" -ne 0 ]; then
		printf 'Error: the results could not be collected\n' >&2
		exit 1
	fi
fi

/usr/bin/awk -v step=report -v mode="$mode" -v threshold="$threshold" -f "$script_dir/compare.folders.awk" \
	"$work_dir/identical" "$work_dir/new" "$work_dir/orig" > "$work_dir/rows"
status=$?
if [ "$status" -ne 0 ]; then
	printf 'Error: the report could not be made\n' >&2
	exit 1
fi

# The rows carry a sort key in front: the files of the original folder, then the added ones, each
# in path order with a folder's files together
/usr/bin/sort "$work_dir/rows" > "$work_dir/sorted"
status=$?
if [ "$status" -ne 0 ]; then
	printf 'Error: the report could not be sorted\n' >&2
	exit 1
fi

if [ "$mode" = "all" ]; then
	printf 'File Path\t%s\t%s\tDelta\tIdentical?\n' "$orig_name" "$new_name" && \
		/usr/bin/cut -f 2- "$work_dir/sorted"
else
	printf 'File Path\t%s\t%s\tDelta\n' "$orig_name" "$new_name" && \
		/usr/bin/cut -f 2- "$work_dir/sorted"
fi
status=$?
if [ "$status" -ne 0 ]; then
	printf 'Error: the report could not be written\n' >&2
	exit 1
fi

if [ "$incomplete" -ne 0 ]; then
	exit 3
fi
exit 0
