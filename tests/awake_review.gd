extends SceneTree

const Progress = preload("res://systems/save/progress.gd")
const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
const Puzzle = preload("res://systems/puzzle/memory.gd")
const House = preload("res://systems/puzzle/house_logic.gd")
const Pointer = preload("res://tests/drag_pointer.gd")
var path := "/tmp/tale-awake-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://docs/screenshots/ch01_l010/%s.png" % label) == OK)

func pick(village: Node, index: int) -> void:
	var point: Vector2 = village.page.get_global_transform()*village.page.slots[index].get_center()
	await Pointer.gesture(self,point,point)

func verify_clues() -> void:
	var matches: Array = []
	var count := 0
	var accepted: Array = []
	var puzzle := Puzzle.new()
	for pot in House.POT_GLYPHS.size():
		for a in 4:
			for b in 4:
				for c in 4:
					for d in 4:
						var sequence := [a,b,c,d]
						if not [0,1,2,3].all(func(lamp): return lamp in sequence): continue
						count += 1
						puzzle.start(Puzzle.Kind.HOUSE)
						puzzle.choose(pot)
						for lamp in sequence: puzzle.choose(lamp+3)
						if puzzle.solved(): accepted.append(puzzle.cells.duplicate())
						if House.POT_GLYPHS[pot] != House.COLLAR_GLYPH or House.POT_NOTCHED[pot] != House.COLLAR_NOTCHED: continue
						if d != House.COLLAR_GLYPH: continue
						if House.SHADOWS[pot].all(func(pair): return sequence.find(pair[0])+1 == sequence.find(pair[1])):
							matches.append([pot]+sequence)
	assert(count == 72 and matches == [House.SOLUTION] and accepted == matches)

func run() -> void:
	verify_clues()
	var profile := Progress.new(path)
	for i in range(1,10): assert(profile.mark("ch01_l%03d" % i))
	var village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 9 and not village.awake.glow.visible)
	for view in [1,2,0]:
		village.set_view(view)
		if view: await shot("view%d" % view)
	await shot("house")
	village.act()
	await pick(village,2)
	await shot("clues")
	await pick(village,0)
	for i in 10:
		await pick(village,5)
		await pick(village,7)
	assert(village.page.puzzle.cells == [0,2] and not village.busy)
	for index in [6,4,3]: await pick(village,index)
	await pick(village,7)
	assert(village.page.house_feedback and not village.awake.glow.visible)
	await pick(village,2)
	assert(not village.busy and not Progress.new(path).completed.has("ch01_l010"))
	await shot("puzzle")
	await pick(village,7)
	assert(village.busy)
	village.undo()
	assert(not village.busy and not village.awake.glow.visible and village.page.puzzle.cells[0] == 0)
	await pick(village,2)
	await pick(village,7)
	while village.busy: await process_frame
	assert(village.solved and village.awake.glow.visible and Progress.new(path).completed.has("ch01_l010"))
	await shot("awake")
	await create_timer(1.8).timeout
	village.queue_free()
	await process_frame
	village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 9 and village.solved and village.awake.glow.visible)
	village.select_level(9)
	assert(not village.solved and not village.awake.glow.visible)
	village.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS one of 72, repeated taps fail, wrong pot fails, explicit submit, undo, save and replay")
	quit()
