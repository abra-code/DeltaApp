#!/bin/bash
# compare.contents.bash <original folder> <modified folder> <results folder> <relative path>...
#
# Compares the content of files that are in both folders and writes the paths of the identical ones
# to a file of its own in the results folder. Exit status 1 when a file could not be read or the
# results could not be written.
# compare.folders.bash runs several of these at once.

orig_dir="$1"
new_dir="$2"
results="$3/$$"
shift 3

unreadable=0
for file in "$@"; do
	/usr/bin/cmp -s "$orig_dir/$file" "$new_dir/$file"
	status=$?
	if [ "$status" -eq 0 ]; then
		printf '%s\n' "$file" || unreadable=1
	elif [ "$status" -gt 1 ]; then
		unreadable=1
	fi
done >> "$results" || unreadable=1 # appends: in a long run a process id can come back
exit "$unreadable"
