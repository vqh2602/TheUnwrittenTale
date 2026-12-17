extends SceneTree

const Progress = preload("res://systems/save/progress.gd")
const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
const Grid = preload("res://systems/puzzle/flower_grid.gd")
var path := "/tmp/tale-flowers-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func patterns(size: int, target: Array[int]) -> Array[int]:
	var result: Array[int] = []
	for mask in 1<<size:
		var runs: Array[int] = []
		var count := 0
		for i in size:
			if mask&(1<<i):
				count += 1
			elif count:
				runs.append(count)
				count = 0
		if count: runs.append(count)
		if runs == target: result.append(mask)
	return result

func compatible(mask: int, position: int, allowed: int) -> bool:
	var bit := (mask >> position) & 1
	return bool(allowed & (1 << bit))

func check_unique() -> void:
	var rows := []
	var columns := []
	for row in Grid.HEIGHT: rows.append(patterns(Grid.WIDTH,Grid.clues(true,row)))
	for column in Grid.WIDTH: columns.append(patterns(Grid.HEIGHT,Grid.clues(false,column)))
	var changed := true
	while changed:
		changed = false
		for row in Grid.HEIGHT:
			for column in Grid.WIDTH:
				var allowed_row := 0
				var allowed_column := 0
				for mask: int in rows[row]: allowed_row |= 1<<int(bool(mask&(1<<column)))
				for mask: int in columns[column]: allowed_column |= 1<<int(bool(mask&(1<<row)))
				var common := allowed_row & allowed_column
				var before: int = rows[row].size()+columns[column].size()
				rows[row] = rows[row].filter(func(mask: int) -> bool: return compatible(mask,column,common))
				columns[column] = columns[column].filter(func(mask: int) -> bool: return compatible(mask,row,common))
				changed = changed or before != rows[row].size()+columns[column].size()
	for row in Grid.HEIGHT:
		assert(rows[row].size() == 1)
		for column in Grid.WIDTH:
			var filled := bool(rows[row][0]&(1<<column))
			assert(filled == (Grid.target(row*Grid.WIDTH+column) == Grid.SEEDED))

func shot(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://docs/screenshots/ch01_l007/%s.png" % label) == OK)
	print(label," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func click(point: Vector2) -> void:
	var pointer := InputEventMouseButton.new()
	pointer.position = point
	pointer.button_index = MOUSE_BUTTON_LEFT
	for pressed in [true,false]:
		pointer.pressed = pressed
		root.push_input(pointer,true)
	await process_frame

func press(key: int) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	root.push_input(event,true)
	await process_frame

func run() -> void:
	check_unique()
	var profile := Progress.new(path)
	for i in range(1,7): assert(profile.mark("ch01_l%03d" % i))
	var village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 6 and not village.solved)
	await create_timer(.8).timeout
	await shot("bed")
	for view in [1,2,0]:
		village.set_view(view)
		await create_timer(.5).timeout
		if view: await shot("view%d" % view)
	var clue_point: Vector2 = village.camera.unproject_position(village.flowers.clue_sheet.global_position)
	await click(clue_point)
	assert(village.page.visible)
	await shot("clues")
	await create_timer(1.8).timeout
	await press(KEY_RIGHT)
	await press(KEY_X)
	await press(KEY_SPACE)
	assert(village.page.flower_cursor == 1 and village.page.puzzle.cells[1] == Grid.EMPTY)
	await click(village.page.get_global_transform()*village.page.slots[Grid.COUNT].get_center())
	var planted: Array[int] = []
	for i in Grid.COUNT:
		if Grid.target(i) == Grid.SEEDED: planted.append(i)
	for i in planted:
		await click(village.page.get_global_transform()*village.page.slots[i].get_center())
		if i != planted.back(): await create_timer(.22).timeout
	assert(village.busy and not Progress.new(path).completed.has("ch01_l007"))
	await create_timer(1.15).timeout
	village.undo()
	assert(not village.busy and not village.flowers.flowering and village.page.puzzle.cells[planted.back()] == Grid.UNKNOWN)
	village.choose(planted.back())
	while village.busy: await process_frame
	assert(village.solved and village.flowers.bloom_scale == 1 and village.flowers.seedlings.size() == planted.size())
	await shot("paw")
	await create_timer(2.1).timeout
	assert(Progress.new(path).completed.has("ch01_l007"))
	village.queue_free()
	await process_frame
	village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 7 and not village.solved)
	village.select_level(6)
	assert(not village.solved and village.flowers.seedlings.is_empty())
	village.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS unique clues without guessing, empty mark, planting, bloom undo, save and replay")
	quit()
