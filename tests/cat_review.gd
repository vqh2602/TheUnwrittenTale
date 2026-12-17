extends SceneTree

const Trail = preload("res://systems/puzzle/cat_trail.gd")
const Progress = preload("res://systems/save/progress.gd")
const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
const Pointer = preload("res://tests/drag_pointer.gd")
var path := "/tmp/tale-cat-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://docs/screenshots/ch01_l009/%s.png" % label) == OK)

func pick(village: Node, index: int) -> void:
	var step: int = village.page.puzzle.cells.size()
	var mark: Vector2 = village.camera.unproject_position(village.trail.targets[step*Trail.COUNT+index])
	await Pointer.gesture(self,mark,mark)

func check_clues() -> void:
	var valid_routes := []
	for first in Trail.COUNT:
		for middle in Trail.COUNT:
			for last in Trail.COUNT:
				if not (Trail.FORWARD[0][first] and Trail.FORWARD[1][middle] and Trail.FORWARD[2][last]): continue
				if not Trail.FRAYED[2][last]: continue
				if Trail.FRAYED[0][first] != Trail.FRAYED[2][last]: continue
				if Trail.FRAYED[1][middle] == Trail.FRAYED[2][last]: continue
				valid_routes.append([first,middle,last])
	assert(valid_routes == [Trail.ROUTE])

func run() -> void:
	check_clues()
	var profile := Progress.new(path)
	for i in range(1,9): assert(profile.mark("ch01_l%03d" % i))
	var village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 8 and not village.trail.cat.visible)
	village.act()
	await shot("tracks")
	for view in [1,2,0]:
		village.set_view(view)
		if view: await shot("view%d" % view)
	for i in Trail.COUNT:
		await pick(village,0)
		assert(village.page.puzzle.cells.size() == i+1 and not village.busy)
	assert(village.page.puzzle.cells == [0,0,0])
	village.act()
	assert(not village.busy and not village.solved and not village.trail.cat.visible)
	assert(village.message.text.begins_with("Tuyến 1 → 1 → 1 chưa khớp"))
	await shot("check_route")
	for i in Trail.COUNT: village.undo()
	await pick(village,1)
	await shot("yarn")
	await pick(village,0)
	await shot("last_turn")
	await pick(village,2)
	assert(not village.busy and not village.trail.cat.visible and not Progress.new(path).completed.has("ch01_l009"))
	village.act()
	assert(village.busy)
	village.undo()
	assert(not village.busy and not village.trail.cat.visible and village.page.puzzle.cells == [1,0])
	await pick(village,2)
	village.act()
	while village.busy: await process_frame
	assert(village.solved and village.trail.cat.visible and Progress.new(path).completed.has("ch01_l009"))
	await shot("cat")
	await create_timer(1.8).timeout
	village.queue_free()
	await process_frame
	village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 9 and not village.solved)
	village.select_level(8)
	assert(not village.solved and not village.trail.cat.visible and village.page.puzzle.cells.is_empty())
	village.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS unique route from 27, repeated taps fail, delayed verdict, undo, save and replay")
	quit()
