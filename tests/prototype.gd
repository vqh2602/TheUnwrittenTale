extends SceneTree

var village
var path := "/tmp/tale-test-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	await process_frame
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	var folder := OS.get_environment("TALE_SCREENSHOTS")
	if folder.is_empty(): folder = "res://docs/screenshots"
	var error := root.get_texture().get_image().save_png(folder.path_join(label+".png"))
	assert(error == OK)
	print(label," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func pick(index: int) -> void:
	var point: Vector2 = village.page.get_global_transform() * village.page.slots[index].get_center()
	await click(point)

func wait_motion() -> void:
	while village.busy: await process_frame

func click_piece(piece: MeshInstance3D) -> void:
	var center := piece.global_transform * piece.get_aabb().get_center()
	var point: Vector2 = village.camera.unproject_position(center)
	await click(point)

func click(point: Vector2) -> void:
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = pressed
		root.push_input(event,true)
	await process_frame

func reload_village(expected: int) -> void:
	village.queue_free()
	await process_frame
	village = load("res://content/chapters/ch01/levels/l001.tscn").instantiate()
	village.save_path = path
	root.add_child(village)
	await process_frame
	assert(village.level == expected and not village.menu.visible)

func run() -> void:
	var boot := preload("res://scenes/boot.tscn").instantiate()
	var book = boot.get_node("Cover/Book")
	book.save_path = path
	root.add_child(boot)
	while book.elapsed < .8: await process_frame
	await shot("opening")
	while not book.begin: await process_frame
	await shot("prologue")
	assert(book.get_node("Prologue").get_rect().end.y + 16 < book.begin.position.y)
	await click(book.begin.get_global_rect().get_center())
	village = await book.opened
	await process_frame
	assert(not village.menu.visible and village.level == 0 and village.save_path == path)
	assert(village.tap.bus == &"UI" and boot.get_node("Opening").bus == &"Music")
	assert(village.Progress.new(path).intro_seen)
	assert(village.progress.completed.is_empty())
	village.load_level(2)
	assert(village.level == 0)
	await click(village.book_button.get_global_rect().get_center())
	assert(village.menu.visible and village.tap.playing)
	assert(village.menu.story.text == village.LEVELS[0].intro)
	village.tap.stop()
	await click(village.menu.entries[1].get_global_rect().get_center())
	assert(not village.tap.playing and village.menu.selected == 0)
	await click(village.menu.action.get_global_rect().get_center())
	assert(not village.menu.visible)
	await shot("first-step")
	await click_piece(village.portrait.robin)
	assert(village.message.text == village.LEVELS[0].bird and not village.page.visible)
	assert(not village.history_buttons.visible)
	await click(village.message.get_global_rect().get_center())
	assert(not village.message.visible and not village.page.visible)
	await click(village.camera_button.get_global_rect().get_center())
	assert(village.view == 1)
	village.set_view(0)
	await click(village.primary.get_global_rect().get_center())
	assert(village.page.visible and not village.camera_button.visible)
	await click(village.primary.get_global_rect().get_center())
	await click_piece(village.star)
	assert(village.page.visible)
	await shot("portrait")
	for i in 3: await click(village.hint_button.get_global_rect().get_center())
	assert(village.hint == 3)
	await pick(0)
	await pick(2)
	assert(not village.solved)
	await shot("portrait-hint")
	assert(village.history_buttons.visible and village.message.visible)
	assert(not village.message.get_global_rect().intersects(village.page.get_global_rect()))
	await click(village.hint_button.get_global_rect().get_center())
	assert(village.message.text.contains("1–2, 2–4, 3–6, 4–5, 5–6"))
	await click(village.undo_button.get_global_rect().get_center())
	assert(village.page.puzzle.cells == [4,0,5,1,3,2])
	for index in [0,1,1,3,2,5,3,4]: await pick(index)
	assert(village.busy)
	await shot("portrait-complete")
	await create_timer(1.8).timeout
	assert(village.page.turn == 1 and village.progress.completed.is_empty())
	village.undo()
	assert(not village.busy and village.page.turn == 0 and village.star.visible)
	await pick(3)
	await pick(4)
	await wait_motion()
	print("portrait state ",village.solved, " star ", village.star.visible, " cells ",village.page.puzzle.cells)
	assert(village.solved and not village.star.visible)
	await click(village.primary.get_global_rect().get_center())
	assert(village.level == 1)
	await reload_village(1)
	for label in ["gameplay-wide","gameplay-rotated","forest-cinematic"]:
		await shot(label)
		village.next_view()
	await click_piece(village.bridge)
	await shot("lanterns")
	await pick(0)
	assert(village.page.puzzle.cells == [1,1,1,1,1,0])
	await click(village.book_button.get_global_rect().get_center())
	await click(village.menu.entries[0].get_global_rect().get_center())
	assert(village.menu.story.text == village.LEVELS[0].recap)
	await shot("journal")
	await click(village.menu.forward.get_global_rect().get_center())
	assert(village.menu.flipping)
	while village.menu.flipping: await process_frame
	await shot("chapter-two")
	assert(village.menu.chapter_index == 1 and not village.menu.action.visible)
	village.menu.confirm()
	assert(village.menu.visible and village.level == 1)
	await click(village.menu.previous.get_global_rect().get_center())
	while village.menu.flipping: await process_frame
	assert(village.menu.chapter_index == 0 and village.menu.selected == 0)
	await click(village.menu.back.get_global_rect().get_center())
	assert(village.page.visible and village.level == 1)
	village.act()
	village.act()
	assert(village.page.puzzle.cells[0] == 1)
	await click(village.history_buttons.get_child(1).get_global_rect().get_center())
	for index in [1,3,4]: await pick(index)
	assert(village.busy)
	await create_timer(1.85).timeout
	village.undo()
	assert(village.page.visible and not village.solved and village.lumi.position == village.BANK)
	assert(village.progress.completed.size() == 1)
	await pick(4)
	await wait_motion()
	assert(village.solved and village.lumi.position.z < -.7)
	await shot("restored")
	village.act()
	await reload_village(2)
	assert(not village.solved)
	await shot("gate")
	await click_piece(village.gates[1])
	await shot("seals")
	for index in [2,1,0,3]: await pick(index)
	assert(not village.solved and not village.busy and village.progress.completed.size() == 2)
	for i in 4: village.show_hint()
	assert(village.message.text == "Rút Sao, Trăng. Chạm lần lượt Trăng, Sao.")
	await pick(0)
	await pick(0)
	await create_timer(2.35).timeout
	assert(village.busy and not village.progress.completed.has("ch01_l003"))
	village.undo()
	assert(village.page.visible and not village.gate_scene.neighbor.visible)
	assert(village.gate_scene.plaque.visible and village.page.puzzle.cells == [2,1,3])
	await pick(0)
	await wait_motion()
	assert(village.solved and village.lumi.position.z < -2.4)
	assert(village.gate_scene.neighbor.visible)
	await shot("arrival")
	village.act()
	assert(village.level == 3 and not village.solved)
	village.open_book()
	assert(village.menu.visible)
	await click(village.menu.entries[1].get_global_rect().get_center())
	assert(village.menu.story.text == village.LEVELS[1].recap)
	await click(village.menu.action.get_global_rect().get_center())
	assert(village.level == 1 and not village.solved)
	await reload_village(3)
	assert(not village.solved and village.gate_scene.neighbor.visible)
	var backup = village.Progress.new(path)
	assert(backup.completed == ["ch01_l001","ch01_l002","ch01_l003"])
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string("broken")
	file.close()
	assert(village.Progress.new(path).completed == backup.completed)
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	village.queue_free()
	await process_frame
	await process_frame
	print("PASS pointer, menu, locks, three levels, hints, portrait, lanterns, wrong seal order, reset, undo, interruption, save and backup")
	quit()
