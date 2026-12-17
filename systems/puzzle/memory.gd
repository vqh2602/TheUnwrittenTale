extends RefCounted

enum Kind { PORTRAIT, LANTERNS, SEALS, POCKETS, SHADOWS }
const INITIAL := [[4,0,5,1,3,2], [0,0,1,1,1,0], [], [-1,-1,-1], [2,0,1,1,0,1]]
const SEALS := ["Sao","Chuông","Lá","Trăng"]
const ORDER := [2,1,3,0]
const GARDEN_SOLUTION := [0,1,2,0,0,0]
const POCKET_OWNERS := [2,1,0]
var kind: int
var cells: Array
var selected := -1
var history: Array[Array] = []

func start(index: int) -> void:
	kind = index
	cells = INITIAL[kind].duplicate()
	selected = -1
	history.clear()

func solved() -> bool:
	match kind:
		Kind.PORTRAIT: return cells == [0,1,2,3,4,5]
		Kind.LANTERNS: return not cells.has(0)
		Kind.SEALS: return cells == ORDER
		Kind.POCKETS: return cells == POCKET_OWNERS
		Kind.SHADOWS: return cells == GARDEN_SOLUTION
	return false

func choose(i: int) -> void:
	if i < 0 or i >= (4 if kind == Kind.SEALS else 6) or solved(): return
	if kind == Kind.SHADOWS:
		if i >= 3:
			history.append(cells.duplicate())
			cells[cells[i-3]+3] ^= 1
		elif selected == i:
			selected = -1
		elif selected < 0:
			selected = i
		else:
			history.append(cells.duplicate())
			var old: int = cells[i]
			cells[i] = cells[selected]
			cells[selected] = old
			selected = -1
		return
	if kind == Kind.POCKETS:
		if i < 3:
			selected = -1 if selected == i else i
		elif selected >= 0:
			var owner := i-3
			if cells[selected] == owner:
				selected = -1
				return
			history.append(cells.duplicate())
			var occupied := cells.find(owner)
			if occupied >= 0: cells[occupied] = -1
			cells[selected] = owner
			selected = -1
		return
	if kind == Kind.PORTRAIT:
		if selected == i:
			selected = -1
			return
		if selected < 0:
			selected = i
			return
	history.append(cells.duplicate())
	match kind:
		Kind.PORTRAIT:
			var old: int = cells[i]
			cells[i] = cells[selected]
			cells[selected] = old
			selected = -1
		Kind.LANTERNS:
			for j in range(maxi(0,i-1),mini(6,i+2)):
				cells[j] = 1-cells[j]
		Kind.SEALS:
			if i in cells: cells.erase(i)
			else: cells.append(i)

func undo() -> void:
	if selected >= 0: selected = -1
	elif not history.is_empty(): cells = history.pop_back()

# Place the next missing tile without disturbing any already restored ones.
func portrait_moves() -> PackedStringArray:
	var steps := PackedStringArray()
	var remaining := cells.duplicate()
	for i in remaining.size():
		if remaining[i] == i: continue
		var j := remaining.find(i)
		steps.append("%d–%d" % [i+1,j+1])
		remaining[j] = remaining[i]
		remaining[i] = i
	return steps

func lantern_moves() -> PackedStringArray:
	# Try both possibilities for the first lamp, then satisfy each preceding
	# lamp with the only remaining press that can affect it.
	for first in [0,1]:
		var presses: Array[int] = [first]
		for i in range(5):
			var left := 0 if i == 0 else presses[i-1]
			presses.append((1-int(cells[i])) ^ left ^ presses[i])
		if (int(cells[5]) ^ presses[4] ^ presses[5]) != 1:
			continue
		var result := PackedStringArray()
		for i in presses.size():
			if presses[i]: result.append(str(i+1))
		return result
	return []

func seal_moves() -> String:
	var prefix := 0
	while prefix < cells.size() and cells[prefix] == ORDER[prefix]:
		prefix += 1
	var remove := PackedStringArray()
	var add := PackedStringArray()
	for i in range(prefix,cells.size()): remove.append(SEALS[cells[i]])
	for i in range(prefix,ORDER.size()): add.append(SEALS[ORDER[i]])
	var placement := "Chạm lần lượt %s." % ", ".join(add)
	if remove.is_empty(): return placement
	return "Rút %s. %s" % [", ".join(remove),placement]
