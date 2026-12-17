extends Node3D

const Art = preload("res://game/art/woodland.gd")
const VIEWS := [Vector3(.65,8,10), Vector3(-3,8,10), Vector3(-.75,1.56,7.6)]
const START := Vector3(.88,.06,1.7)
const TARGET := Vector3(.24,.065,0)
var camera := Camera3D.new()
var walking := preload("res://systems/character/village_walking.gd").new()
var lumi: MeshInstance3D
var bridge: MeshInstance3D
const LEVELS = preload("res://game/chapter.gd").LEVELS
const Progress = preload("res://systems/save/progress.gd")
const BANK := Vector3(.96,.065,.94)
const GATE := Vector3(-.42,.065,-1.42)
var save_path := "user://village_v1.json"
var progress: Progress
var level := 0
var page := preload("res://game/memory_page.gd").new()
var hint := 0
var showing_solution := false
var solved := false
var busy := false
const FlowerGrid = preload("res://systems/puzzle/flower_grid.gd")
var awake := preload("res://game/awake_scene.gd").new()
var trail := preload("res://game/cat_scene.gd").new()
var roof := preload("res://game/roof_scene.gd").new()
var flowers := preload("res://game/flower_scene.gd").new()
var well := preload("res://game/well_scene.gd").new()
var garden := preload("res://game/garden_scene.gd").new()
var neighbor_scene := preload("res://game/neighbor_scene.gd").new()
var gate_scene := preload("res://game/gate_scene.gd").new()
var lanterns := preload("res://game/lantern_scene.gd").new()
var portrait := preload("res://game/portrait_scene.gd").new()
var wind := preload("res://game/village_wind.gd").new()
var star: MeshInstance3D
var gates: Array[MeshInstance3D] = []
const PaperButton = preload("res://game/paper_button.gd")
const Mark = PaperButton.Mark
var bar := Control.new()
var history_buttons: HBoxContainer
var book_button: Button
var hint_visible := false
var dismissed := false
var message := Label.new()
var menu := preload("res://game/story_book.gd").new()
var primary: Button
var undo_button: Button
var hint_button: Button
var camera_button: Button
var view := 0
var motion: Tween
var stage_walk_origin := Vector2.ZERO
var tap := AudioStreamPlayer.new()

func _ready() -> void:
	tap.stream = preload("res://game/audio/paper_tap.wav")
	tap.bus = &"UI"
	tap.max_polyphony = 3
	add_child(tap)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("d9edc4")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff4ea")
	env.ambient_light_energy = .48
	env.fog_enabled = true
	env.fog_light_color = Color("b3e1ce")
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 14
	env.fog_depth_end = 32
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-53,-34,0)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_blur = 2.5
	sun.directional_shadow_max_distance = 26
	sun.shadow_normal_bias = .38
	sun.light_energy = .85
	add_child(sun)
	var art := Art.new()
	art.forest()
	var scenery := art.finish(self)
	print("Scenery triangles ",scenery.mesh.surface_get_array_index_len(0)/3)
	art.add_shadows(self)
	wind.scenery = scenery
	wind.can_start = func() -> bool: return bar.visible and not page.visible and not busy
	add_child(wind)
	var doll := Art.new()
	doll.puppet()
	lumi = doll.finish(self)
	lumi.position = START
	var strip := Art.new()
	strip.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3.ZERO)
	strip.cut([-1.18,.63,.18,.63,1.18,-.63,-.18,-.63],"ffb940",0,.065)
	for i in 2:
		var y := -.27+i*.42
		strip.cut([-.18-y,y,.02-y,y+.16,.18-y,y,.02-y,y+.07],"8f321d",.012,.01)
	bridge = strip.finish(self)
	bridge.position = TARGET+Vector3.UP*.15
	bridge.rotation.y = .86
	add_child(camera)
	walking.actor = lumi
	walking.camera = camera
	walking.destination_marker = make_walk_marker()
	walking.static_footprints = art.walk_footprints
	walking.can_move = func() -> bool: return not busy and not page.visible and not menu.visible
	add_child(walking)
	set_view(0)
	var spark := Art.new()
	spark.star()
	star = spark.finish(self)
	add_child(portrait)
	add_child(lanterns)
	add_child(gate_scene)
	add_child(neighbor_scene)
	add_child(garden)
	add_child(well)
	add_child(flowers)
	add_child(roof)
	add_child(trail)
	add_child(awake)
	for side in [-1,1]:
		var gate := Art.new()
		gate.gate_half(-side)
		gates.append(gate.finish(self))
	progress = Progress.new(save_path)
	build_ui()
	var next := next_level()
	load_level(mini(next,LEVELS.size()-1))
	if next == LEVELS.size():
		solved = true
		page.puzzle.cells = page.puzzle.House.SOLUTION.duplicate()
		awake.awaken()
		update_walk_area()
		say(LEVELS[level].end)
		refresh()

