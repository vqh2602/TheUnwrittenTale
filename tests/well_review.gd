extends SceneTree

const Progress = preload("res://systems/save/progress.gd")
const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
const Pointer = preload("res://tests/drag_pointer.gd")
const Puzzle = preload("res://systems/puzzle/memory.gd")
var path := "/tmp/tale-well-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://docs/screenshots/ch01_l006/%s.png" % name) == OK)
	print(name," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func operate(village: Node, source: int, target: int) -> void:
	var transform: Transform2D = village.page.get_global_transform()
	await Pointer.gesture(self,transform*village.page.slots[source].get_center(),
		transform*village.page.slots[target].get_center())

func check_hints() -> void:
	var puzzle := Puzzle.new()
	for small in 4:
		for large in 6:
			puzzle.start(Puzzle.Kind.WATER)
			puzzle.cells = [small,large]
			for step in 24:
				if puzzle.solved(): break
				var hint := puzzle.water_hint()
				assert(hint >= 0)
				var before := puzzle.cells.duplicate()
				puzzle.choose(hint)
				assert(puzzle.cells != before)
			assert(puzzle.solved())

func run() -> void:
	check_hints()
	var progress := Progress.new(path)
	for i in range(1,6): assert(progress.mark("ch01_l%03d" % i))
	var village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 5 and not village.solved)
	await create_timer(.85).timeout
	await shot("well")
	for view in [1,2,0]:
		village.set_view(view)
		await create_timer(.55).timeout
		if view: await shot("view%d" % view)
	village.act()
	await create_timer(1.2).timeout
	await operate(village,1,0)
	assert(village.page.puzzle.history.is_empty())
	await shot("empty")
	await operate(village,2,2)
	await shot("choose_jug")
	await operate(village,1,1)
	assert(village.page.puzzle.cells == [0,5])
	for pair in [[1,0],[0,3],[1,0],[2,1]]:
		await operate(village,pair[0],pair[1])
		await create_timer(.7).timeout
	await shot("measure")
	await operate(village,1,0)
	assert(village.busy and not Progress.new(path).completed.has("ch01_l006"))
	await create_timer(1.12).timeout
	village.undo()
	assert(village.page.puzzle.cells == [2,5] and not village.well.seeds.visible)
	assert(is_equal_approx(village.well.water.position.y,village.well.CENTER.y+village.well.LOW))
	await operate(village,1,0)
	while village.busy: await process_frame
	assert(village.solved and village.well.seeds.visible)
	assert(Progress.new(path).completed.has("ch01_l006"))
	await shot("reward")
	await create_timer(2.0).timeout
	village.queue_free()
	await process_frame
	village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 6 and not village.solved)
	village.select_level(5)
	assert(not village.solved and village.page.puzzle.cells == [0,0])
	village.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS 24 hint states, no-op pour, undo during rise, reward, save and replay")
	quit()
