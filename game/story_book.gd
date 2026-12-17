extends Control

signal selected_level(index: int)
signal closed
signal turned

const CHAPTERS = preload("res://game/chapter.gd").CHAPTERS
const LEVELS = preload("res://game/chapter.gd").LEVELS
const PaperButton = preload("res://game/paper_button.gd")
const INK := Color("374c39")
const BRICK := Color("983e2c")
var entries: Array[Button] = []
var heading := Label.new()
var story := Label.new()
var chapter := Label.new()
var back := Button.new()
var action := PaperButton.new(PaperButton.Mark.ACTION,"","",confirm)
var selected := 0
var completed: Array[String]
var current := 0
var next := 0
var chapter_index := 0
var previous := Button.new()
var forward := Button.new()
var leaf := Control.new()
var flipping := false
var direction := 1
var phase := 0.0
var swipe_start := Vector2.ZERO
var tracking := false

func _ready() -> void:
	hide()
	size = Vector2(956,492)
	pivot_offset = size/2
	for label in [chapter,heading,story]:
		add_child(label)
		label.add_theme_color_override("font_color",INK)
		label.add_theme_font_size_override("font_size",28 if label != story else 19)
	for label in [chapter,heading,story]:
		label.mouse_filter = MOUSE_FILTER_IGNORE
	chapter.position = Vector2(60,86)
	heading.position = Vector2(520,86)
	story.position = Vector2(520,154)
	story.size = Vector2(375,200)
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.add_theme_constant_override("line_spacing",1)
	for i in LEVELS.size():
		var entry := Button.new()
		text_button(entry,Vector2(50,130+i*29),Vector2(378,29))
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry.pressed.connect(turn.bind(i))
		entries.append(entry)
	text_button(previous,Vector2(25,435),Vector2(207,42))
	previous.text = "‹  Chương trước"
	previous.pressed.connect(flip.bind(-1))
	text_button(forward,Vector2(735,389),Vector2(198,64))
	forward.text = "Chương sau  ›"
	forward.pressed.connect(flip.bind(1))
	text_button(back,Vector2(235,435),Vector2(201,42))
	back.text = "Đóng sách"
	back.pressed.connect(closed.emit)
	add_child(action)
	action.position = Vector2(520,392)
	add_child(leaf)
	leaf.size = size
	leaf.draw.connect(draw_leaf)
	leaf.hide()

