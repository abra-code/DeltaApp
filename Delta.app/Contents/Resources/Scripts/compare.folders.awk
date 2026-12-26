# compare.folders.awk - joins the file lists of two folders, for compare.folders.bash.
#
# A list has one "<size><tab>./<relative path>" per line.
#
# step=pairs:  files are the new list and the original list. Prints the paths that are in both with
#              the same size, whose content has to be compared.
# step=report: files are the list of identical files (paths), the new list and the original list.
#              Prints the report's rows, each after a sort key and a tab.

# Splits a list's line into size and path; the path is everything after the first tab
function parse(    tab) {
	tab = index($0, "\t")
	size = substr($0, 1, tab - 1)
	path = substr($0, tab + 3)
}

# <group> sorts the original folder's files before the added ones. "/" becomes the lowest character
# in the key, so that a folder's files stay together.
function row(group, orig_size, new_size, delta, identical,    key, name) {
	key = path
	gsub(/\//, "\001", key)
	gsub(/\t/, " ", key)
	name = path
	gsub(/\t/, " ", name)
	printf "%s%s\t%s\t%s\t%s\t%.0f", group, key, name, orig_size, new_size, delta
	if (mode == "all") {
		printf "\t%s", identical
	}
	printf "\n"
}

# FNR == 1 would miss an empty file, so the files are told apart by name
BEGIN {
	if (step == "pairs") {
		new_list = ARGV[1]
	} else {
		identical_list = ARGV[1]
		new_list = ARGV[2]
	}
}

step == "report" && FILENAME == identical_list {
	is_identical[$0] = 1
	next
}

FILENAME == new_list {
	parse()
	new_sizes[path] = size
	next
}

{
	parse()
	if (step == "pairs") {
		if ((path in new_sizes) && new_sizes[path] == size) {
			print path
		}
		next
	}

	if (!(path in new_sizes)) {
		row(1, size, "MISSING", 0 - size, "false")
		next
	}
	new_size = new_sizes[path]
	delete new_sizes[path]
	delta = new_size - size
	if (mode == "missing") {
		next
	}
	if (mode == "delta" && delta <= threshold + 0 && 0 - delta <= threshold + 0) {
		next
	}
	if (mode == "different" && (path in is_identical)) {
		next
	}
	row(1, size, new_size, delta, (path in is_identical) ? "true" : "false")
}

END {
	if (step == "report") {
		for (path in new_sizes) {
			row(2, "MISSING", new_sizes[path], new_sizes[path], "false")
		}
	}
}
