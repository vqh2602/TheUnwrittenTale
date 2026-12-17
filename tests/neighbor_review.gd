extends SceneTree

const Progress = preload("res://systems/save/progress.gd")
const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
var path := "/tmp/tale-neighbor-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://docs/screenshots/ch01_l004/%s.png" % label) == OK)
	print(label," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func click(position: Vector2) -> void:
	var pointer := InputEventMouseButton.new()
	pointer.button_index = MOUSE_BUTTON_LEFT
	pointer.position = position
	for pressed in [true,false]:
		pointer.pressed = pressed
		root.push_input(pointer,true)
	await process_frame

func run() -> void:
	var progress := Progress.new(path)
	for id in ["ch01_l001","ch01_l002","ch01_l003"]: assert(progress.mark(id))
	var village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	await create_timer(.8).timeout
	assert(village.level == 3 and village.gate_scene.neighbor.visible)
	await shot("porch")
	for angle in [1,2]:
		village.set_view(angle)
		await create_timer(.65).timeout
		await shot("view%d" % angle)
	var npc: Vector3 = village.gate_scene.neighbor.global_position+Vector3.UP*.57
	await click(village.camera.unproject_position(npc))
	assert(village.message.text.contains("Ba chiếc áo"))
	await create_timer(1.5).timeout
	village.act()
	await process_frame
	await shot("puzzle")
	await create_timer(1.55).timeout
	for index in [0,3,1,4,2,5]:
		await click(village.page.get_global_transform() * village.page.slots[index].get_center())
		await create_timer(.25).timeout
	assert(not village.busy and village.page.puzzle.cells == [0,1,2])
	await shot("wrong_match")
	await create_timer(.62).timeout
	for index in [0,5,2,3]:
		await click(village.page.get_global_transform() * village.page.slots[index].get_center())
		await create_timer(.3).timeout
	assert(village.busy and not Progress.new(path).completed.has("ch01_l004"))
	while village.busy: await process_frame
	assert(village.solved and village.neighbor_scene.seed_packet.visible)
	assert(Progress.new(path).completed.has("ch01_l004"))
	await shot("ending")
	await create_timer(2.4).timeout
	village.queue_free()
	await process_frame
	village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 3 and village.solved and village.neighbor_scene.seed_packet.visible)
	village.select_level(3)
	assert(not village.solved and not village.neighbor_scene.seed_packet.visible)
	village.act()
	for i in 4: village.show_hint()
	assert(village.message.text.contains("Áo khoác → Người giao thư"))
	for index in [0,5,1,4,2,3]: village.choose(index)
	assert(village.busy)
	village.undo()
	assert(not village.busy and village.page.puzzle.cells == [2,1,-1])
	assert(not village.message.text.contains("Áo khoác → Người giao thư"))
	village.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS neighbor dialogue, wrong pair, correction, reward, save, replay, hint, undo")
	quit()
