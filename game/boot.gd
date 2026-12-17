extends Control

signal opened(village: Node3D)

const SCENE := "res://content/chapters/ch01/levels/l001.tscn"
const GOLD := Color("e3b969")
const CREAM := Color("ffedc9")
var save_path := ""
var elapsed := 0.0
var status_text := "Đang tải ngôi làng…"
var failed := false
var begin: Button
signal accepted

func _ready() -> void:
	await get_tree().process_frame
	$"../../Opening".play()
	if ResourceLoader.load_threaded_request(SCENE, "PackedScene") != OK:
		load_error()
		return
	while true:
		match ResourceLoader.load_threaded_get_status(SCENE):
			ResourceLoader.THREAD_LOAD_LOADED:
				break
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				await get_tree().process_frame
			_:
				load_error()
				return

	var scene := ResourceLoader.load_threaded_get(SCENE) as PackedScene
	if not scene:
		load_error()
		return
	var village = scene.instantiate()
	if not save_path.is_empty():
		village.set("save_path",save_path)
	status_text = "Đang mở sách…"
	while elapsed < 0.95:
		await get_tree().process_frame
	village.process_mode = Node.PROCESS_MODE_DISABLED
	get_parent().get_parent().add_child(village)
	await get_tree().process_frame
	if not village.progress.intro_seen:
		show_intro()
		await accepted
		begin.disabled = true
		village.tap.play()
		if not village.progress.acknowledge_intro():
			push_warning("Unable to save prologue progress")
	var reveal := create_tween().set_trans(Tween.TRANS_SINE)
	reveal.tween_property(self,"modulate:a",0.0,.45)
	await reveal.finished
	hide()
	village.process_mode = Node.PROCESS_MODE_INHERIT
	get_parent().queue_free()
	opened.emit(village)

func show_intro() -> void:
	var paper := preload("res://game/paper_button.gd")
	begin = paper.new(paper.Mark.ACTION,"Bắt đầu","Bắt đầu hành trình",accepted.emit)
	add_child(begin)
	begin.set_anchors_and_offsets_preset(PRESET_CENTER)
	begin.grow_horizontal = GROW_DIRECTION_BOTH
	begin.grow_vertical = GROW_DIRECTION_BOTH
	begin.position.y += 252
	var story := Label.new()
	story.name = "Prologue"
	add_child(story)
	story.text = preload("res://game/chapter.gd").PROLOGUE
	story.add_theme_font_size_override("font_size",24)
	story.add_theme_color_override("font_color",CREAM)
	story.add_theme_constant_override("line_spacing",4)
	story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.set_anchors_and_offsets_preset(PRESET_CENTER)
	story.offset_left = -397
	story.offset_right = 397
	story.offset_top = -154
	queue_redraw()
	set_process(false)

func load_error() -> void:
	failed = true
	status_text = "Không tải được ngôi làng. Hãy mở lại trò chơi."
	push_error("Cannot load " + SCENE)
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _input(event: InputEvent) -> void:
	if begin:
		if not begin.disabled and event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			accepted.emit()
		return
	if not failed and (event.is_action_pressed("ui_accept") or
			(event is InputEventMouseButton and event.pressed) or
			(event is InputEventScreenTouch and event.pressed)):
		elapsed = maxf(elapsed,1.0)
		get_viewport().set_input_as_handled()

func star(at: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(at + Vector2.RIGHT.rotated(i*PI/4) * radius * (1.0 if i%2 == 0 else .32))
	draw_colored_polygon(points,GOLD)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("203e34"))
	for margin in [25,31]:
		draw_rect(Rect2(Vector2.ZERO,size).grow(-margin),Color("ac965c"),false,1.0,true)
	for x in [28,size.x-28]:
		for y in [28,size.y-28]:
			star(Vector2(x,y),14)
	var center := size*.5
	if begin:
		star(center-Vector2(0,269),18)
		draw_string(ThemeDB.fallback_font,center-Vector2(480,193),"Ngày tiếng chuông im bặt",HORIZONTAL_ALIGNMENT_CENTER,960,40,GOLD)
		return
	var spread := smoothstep(0,.68,elapsed)
	draw_set_transform(center + Vector2(0,-50))
	for side in [-1,1]:
		var w: float = side * lerpf(15,107,spread)
		for layer in 3:
			var y := 12 - layer*6
			var page := PackedVector2Array([Vector2(0,y),Vector2(w*.28,y-12),
				Vector2(w*.66,y-16),Vector2(w,y-15),Vector2(w,y-113),
				Vector2(w*.65,y-115),Vector2(w*.28,y-110),Vector2(0,y-98)])
			draw_colored_polygon(page,[Color("a34431"),GOLD,CREAM][layer])
		for row in 4:
			var y := -81+row*16
			draw_polyline(PackedVector2Array([Vector2(w*.18,y),Vector2(w*.49,y-6),
				Vector2(w*.83,y-7)]),Color("caa976"),2,true)
		star(Vector2(side*63,-136),6+2*sin(elapsed*5))
	draw_line(Vector2(0,-98),Vector2.ZERO,Color("cbab78"),3,true)
	star(Vector2(0,-108-49*spread),21+3*sin(elapsed*5))
	draw_string(ThemeDB.fallback_font,Vector2(-400,94),"The Unwritten Tale",HORIZONTAL_ALIGNMENT_CENTER,800,54,CREAM)
	draw_string(ThemeDB.fallback_font,Vector2(-400,151),status_text,HORIZONTAL_ALIGNMENT_CENTER,800,22,GOLD)