func text_button(button: Button, at: Vector2, extent: Vector2) -> void:
	add_child(button)
	button.position = at
	button.size = extent
	button.focus_mode = FOCUS_NONE
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size",21)
	for state in ["normal","hover","pressed","disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("dcc49088") if state in ["hover","pressed"] else Color.TRANSPARENT
		style.content_margin_left = 10
		style.set_corner_radius_all(8)
		button.add_theme_stylebox_override(state,style)
		button.add_theme_color_override("font_"+("" if state == "normal" else state+"_")+"color",Color("887c65") if state == "disabled" else INK)

func open(index: int, done: Array[String], frontier: int) -> void:
	current = index
	completed = done
	next = frontier
	for i in entries.size():
		entries[i].disabled = i > next
		var suffix := "   ✓" if LEVELS[i].id in done else ("   ·   Khóa" if i > next else "")
		entries[i].text = "%02d     %s%s" % [i+1,LEVELS[i].title,suffix]
	selected = index
	display_chapter(0)
	show()

func display_chapter(index: int) -> void:
	chapter_index = index
	var data: Array = CHAPTERS[index]
	chapter.text = data[1]
	chapter.add_theme_font_size_override("font_size",25 if chapter.text.length() > 21 else 28)
	previous.visible = index > 0
	forward.visible = index < CHAPTERS.size()-1
	for entry in entries:
		entry.visible = index == 0
	action.visible = index == 0
	if index == 0:
		preview(selected)
	else:
		heading.text = "Chưa mở"
		story.text = data[2]
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			tracking = true
			swipe_start = event.position
		elif tracking:
			tracking = false
			var delta: Vector2 = event.position - swipe_start
			if absf(delta.x) > 70 and absf(delta.x) > absf(delta.y):
				flip(1 if delta.x < 0 else -1)
		accept_event()

func flip(step: int) -> void:
	var target := chapter_index + step
	if flipping or target < 0 or target >= CHAPTERS.size(): return
	turned.emit()
	flipping = true
	direction = step
	phase = 0
	leaf.show()
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(animate_leaf,0.0,1.0,.54)
	await tween.finished
	leaf.hide()
	flipping = false

func animate_leaf(value: float) -> void:
	if phase < .5 and value >= .5:
		display_chapter(chapter_index+direction)
	phase = value
	leaf.queue_redraw()

func draw_leaf() -> void:
	# Project a curved sheet in strips around the binding.
	var angle := phase*PI
	var lift := sin(angle)
	var edge := Vector2(478,0)
	for i in range(1,33):
		var u := i/32.0
		var bend := angle + .37*lift*(1-u)
		var point := Vector2(478+direction*478*u*cos(bend),-32*u*sin(bend))
		var tint := .98-.18*lift*(1-u)-.06*sin(u*PI)
		leaf.draw_colored_polygon([edge,point,Vector2(point.x,492-point.y),Vector2(edge.x,492-edge.y)],Color("fff1cd")*Color(tint,tint,tint,1))
		edge = point
	leaf.draw_line(edge,Vector2(edge.x,492-edge.y),Color("b58855"),2,true)

func turn(index: int) -> void:
	turned.emit()
	preview(index)

func preview(index: int) -> void:
	selected = index
	var data: Dictionary = LEVELS[index]
	var done: bool = data.id in completed
	heading.text = data.title
	story.text = data.recap if done else data.intro
	action.text = "Chơi lại" if done else ("Tiếp tục" if current == index else "Đi tiếp")
	action.accessibility_name = action.text
	action.reset_size()
	queue_redraw()

func confirm() -> void:
	if not flipping and chapter_index == 0:
		selected_level.emit(selected)

func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(-size*3,size*7),Color("10251c77"))
	for i in 3:
		var cover := StyleBoxFlat.new()
		cover.bg_color = [Color("743324"),Color("c79c61"),Color("fff0cc")][i]
		cover.set_corner_radius_all(17)
		draw_style_box(cover,Rect2(Vector2.ZERO,size).grow(10-i*5))
	for i in 23:
		draw_line(Vector2(478,0),Vector2(478,492),Color("78482008"),2.0*(23-i))
	if chapter_index == 0:
		draw_rect(Rect2(49,130+selected*29,378,29),Color("e8d5a6"))
		draw_rect(Rect2(49,130+selected*29,5,29),BRICK)
	else:
		draw_string(font,Vector2(0,294),CHAPTERS[chapter_index][0],HORIZONTAL_ALIGNMENT_CENTER,478,96,Color("c5a06a"))
		for x in [110,368]:
			draw_colored_polygon([Vector2(x,240),Vector2(x+8,260),Vector2(x,280),Vector2(x-8,260)],BRICK)
	for x in [60,520]:
		draw_line(Vector2(x,131),Vector2(x+369,131),Color("c59b62"),1.5)
	draw_string(font,Vector2(60,63),"CHƯƠNG  "+CHAPTERS[chapter_index][0],HORIZONTAL_ALIGNMENT_LEFT,-1,17,BRICK)
	var label := "KÝ ỨC" if LEVELS[selected].id in completed else "ĐƯỜNG PHÍA TRƯỚC"
	var caption := "%s    ·    %02d" % [label,selected+1] if chapter_index == 0 else "LỜI DẪN"
	draw_string(font,Vector2(520,63),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,17,BRICK)
	draw_colored_polygon([Vector2(856,-5),Vector2(892,-5),Vector2(892,82),Vector2(874,68),Vector2(856,82)],BRICK)
