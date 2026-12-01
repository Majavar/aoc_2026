jq -Rrs '
	[
		["Part 1: ", "Part 2: "],
		(
			gsub("^\n+|\n$"; "") |
			split("\n") |
			map(tonumber) |
			group_by(.) |
			map([(.[0]), (.|length)]) |
			sort_by(.[1]) |
			[
				reduce .[-3:][] as $item (1; . * ($item[0])),
				reduce .[:3][] as $item (1; . * ($item[0]))
			] |
			map(tostring)
		)
	] |
	transpose |
	map(add) |
	.[]
' ${1:-example}
