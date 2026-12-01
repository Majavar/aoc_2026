jq -Rrs '
	"Part 1: " +
	(
		gsub("^\n+|\n$"; "") |
		split("\n") |
		map(tonumber) |
		group_by(.) |
		map([(.[0]), (.|length)]) |
		sort_by(.[1]) |
		reverse |
		reduce .[:3][] as $item (1; . * ($item[0])) |
		tostring
	)
' ${1:-example}

jq -Rrs '
	"Part 2: " +
	(
		gsub("^\n+|\n$"; "") |
		split("\n") |
		map(tonumber) |
		group_by(.) |
		map([(.[0]), (.|length)]) |
		sort_by(.[1]) |
		reduce .[:3][] as $item (1; . * ($item[0])) |
		tostring
	)
' ${1:-example}

