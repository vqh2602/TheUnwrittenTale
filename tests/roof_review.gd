extends SceneTree

const Progress = preload("res://systems/save/progress.gd")
const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
const Pointer = preload("res://tests/drag_pointer.gd")
var path := "/tmp/tale-roof-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://docs/screenshots/ch01_l008/%s.png" % label) == OK)

func operate(village: Node, source: int, destination: int) -> void:
	var transform: Transform2D = village.page.get_global_transform()
	await Pointer.gesture(self,transform*village.page.slots[source].get_center(),
		transform*village.page.slots[destination].get_center())

func run() -> void:
	var profile := Progress.new(path)
	for i in range(1,8): assert(profile.mark("ch01_l%03d" % i))
	var village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 7 and not village.solved)
	for view in [0,1,2,0]:
		village.set_view(view)
		if view > 0: await shot("view%d" % view)
	await shot("roof")
	village.act()
	await shot("puzzle")
	await operate(village,0,3)
	assert(village.page.roof_feedback and not village.roof.patches[0].visible)
	await operate(village,6,6)
	await operate(village,0,3)
	assert(village.roof.patches[0].visible)
	await operate(village,1,4)
	await operate(village,8,8)
	await operate(village,2,5)
	assert(village.busy and not Progress.new(path).completed.has("ch01_l008"))
	village.undo()
	assert(not village.busy and not village.roof.patches[2].visible and not village.roof.yarn.visible)
	await operate(village,2,5)
	while village.busy: await process_frame
	assert(village.solved and village.roof.yarn.visible and Progress.new(path).completed.has("ch01_l008"))
	await shot("yarn")
	await create_timer(1.9).timeout
	village.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS roof flip, drag, reject mismatch, undo and save")
	quit()
