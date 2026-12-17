extends SceneTree

const Pointer = preload("res://tests/drag_pointer.gd")
const Progress = preload("res://systems/save/progress.gd")
const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
var file := "/tmp/garden-review-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://docs/screenshots/ch01_l005/%s.png" % label) == OK)

func run() -> void:
	var profile := Progress.new(file)
	for i in range(1,5): assert(profile.mark("ch01_l%03d" % i))
	var village = Village.instantiate()
	village.save_path = file
	root.add_child(village)
	assert(village.level == 4)
	await create_timer(.8).timeout
	await shot("garden")
	for view in [1,2]:
		village.set_view(view)
		await create_timer(.63).timeout
		await shot("view%d" % view)
	village.act()
	await create_timer(1.6).timeout
	await shot("puzzle")
	await create_timer(1.45).timeout
	for pair in [[0,1],[1,2],[3,3],[5,5]]:
		var transform: Transform2D = village.page.get_global_transform()
		await Pointer.gesture(self,transform*village.page.slots[pair[0]].get_center(),
			transform*village.page.slots[pair[1]].get_center())
		await create_timer(.33).timeout
	assert(village.busy and not Progress.new(file).completed.has("ch01_l005"))
	village.undo()
	assert(not village.busy and village.page.puzzle.cells == [0,1,2,0,0,1])
	village.choose(5)
	while village.busy: await process_frame
	assert(village.solved and village.garden.glow.visible)
	assert(Progress.new(file).completed.has("ch01_l005"))
	await shot("drop")
	await create_timer(2.1).timeout
	village.queue_free()
	await process_frame
	village = Village.instantiate()
	village.save_path = file
	root.add_child(village)
	assert(village.level == 5 and not village.solved)
	village.select_level(4)
	assert(not village.solved and not village.garden.glow.visible)
	village.queue_free()
	await process_frame
	DirAccess.remove_absolute(file)
	DirAccess.remove_absolute(file+".bak")
	print("PASS pots, turns, undo during reveal, completion and save")
	quit()
