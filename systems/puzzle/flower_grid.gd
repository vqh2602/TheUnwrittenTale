extends RefCounted

const WIDTH := 7
const HEIGHT := 6
const COUNT := WIDTH*HEIGHT
const PATTERN := ["0010100","1010101","1000001","0011100","0111110","0001000"]
const UNKNOWN := 0
const SEEDED := 1
const EMPTY := 2

static func target(index: int) -> int:
	return SEEDED if PATTERN[index/WIDTH][index%WIDTH] == "1" else EMPTY

static func initial() -> Array:
	var cells := []
	cells.resize(COUNT)
	cells.fill(UNKNOWN)
	return cells

static func clues(row: bool, index: int) -> Array[int]:
	var runs: Array[int] = []
	var count := 0
	for i in (WIDTH if row else HEIGHT):
		var cell := index*WIDTH+i if row else i*WIDTH+index
		if target(cell) == SEEDED:
			count += 1
		elif count:
			runs.append(count)
			count = 0
	if count: runs.append(count)
	return runs

static func matches(cells: Array) -> bool:
	for i in COUNT:
		if (cells[i] == SEEDED) != (target(i) == SEEDED): return false
	return true

static func hint_cell(cells: Array) -> int:
	# Remove contradictory seeds first, then restore missing plants.
	for i in COUNT:
		if cells[i] == SEEDED and target(i) == EMPTY: return i
	for i in COUNT:
		if cells[i] != SEEDED and target(i) == SEEDED: return i
	return -1
