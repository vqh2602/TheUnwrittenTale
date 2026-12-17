extends SceneTree

const Puzzle = preload("res://systems/puzzle/memory.gd")

func _initialize() -> void:
	var count := check_portraits([], [0,1,2,3,4,5])
	assert(count == 720)
	print("PASS 720 portrait solutions")
	var puzzle := Puzzle.new()
	var solutions := []
	# Toggling twice cancels. Only the parity of each lamp's presses matters.
	for mask in 64:
		puzzle.start(Puzzle.Kind.LANTERNS)
		var presses := []
		for i in 6:
			if mask & (1 << i): presses.append(i)
		for i in presses: puzzle.choose(i)
		if puzzle.solved() and puzzle.history.size() == presses.size():
			solutions.append(presses)
	assert(solutions == [[1,3,4]])
	for mask in 64:
		puzzle.start(Puzzle.Kind.LANTERNS)
		for i in 6:
			puzzle.cells[i] = (mask >> i) & 1
		var before := puzzle.cells.duplicate()
		var hint := puzzle.lantern_moves()
		assert(puzzle.cells == before)
		for step in hint:
			puzzle.choose(int(step)-1)
		assert(puzzle.solved())
	var codes := []
	for a in 4:
		for b in 4:
			for c in 4:
				for d in 4:
					var code := [a,b,c,d]
					if code.has(0) and code.has(1) and code.has(2) and code.has(3):
						var leaf := code.find(2)
						var bell := code.find(1)
						var moon := code.find(3)
						var star := code.find(0)
						if leaf+1 == bell and bell < moon and moon < star:
							codes.append(code)
	assert(codes == [Puzzle.ORDER])
	for kind in 3:
		puzzle.start(kind)
		var original := puzzle.cells.duplicate()
		for i in [0,1,2,3,1,2]: puzzle.choose(i)
		while not puzzle.history.is_empty(): puzzle.undo()
		assert(original == puzzle.cells)
	print("PASS 64 lamp subsets and 64 hint states, 24 seal permutations, full undo")
	quit()

func check_portraits(prefix: Array, remaining: Array) -> int:
	if remaining.is_empty():
		var puzzle := Puzzle.new()
		puzzle.start(Puzzle.Kind.PORTRAIT)
		puzzle.cells = prefix.duplicate()
		var steps := puzzle.portrait_moves()
		assert(puzzle.cells == prefix and steps.size() <= 5)
		for pair in steps:
			for slot in pair.split("–"):
				puzzle.choose(int(slot)-1)
		assert(puzzle.solved())
		return 1
	var count := 0
	for tile in remaining:
		var rest := remaining.duplicate()
		rest.erase(tile)
		count += check_portraits(prefix+[tile],rest)
	return count
