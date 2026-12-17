extends RefCounted

enum Kind { PORTRAIT, LANTERNS, SEALS, POCKETS, SHADOWS, WATER, FLOWERS, ROOF, CAT, HOUSE }
const House = preload("res://systems/puzzle/house_logic.gd")
const Trail = preload("res://systems/puzzle/cat_trail.gd")
const Roof = preload("res://systems/puzzle/roof_patches.gd")
const FlowerGrid = preload("res://systems/puzzle/flower_grid.gd")
const INITIAL := [[4,0,5,1,3,2], [0,0,1,1,1,0], [], [-1,-1,-1], [2,0,1,1,0,1], [0,0]]
const SEALS := ["Sao","Chuông","Lá","Trăng"]
const ORDER := [2,1,3,0]
const WATER_ACTIONS := ["Múc đầy bình 3","Múc đầy bình 5","Đổ bỏ bình 3","Đổ bỏ bình 5","Rót 3 → 5","Rót 5 → 3"]
const GARDEN_SOLUTION := [0,1,2,0,0,0]
const POCKET_OWNERS := [2,1,0]
var kind: int
var cells: Array
var selected := -1
var history: Array[Array] = []

func start(index: int) -> void:
	kind = index
	match kind:
		Kind.FLOWERS: cells = FlowerGrid.initial()
		Kind.ROOF: cells = Roof.START.duplicate()
		Kind.CAT: cells = []
		Kind.HOUSE: cells = [-1]
		_: cells = INITIAL[kind].duplicate()
	selected = -1
	history.clear()

func solved() -> bool:
	match kind:
		Kind.PORTRAIT: return cells == [0,1,2,3,4,5]
		Kind.LANTERNS: return not cells.has(0)
		Kind.SEALS: return cells == ORDER
		Kind.POCKETS: return cells == POCKET_OWNERS
		Kind.SHADOWS: return cells == GARDEN_SOLUTION
		Kind.WATER: return cells[1] == 4
		Kind.FLOWERS: return FlowerGrid.matches(cells)
		Kind.ROOF: return cells == Roof.DONE
		Kind.CAT: return cells == Trail.ROUTE
		Kind.HOUSE: return cells == House.SOLUTION
	return false

func choose(i: int) -> void:
	if kind == Kind.HOUSE:
		choose_house(i)
		return
	if kind == Kind.CAT:
		if cells.size() < Trail.COUNT and i >= 0 and i < Trail.COUNT:
			history.append(cells.duplicate())
			cells.append(i)
		return
	if kind == Kind.ROOF:
		patch_roof(i)
		return
	if i < 0 or i >= (4 if kind == Kind.SEALS else 6) or solved(): return
	if kind == Kind.WATER:
		var next := water_move(Vector2i(cells[0],cells[1]),i)
		if next != Vector2i(cells[0],cells[1]):
			history.append(cells.duplicate())
			cells = [next.x,next.y]
		return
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

func choose_house(index: int) -> void:
	if index < 0 or index >= 7: return
	if index < 3:
		if cells[0] == index: return
		history.append(cells.duplicate())
		cells[0] = index
	elif cells[0] >= 0 and cells.size() < 5 and index-3 not in cells.slice(1):
		history.append(cells.duplicate())
		cells.append(index-3)

func patch_roof(index: int) -> void:
	if index < 0 or index > 8 or solved(): return
	if index < 3:
		if not cells[index]: selected = index if selected != index else -1
	elif index < 6:
		if selected != index-3 or cells[selected] or cells[selected+3]: return
		history.append(cells.duplicate())
		cells[selected] = 1
		selected = -1
	else:
		var patch := index-6
		if cells[patch]: return
		history.append(cells.duplicate())
		cells[patch+3] ^= 1

func sow(index: int, mark_empty: bool) -> void:
	if kind != Kind.FLOWERS or index < 0 or index >= FlowerGrid.COUNT or solved(): return
	var choice := FlowerGrid.EMPTY if mark_empty else FlowerGrid.SEEDED
	history.append(cells.duplicate())
	cells[index] = FlowerGrid.UNKNOWN if cells[index] == choice else choice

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

static func water_move(amount: Vector2i, action: int) -> Vector2i:
	match action:
		0: return Vector2i(3,amount.y)
		1: return Vector2i(amount.x,5)
		2: return Vector2i(0,amount.y)
		3: return Vector2i(amount.x,0)
		4:
			var pour := mini(amount.x,5-amount.y)
			return amount+Vector2i(-pour,pour)
		5:
			var pour := mini(amount.y,3-amount.x)
			return amount+Vector2i(pour,-pour)
	return amount

func water_hint() -> int:
	# Search the at most 24 water states, remembering the first move on each route.
	var start := Vector2i(cells[0],cells[1])
	var visited := {start:-1}
	var queue: Array[Vector2i] = [start]
	var head := 0
	while head < queue.size():
		var current := queue[head]
		head += 1
		if current.y == 4: return visited[current]
		for i in WATER_ACTIONS.size():
			var next := water_move(current,i)
			if visited.has(next): continue
			visited[next] = i if current == start else visited[current]
			queue.append(next)
	return -1