func make_walk_marker() -> MeshInstance3D:
	var marker := Art.new()
	marker.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3.ZERO)
	for i in 10:
		var a := TAU*i/10
		var b := a+.50
		marker.cut([.19*cos(a),.19*sin(a),.224*cos(a),.224*sin(a),
			.224*cos(b),.224*sin(b),.19*cos(b),.19*sin(b)],"b9833b",0,.005)
	var model := marker.finish(self)
	model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.hide()
	return model

func next_level() -> int:
	for i in LEVELS.size():
		if LEVELS[i].id not in progress.completed: return i
	return LEVELS.size()

func open_gate() -> void:
	for i in 2:
		gates[i].rotation = Vector3(0,1.48 if i == 0 else -1.48,0)
	lumi.position = Vector3(1.36,.06,-2.49)
	gate_scene.reveal_neighbor()

func paper_style(color: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(13)
	style.set_content_margin_all(12)
	return style

func corner(preset: Control.LayoutPreset) -> HBoxContainer:
	var row := HBoxContainer.new()
	bar.add_child(row)
	row.set_anchors_and_offsets_preset(preset)
	if preset in [Control.PRESET_TOP_RIGHT,Control.PRESET_BOTTOM_RIGHT]: row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	if preset in [Control.PRESET_BOTTOM_LEFT,Control.PRESET_BOTTOM_RIGHT]: row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation",14)
	return row

func fit_hud() -> void:
	var bounds := get_viewport().get_visible_rect()
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if safe.has_area():
			bounds = bounds.intersection(get_viewport().get_screen_transform().affine_inverse() * safe)
	bar.position = bounds.position + Vector2(22,16)
	bar.size = bounds.size - Vector2(44,32)
	menu.position = bounds.get_center()-menu.size/2
	menu.scale = Vector2.ONE * minf(1.0,minf(bar.size.x/menu.size.x,bar.size.y/menu.size.y))
	# Keep the puzzle between the two rows even with a phone home indicator.
	page.pivot_offset = page.custom_minimum_size/2
	var room := bar.size.y - 2*(primary.custom_minimum_size.y + 12)
	page.scale = Vector2.ONE * minf(1.0,room/page.custom_minimum_size.y)
	var available := bar.size.x - 2*(primary.custom_minimum_size.x + 220)
	message.custom_minimum_size.x = minf(680,available)
	message.add_theme_font_size_override("font_size",17 if available < 680 else 18)

func build_ui() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	hud.add_child(bar)
	bar.add_child(page)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book_button = PaperButton.new(Mark.BOOK,"","Nhật ký hành trình (M)",open_book)
	corner(Control.PRESET_TOP_LEFT).add_child(book_button)
	camera_button = PaperButton.new(Mark.CAMERA,"","Đổi góc nhìn (→)",next_view)
	corner(Control.PRESET_TOP_RIGHT).add_child(camera_button)
	history_buttons = corner(Control.PRESET_BOTTOM_LEFT)
	undo_button = PaperButton.new(Mark.UNDO,"","Hoàn tác (Esc)",undo)
	history_buttons.add_child(undo_button)
	history_buttons.add_child(PaperButton.new(Mark.RESET,"","Làm lại (R)",restart))
	var actions := corner(Control.PRESET_BOTTOM_RIGHT)
	hint_button = PaperButton.new(Mark.HINT,"","Gợi ý (H)",show_hint)
	actions.add_child(hint_button)
	primary = PaperButton.new(Mark.ACTION,"","",act)
	actions.add_child(primary)
	var caption := CenterContainer.new()
	bar.add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	caption.grow_horizontal = Control.GROW_DIRECTION_BOTH
	caption.grow_vertical = Control.GROW_DIRECTION_BEGIN
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_child(message)
	message.mouse_filter = Control.MOUSE_FILTER_STOP
	message.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	message.gui_input.connect(on_caption_input)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var paper := paper_style("20392df2")
	paper.content_margin_top = 9
	paper.content_margin_bottom = 9
	message.add_theme_stylebox_override("normal",paper)
	message.add_theme_color_override("font_color",Color("fff3d7"))
	hud.add_child(menu)
	menu.turned.connect(tap.play)
	menu.closed.connect(close_book)
	menu.selected_level.connect(select_level)
	get_viewport().size_changed.connect(fit_hud)
	fit_hud()
	page.picked.connect(choose)

func open_book() -> void:
	if busy: return
	walking.stop()
	tap.play()
	show_book()

func show_book() -> void:
	bar.hide()
	menu.open(level,progress.completed,next_level())

func close_book() -> void:
	tap.play()
	menu.hide()
	bar.show()

func select_level(index: int) -> void:
	if index == level and LEVELS[index].id not in progress.completed:
		close_book()
		return
	tap.play()
	load_level(index)

func load_level(index: int) -> void:
	if index < 0 or index >= LEVELS.size(): return
	if index > next_level(): return
	level = index
	page.hide()
	menu.hide()
	bar.show()
	message.show()
	set_view(0)
	reset()

func set_view(index: int) -> void:
	view = index
	apply_view()
	walking.reframe()

func apply_view() -> void:
	if level == 9:
		var house_views := [Vector3(-1.51,3.35,1.98),Vector3(.42,3.11,1.42),Vector3(-1.62,1.92,1.93)]
		camera.position = house_views[view]
		camera.fov = 43
		camera.look_at(awake.CENTER+Vector3(0,.98,.39))
		return
	if level == 8:
		var step := mini(page.puzzle.cells.size(),2)
		var point: Vector3 = trail.SPOTS[step]
		var angles := [Vector3(-.12,3.24,3.53),Vector3(-2.2,3.08,3.27),Vector3(-.45,1.72,3.46)]
		camera.position = point+angles[view]
		camera.fov = 46
		camera.look_at(point+Vector3(0,.15,-.32))
		return
	if level == 7:
		var roof_views := [Vector3(-1.3,3.55,1.66),Vector3(.55,3.15,1.12),Vector3(-1.87,2.02,1.55)]
		camera.position = roof_views[view]
		camera.fov = 43
		camera.look_at(roof.CENTER+Vector3(.04,.92,.04))
		return
	if level == 6:
		var bed_views := [Vector3(.25,4.99,6.3),Vector3(-2.47,4.55,5.64),Vector3(.42,2.65,6.15)]
		camera.position = bed_views[view]
		camera.fov = 41
		camera.look_at(Vector3(.03,.43,1.67))
		return
	if level == 5:
		var well_views := [Vector3(-1.72,3.39,2.18),Vector3(.42,3.24,1.62),Vector3(-1.98,1.74,2.18)]
		camera.position = well_views[view]
		camera.fov = 43
		camera.look_at(well.CENTER+Vector3(0,.82,.31))
		return
	if level == 4:
		var garden_views := [Vector3(-1.17,3.72,1.58),Vector3(-3.52,3.05,1.24),Vector3(-1.78,1.68,1.5)]
		camera.position = garden_views[view]
		camera.fov = 43
		camera.look_at(Vector3(-1.64,1.24,-3.02))
		return
	if level == 3:
		var porch_views := [Vector3(2.18,3.75,1.75),Vector3(-1.15,3.55,1.79),Vector3(.9,1.7,3.65)]
		camera.position = porch_views[view]
		camera.fov = 50 if view < 2 else 42
		camera.look_at(Vector3(1.24,.73,-2.16))
		return
	camera.fov = 42 if view != 2 else 51
	camera.position = VIEWS[view]
	camera.look_at(Vector3(0,1.55 if view == 2 else .46,-.65))

func next_view() -> void:
	tap.play()
	var offset := camera.position-walking.camera_home
	set_view((view+1)%VIEWS.size())
	camera.position += offset
	walking.reframe()

func on_caption_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		message.accept_event()
		tap.play()
		dismissed = true
		message.hide()

func say(line: String) -> void:
	dismissed = false
	message.text = line
	message.show()

func show_hint() -> void:
	if solved or busy: return
	tap.play()
	if level == 8:
		say(page.puzzle.Trail.HINTS[hint])
		hint = mini(hint+1,3)
		return
	page.show()
	if level == 0 and hint == 3 and page.puzzle.selected >= 0: page.puzzle.undo()
	refresh()
	hint_visible = true
	if level == 9:
		say(page.puzzle.House.HINTS[hint])
		hint = mini(hint+1,3)
		return
	var line: String = LEVELS[level].hints[hint]
	showing_solution = hint == 3
	if showing_solution:
		match level:
			0: line = line % ", ".join(page.puzzle.portrait_moves())
			1: line = line % ", ".join(page.puzzle.lantern_moves())
			2: line = page.puzzle.seal_moves()
			3: line = remaining_pocket_pairs()
			4: line = garden_hint()
			5: line = water_hint()
			6: line = flower_hint()
			7: line = roof_hint()
	say(line)
	hint = mini(LEVELS[level].hints.size()-1,hint+1)

func remaining_pocket_pairs() -> String:
	var pairs := PackedStringArray()
	var data: Dictionary = LEVELS[level]
	for i in 3:
		var owner: int = page.puzzle.POCKET_OWNERS[i]
		if page.puzzle.cells[i] != owner:
			pairs.append("%s → %s" % [data.garments[i],data.owners[owner]])
	return " · ".join(pairs)

func roof_hint() -> String:
	for i in 3:
		if page.puzzle.cells[i]: continue
		if page.puzzle.cells[i+3]: return "Lật miếng %d bằng dấu ↻." % (i+1)
		return "Đưa miếng %d lên lỗ %s." % [i+1,["bên trái","ở giữa","bên phải"][i]]
	return "Mái đã vá kín."

func flower_hint() -> String:
	var index := FlowerGrid.hint_cell(page.puzzle.cells)
	if index < 0: return "Các ô đã khớp số nụ."
	var action := "Gieo" if FlowerGrid.target(index) == FlowerGrid.SEEDED else "Bỏ hạt ở"
	return "%s ô hàng %d, cột %d." % [action,index/FlowerGrid.WIDTH+1,index%FlowerGrid.WIDTH+1]

func water_hint() -> String:
	var step: int = page.puzzle.water_hint()
	if step < 0: return "Bình lớn đã đủ 4 cốc."
	return page.puzzle.WATER_ACTIONS[step]

func garden_hint() -> String:
	var cells: Array = page.puzzle.cells
	for i in 3:
		if cells[i] != i:
			return "Đổi chỗ chậu %d và %d để đưa mép bóng về đúng phía." % [i+1,cells.find(i)+1]
	var turns := PackedStringArray()
	for i in 3:
		if cells[i+3] == 1: turns.append(str(i+1))
	return "Xoay lá ở chậu %s để bóng đủ rộng." % ", ".join(turns)

func restart() -> void:
	reset()
	if level == 0: portrait.play("turn",1.25)
	else: tap.play()

func reset() -> void:
	hint = 0
	showing_solution = false
	page.setup(level,LEVELS[level])
	restore()

func undo() -> void:
	var was_open := page.visible or busy or solved
	var keep_position := not busy and not solved and level != 8
	walking.stop()
	var at := lumi.position
	var angle := camera.transform
	var lens := camera.fov
	page.puzzle.undo()
	restore()
	if keep_position:
		lumi.position = at
		camera.transform = angle
		camera.fov = lens
		walking.reframe()
	page.visible = was_open and level != 8
	if level == 0: portrait.play("slide",.74)
	else: tap.play()
	refresh()

func restore() -> void:
	walking.stop()
	if motion: motion.kill()
	page.clear_direct_selection()
	page.turn = 0
	portrait.reset(level < 2)
	portrait.scraps.visible = level == 0
	lanterns.reset(level == 1,page.puzzle.cells)
	gate_scene.reset(level >= 2 and level != 8,page.puzzle.cells.size())
	neighbor_scene.reset(level == 3)
	garden.reset(level == 4,page.puzzle.cells)
	well.reset(level == 5,page.puzzle.cells)
	flowers.reset(level == 6,page.puzzle.cells)
	roof.reset(level == 7,page.puzzle.cells)
	trail.reset(level == 8,page.puzzle.cells.size())
	awake.reset(level == 9)
	set_view(view)
	busy = false
	solved = false
	lumi.rotation.z = 0
	lumi.position = [START,BANK,Vector3(-.34,.065,-.77),Vector3(1.31,.06,-1.91),Vector3(-.90,.06,-2.28),Vector3(1.73,.06,-3.11),Vector3(1.59,.06,1.81),Vector3(-.46,.06,-1.69),Vector3(.72,.06,4.36),Vector3(-.86,.06,-.94)][level]
	star.visible = level == 0
	star.position = Vector3(.26,.8,.94)
	bridge.visible = level > 0
	bridge.rotation.y = .86 if level == 1 else 0.0
	bridge.position = TARGET+Vector3.UP*(.21 if level == 1 else 0.0)
	if level == 1: bridge.hide()
	for i in 2:
		gates[i].visible = level >= 2 and level < 5
		gates[i].position = GATE+Vector3(-.89 if i == 0 else .89,0,0)
		gates[i].rotation = Vector3(0,0,(1 if i == 0 else -1)*.91)
	if level == 3:
		open_gate()
		lumi.position = Vector3(1.31,.06,-1.91)
	elif level == 4:
		open_gate()
		lumi.position = Vector3(-.62,.06,-2.62)
		gate_scene.neighbor.position = Vector3(-3.69,.06,-2.96)
	elif level == 5:
		open_gate()
		lumi.position = Vector3(-.49,.06,-1.72)
		gate_scene.neighbor.position = Vector3(-3.27,.06,-1.68)
	elif level == 6:
		gate_scene.reveal_neighbor()
		gate_scene.neighbor.position = Vector3(-1.62,.06,1.20)
	elif level == 7:
		gate_scene.reveal_neighbor()
		gate_scene.neighbor.position = Vector3(-3.15,.06,-1.61)
	elif level == 8:
		place_trail_stage()
	elif level == 9:
		gate_scene.reveal_neighbor()
		gate_scene.neighbor.position = awake.CENTER+Vector3(1.14,0,.63)
	hint_visible = false
	if level == 8: trail_note()
	else: say(LEVELS[level].intro)
	update_walk_area()
	stage_walk_origin = walking.flat(lumi.position)
	walking.reframe()
	refresh()

func walk_box(center: Vector3, width: float, depth: float) -> Rect2:
	var extent := Vector2(width,depth)*.5
	return Rect2(Vector2(center.x,center.z)-extent,extent*2)

func update_walk_area() -> void:
	var props: Array[Rect2] = []
	match level:
		3:
			props.append(walk_box(neighbor_scene.BENCH,1.49,.32))
			props.append(walk_box(neighbor_scene.CUP_TABLE,1.5,.82))
		4:
			props.append(walk_box(garden.CENTER,2.64,.16))
			props.append(walk_box(garden.CENTER+Vector3(0,0,.53),1.54,.33))
		5:
			props.append(walk_box(well.CENTER,1.89,1.89))
		6:
			props.append(walk_box(flowers.CENTER,2.75,2.23))
			props.append(walk_box(flowers.clue_sheet.position,.9,.38))
		7:
			props.append(walk_box(roof.CENTER+Vector3(0,0,-.88),2.06,1.02))
		8:
			props.append(walk_box(trail.BASKET,.70,.55))
		9:
			props.append(walk_box(awake.CENTER+Vector3(0,0,-.58),2.35,1.28))
			props.append(walk_box(awake.CENTER+Vector3(0,0,.75),1.89,.44))
	# Keep route barriers equivalent to the bridge and gate puzzle states.
	walking.rebuild(level >= 2 or (level == 1 and solved),level == 2 and not solved,props)

func prepare_scene_motion() -> void:
	walking.stop()
	if walking.flat(lumi.position).distance_to(stage_walk_origin) > .9:
		set_view(view)
	busy = true

func refresh() -> void:
	book_button.text = "Nhật ký"
	book_button.disabled = busy
	history_buttons.visible = not page.puzzle.history.is_empty() or page.puzzle.selected >= 0
	message.visible = not dismissed and not busy and (not page.visible or hint_visible)
	hint_button.visible = not busy and not solved
	camera_button.visible = not page.visible and not busy
	primary.visible = not busy
	if solved:
		primary.text = "Màn tiếp" if level+1 < LEVELS.size() else "Xem nhật ký"
	elif level == 8 and page.puzzle.cells.size() == page.puzzle.Trail.COUNT:
		primary.text = "Xác nhận đường"
	else:
		primary.text = "Xem làng" if page.visible else LEVELS[level].action
	primary.accessibility_name = primary.text
	page.queue_redraw()

func act() -> void:
	if busy or menu.visible: return
	tap.play()
	if solved:
		if level+1 >= LEVELS.size(): show_book()
		else: load_level(level+1)
		return
	if level == 8:
		if page.puzzle.cells.size() == page.puzzle.Trail.COUNT: confirm_cat_route()
		else: trail_note()
		return
	page.visible = not page.visible
	if page.visible: walking.stop()
	if level == 0:
		portrait.play("turn",1.12 if page.visible else .91)
		hint_visible = false
		if not page.visible: say(LEVELS[level].intro)
	refresh()

func choose(index: int) -> void:
	if level == 8:
		follow_cat(index)
		return
	if busy or solved or not page.visible: return
	if level == 9:
		choose_house(index)
		return
	var choice_count := page.puzzle.WATER_ACTIONS.size() if level == 5 else page.slots.size()
	if index < 0 or index >= choice_count: return
	if level == 6 and index == FlowerGrid.COUNT:
		page.mark_empty = not page.mark_empty
		tap.play()
		page.queue_redraw()
		return
	var previous := page.puzzle.selected
	var history_size := page.puzzle.history.size()
	if level == 6:
		page.flower_cursor = index
		page.puzzle.sow(index,page.mark_empty)
	else:
		page.puzzle.choose(index)
	if level == 0:
		if showing_solution and hint_visible and previous >= 0 and not page.puzzle.solved():
			say(LEVELS[0].hints[3] % ", ".join(page.puzzle.portrait_moves()))
		page.animate_pick()
		if previous < 0: portrait.play("lift")
		elif previous == index: portrait.play("lift",.76)
		else: portrait.play("slide")
	elif level == 1:
		lanterns.sync_lights(page.puzzle.cells)
		lanterns.play(preload("res://game/audio/wick.wav"),1.15 if page.puzzle.cells[index] else .76)
		page.pulse_slot(index)
		if showing_solution and hint_visible and not page.puzzle.solved():
			say(LEVELS[1].hints[3] % ", ".join(page.puzzle.lantern_moves()))
	elif level == 2:
		gate_scene.sync_seals(page.puzzle.cells.size())
		page.pulse_slot(index)
		if page.puzzle.cells.size() == 4 and not page.puzzle.solved():
			gate_scene.play(gate_scene.MISMATCH)
		else:
			gate_scene.play(gate_scene.STAMP,1.0+index*.09 if index in page.puzzle.cells else .7)
		if showing_solution and hint_visible and not page.puzzle.solved():
			say(page.puzzle.seal_moves())
	elif level == 3:
		page.pulse_slot(index)
		if index < 3:
			neighbor_scene.play(preload("res://game/audio/lift.wav"))
		elif previous >= 0:
			if not page.puzzle.cells.has(-1) and not page.puzzle.solved():
				neighbor_scene.play(gate_scene.MISMATCH)
			else:
				neighbor_scene.play(preload("res://game/audio/slide.wav"),.92)
			if showing_solution and hint_visible and not page.puzzle.solved():
				say(remaining_pocket_pairs())
	elif level == 4:
		garden.sync(page.puzzle.cells)
		if index >= 3:
			garden.play(preload("res://game/audio/turn.wav"),1.25)
		elif previous >= 0 and previous != index:
			garden.play(preload("res://game/audio/slide.wav"),.8)
		else:
			garden.play(preload("res://game/audio/lift.wav"))
		if showing_solution and hint_visible and not page.puzzle.solved():
			say(garden_hint())
	elif level == 5:
		page.pulse_slot(index)
		if page.puzzle.history.size() > history_size:
			well.sync(page.puzzle.cells)
			page.water_feedback = false
			well.play(preload("res://game/audio/well_pour.wav"),.87+index*.055)
		else:
			page.water_feedback = true
		if showing_solution and hint_visible and not page.puzzle.solved():
			say(water_hint())
	elif level == 6:
		flowers.sync(page.puzzle.cells)
		flowers.play(preload("res://game/audio/flower_seed.wav"),.82 if page.mark_empty else 1.0)
		if showing_solution and hint_visible and not page.puzzle.solved():
			say(flower_hint())
	else:
		page.roof_feedback = previous >= 0 and index in [3,4,5] and page.puzzle.history.size() == history_size
		roof.sync(page.puzzle.cells)
		if page.roof_feedback:
			roof.play(preload("res://game/audio/paper_tap.wav"),.65)
		elif index >= 6:
			roof.play(preload("res://game/audio/turn.wav"),1.2)
		else:
			roof.play(preload("res://game/audio/slide.wav"))
		if showing_solution and hint_visible and not page.puzzle.solved(): say(roof_hint())
	if not page.puzzle.solved():
		refresh()
		return
	prepare_scene_motion()
	refresh()
	motion = create_tween().set_trans(Tween.TRANS_SINE)
	motion.tween_interval(.85)
	if level == 0:
		motion.tween_callback(portrait.play.bind("turn"))
		motion.tween_property(page,"turn",1.0,.68)
		motion.tween_callback(portrait.play.bind("name"))
		motion.tween_interval(2.1)
		motion.tween_callback(portrait.scraps.hide)
	motion.tween_callback(page.hide)
	if level == 0:
		motion.tween_property(camera,"fov",camera.fov-5,1.05)
		motion.parallel().tween_property(lumi,"rotation:z",.12,.42)
		motion.parallel().tween_property(lumi,"rotation:z",0.0,.4).set_delay(.5)
		motion.parallel().tween_property(lumi,"position",BANK,.52)
		motion.tween_property(star,"position",BANK+Vector3.UP*.55,.29)
		motion.tween_callback(star.hide)
	elif level == 1:
		motion.tween_property(camera,"fov",camera.fov-4,.52)
		for stitch in lanterns.stitches:
			motion.tween_callback(stitch.show)
			motion.tween_callback(lanterns.play.bind(preload("res://game/audio/stitch.wav")))
			motion.tween_interval(.12)
		motion.tween_callback(reveal_crossing)
		motion.tween_property(bridge,"position",TARGET,.31)
		motion.tween_callback(lanterns.play.bind(preload("res://game/audio/crossing.wav")))
		for i in range(1,11):
			var z := BANK.z-i*.171
			motion.tween_property(lumi,"position",Vector3(.24+sin(z*1.15)*.75,.065+.04*(i%2),z),.105)
	elif level == 2:
		motion.tween_callback(gate_scene.play.bind(gate_scene.LATCH))
		motion.tween_property(camera,"fov",camera.fov-5,.65)
		motion.parallel().tween_property(gates[0],"rotation:z",0.0,.44)
		motion.parallel().tween_property(gates[1],"rotation:z",0.0,.44).set_delay(.14)
		motion.tween_callback(gate_scene.plaque.hide)
		motion.tween_callback(gate_scene.play.bind(gate_scene.HINGE))
		motion.tween_property(gates[0],"rotation:y",1.48,.57)
		motion.parallel().tween_property(gates[1],"rotation:y",-1.48,.57)
		motion.tween_property(lumi,"position",Vector3(-.23,.07,-2.19),.66)
		motion.tween_callback(gate_scene.enter_neighbor)
		motion.tween_property(lumi,"position",Vector3(1.36,.06,-2.49),.74)
		motion.parallel().tween_property(gate_scene.neighbor,"position",gate_scene.VISITOR,.74)
		motion.parallel().tween_property(camera,"fov",camera.fov-9,.74)
		var closeup := camera.transform.looking_at(Vector3(1.3,1.1,-2.25))
		motion.parallel().tween_property(camera,"transform",closeup,.74)
		motion.parallel().tween_property(gate_scene.neighbor,"rotation:z",.13,.3).set_delay(.3)
		motion.tween_property(gate_scene.neighbor,"rotation:z",0.0,.3)
	elif level == 3:
		motion.tween_callback(neighbor_scene.play.bind(preload("res://game/audio/turn.wav")))
		motion.tween_property(neighbor_scene.apron,"position",neighbor_scene.APRON_FOUND,.84)
		motion.parallel().tween_property(neighbor_scene.apron,"rotation:z",-.13,.55)
		motion.parallel().tween_property(camera,"fov",camera.fov-5,.84)
		motion.tween_callback(neighbor_scene.seed_packet.show)
		motion.tween_callback(neighbor_scene.play.bind(preload("res://game/audio/found_apron.wav")))
		motion.tween_property(neighbor_scene.seed_packet,"position:y",neighbor_scene.SEED_FOUND.y,.54)
		motion.parallel().tween_property(gate_scene.neighbor,"rotation:z",.12,.35)
		motion.tween_property(gate_scene.neighbor,"rotation:z",0.0,.34)
	elif level == 4:
		motion.tween_property(camera,"fov",camera.fov-4,.65)
		motion.tween_callback(garden.finish_drop)
		motion.tween_callback(garden.play.bind(preload("res://game/audio/found_apron.wav"),1.16))
		motion.tween_property(lumi,"rotation:z",-.11,.25)
		motion.tween_property(lumi,"rotation:z",0.0,.25)
	elif level == 5:
		motion.tween_callback(well.play.bind(preload("res://game/audio/well_float.wav")))
		motion.tween_property(well.water,"position:y",well.CENTER.y+well.HIGH,1.05)
		motion.parallel().tween_property(well.float_ring,"position:y",well.CENTER.y+well.HIGH+.07,.95).set_delay(.1)
		motion.parallel().tween_method(well.set_bucket,well.LOW,well.HIGH+.12,.85).set_delay(.24)
		motion.parallel().tween_property(camera,"fov",camera.fov-4,1.05)
		motion.tween_callback(well.seeds.show)
		motion.tween_property(well.seeds,"position:y",well.CENTER.y+well.HIGH+.52,.38)
		motion.tween_callback(well.play.bind(preload("res://game/audio/found_apron.wav"),.91))
	elif level == 6:
		motion.tween_callback(flowers.start_bloom)
		motion.tween_callback(flowers.play.bind(preload("res://game/audio/flower_bloom.wav")))
		motion.tween_property(flowers,"bloom_scale",1.0,1.4)
		motion.parallel().tween_property(camera,"fov",camera.fov-4,1.15)
	else:
		motion.tween_property(camera,"fov",camera.fov-2,.56)
		motion.tween_callback(roof.yarn.show)
		motion.tween_callback(roof.play.bind(preload("res://game/audio/found_apron.wav"),1.08))
	motion.tween_callback(finish_step)

func place_trail_stage() -> void:
	walking.stop()
	var step := page.puzzle.cells.size()
	lumi.position = trail.SPOTS[mini(step,2)]+Vector3(1.05,-.015,.61)
	stage_walk_origin = walking.flat(lumi.position)
	trail.sync(mini(step,2) if not solved else step)
	set_view(view)

func choose_house(index: int) -> void:
	if index == 7:
		if page.puzzle.cells.size() == 5: confirm_house()
		return
	var before := page.puzzle.history.size()
	page.puzzle.choose(index)
	if page.puzzle.history.size() != before:
		page.house_feedback = false
		if index < 3: awake.play(preload("res://game/audio/slide.wav"),.91)
		else: awake.play(preload("res://game/audio/paper_tap.wav"),.96+(index-3)*.1)
	refresh()

func confirm_house() -> void:
	if not page.puzzle.solved():
		page.house_feedback = true
		awake.play(preload("res://game/audio/seal_mismatch.wav"))
		refresh()
		return
	prepare_scene_motion()
	page.hide()
	refresh()
	motion = create_tween().set_trans(Tween.TRANS_SINE)
	motion.tween_property(camera,"fov",camera.fov-3,.5)
	for id: int in page.puzzle.cells.slice(1):
		motion.tween_callback(awake.flames[id].show)
		motion.tween_callback(awake.play.bind(preload("res://game/audio/wick.wav"),.88+id*.13))
		motion.tween_interval(.24)
	motion.tween_callback(awake.awaken)
	motion.tween_callback(awake.play.bind(preload("res://game/audio/found_apron.wav"),.94))
	motion.tween_property(gate_scene.neighbor,"rotation:z",-.10,.36)
	motion.tween_property(gate_scene.neighbor,"rotation:z",0.0,.32)
	motion.tween_callback(finish_step)

func trail_route_label() -> String:
	var route := PackedStringArray()
	for side: int in page.puzzle.cells: route.append(str(side+1))
	return " → ".join(route)

func trail_note() -> void:
	var count := page.puzzle.cells.size()
	var heading := "Ngã %d/3" % (count+1) if count < 3 else "Đường đã chọn"
	if count > 0: heading += " · "+trail_route_label()
	say(heading+"\n"+page.puzzle.Trail.NOTE)

func follow_cat(index: int) -> void:
	if busy or solved or menu.visible or index < 0 or index >= page.puzzle.Trail.COUNT: return
	if page.puzzle.cells.size() >= page.puzzle.Trail.COUNT: return
	page.puzzle.choose(index)
	place_trail_stage()
	trail.play(preload("res://game/audio/slide.wav"),.83)
	trail_note()
	refresh()

func confirm_cat_route() -> void:
	if not page.puzzle.solved():
		trail.play(preload("res://game/audio/paper_tap.wav"),.75)
		say("Tuyến %s chưa khớp. Hoàn tác để xem lại các ngã rẽ.\n%s" % [trail_route_label(),page.puzzle.Trail.NOTE])
		return
	prepare_scene_motion()
	trail.sync(page.puzzle.Trail.COUNT)
	refresh()
	motion = create_tween().set_trans(Tween.TRANS_SINE)
	motion.tween_property(lumi,"position",trail.BASKET+Vector3(.73,0,.40),.7)
	motion.tween_callback(trail.reveal_cat)
	motion.tween_callback(trail.play.bind(preload("res://game/audio/cat_call.wav")))
	motion.tween_property(trail.cat,"position:y",trail.BASKET.y+.34,.59)
	motion.tween_callback(finish_step)

func reveal_crossing() -> void:
	bridge.rotation.y = 0
	bridge.position = TARGET - Vector3.UP*.07
	bridge.show()

func finish_step() -> void:
	busy = false
	solved = true
	update_walk_area()
	walking.reframe()
	say(LEVELS[level].end)
	if not progress.mark(LEVELS[level].id):
		say("Không lưu được tiến độ. Hãy kiểm tra tệp lưu.")
		if LEVELS[level].id not in progress.completed:
			progress.completed.append(LEVELS[level].id)
	refresh()

func _unhandled_input(event: InputEvent) -> void:
	if menu.visible:
		if menu.flipping: return
		if event.is_action_pressed("ui_right"):
			menu.flip(1)
		elif event.is_action_pressed("ui_left"):
			menu.flip(-1)
		elif event.is_action_pressed("ui_accept"):
			menu.confirm()
		elif event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.is_pressed() and not event.echo and event.keycode == KEY_M):
			close_book()
		return
	if level == 6 and page.visible and not busy and event is InputEventKey and event.pressed:
		var index: int = page.flower_cursor
		var row := index / FlowerGrid.WIDTH
		var column := index % FlowerGrid.WIDTH
		match event.keycode:
			KEY_UP: row = maxi(0,row-1)
			KEY_DOWN: row = mini(FlowerGrid.HEIGHT-1,row+1)
			KEY_LEFT: column = maxi(0,column-1)
			KEY_RIGHT: column = mini(FlowerGrid.WIDTH-1,column+1)
			KEY_X:
				if not event.echo: choose(FlowerGrid.COUNT)
				return
			KEY_ENTER, KEY_SPACE:
				if not event.echo: choose(index)
				return
		if event.keycode in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
			page.flower_cursor = row*FlowerGrid.WIDTH+column
			page.queue_redraw()
			return
	if event.is_action_pressed("ui_accept"):
		act()
	elif event.is_action_pressed("ui_cancel"):
		undo()
	elif event.is_action_pressed("ui_right") and not page.visible and not busy:
		next_view()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_X:
				if level == 7 and page.puzzle.selected >= 0: choose(6+page.puzzle.selected)
			KEY_H: show_hint()
			KEY_R: restart()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6: choose(event.keycode-KEY_1)
			KEY_7, KEY_8:
				if level == 9: choose(event.keycode-KEY_1)
			KEY_M: open_book()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not page.visible:
		if busy: return
		if solved:
			if gate_scene.visible and gate_scene.neighbor.visible and event.position.distance_to(camera.unproject_position(gate_scene.neighbor.global_position+Vector3.UP*.64)) < 55:
				walking.stop()
				say(LEVELS[level].end)
			else: walking.walk_to(event.position)
			return
		if level == 8:
			var step := page.puzzle.cells.size()
			if step >= page.puzzle.Trail.COUNT: return
			for side in page.puzzle.Trail.COUNT:
				var point := camera.unproject_position(trail.targets[step*page.puzzle.Trail.COUNT+side])
				if event.position.distance_to(point) < 54:
					follow_cat(side)
					return
			walking.walk_to(event.position)
			return
		if level >= 3:
			var npc := camera.unproject_position(gate_scene.neighbor.global_position+Vector3.UP*.59)
			if event.position.distance_to(npc) < 48:
				walking.stop()
				if level == 3: neighbor_scene.set_second_cup()
				say(LEVELS[level].neighbor)
				return
		if level < 2:
			var center := camera.unproject_position(portrait.robin.global_position+Vector3.UP*.32)
			if event.position.distance_to(center) < 46:
				walking.stop()
				portrait.greet()
				say(LEVELS[level].bird)
				return
			for piece in portrait.scraps.get_children() if level == 0 else lanterns.reflections:
				if event.position.distance_to(camera.unproject_position(piece.global_position)) < 32:
					act()
					return
		var targets := [[star],[bridge],gates,[neighbor_scene.garment_rack],[garden.wall],[well.masonry],[flowers.bed,flowers.clue_sheet],[roof.house],[],[awake.cottage]][level] as Array
		var best := 84.0
		var selected := -1
		for i in targets.size():
			var center: Vector3 = targets[i].global_transform * targets[i].get_aabb().get_center()
			var distance: float = event.position.distance_to(camera.unproject_position(center))
			if distance < best:
				selected = i
				best = distance
		if selected >= 0: act()
		else: walking.walk_to(event.position)
