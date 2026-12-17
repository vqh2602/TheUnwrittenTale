extends Control

signal picked(index: int)
const Puzzle = preload("res://systems/puzzle/memory.gd")
const PICTURE = preload("res://game/art/portrait.svg")
const INK := Color("493023")
const RED := Color("a33c26")
const GOLD := Color("ffd669")
const PAPER := Color("fff0cf")
var puzzle := Puzzle.new()
var turn := 0.0:
	set(value):
		turn = value
		queue_redraw()
var lift := 0.0:
	set(value):
		lift = value
		queue_redraw()
var pulse: Tween

func animate_pick() -> void:
	if pulse: pulse.kill()
	lift = 6.0
	pulse = create_tween()
	pulse.tween_property(self,"lift",0.0,.19)

var last_slot := -1
var slot_flash := 0.0:
	set(value):
		slot_flash = value
		queue_redraw()
var slot_tween: Tween

func pulse_slot(index: int) -> void:
	last_slot = index
	if slot_tween: slot_tween.kill()
	slot_flash = 1.0
	slot_tween = create_tween()
	slot_tween.tween_property(self,"slot_flash",0.0,.4)

var story: Dictionary
var slots: Array[Rect2] = []

func _ready() -> void:
	custom_minimum_size = Vector2(824,510)
	set_anchors_and_offsets_preset(PRESET_CENTER)
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BOTH
	hide()

func setup(index: int, data: Dictionary) -> void:
	story = data
	last_slot = -1
	puzzle.start(index)
	slots.clear()
	for i in (4 if index == Puzzle.Kind.SEALS else 6):
		match index:
			Puzzle.Kind.PORTRAIT: slots.append(Rect2(112+(i%3)*201,100+(i/3)*181,198,178))
			Puzzle.Kind.LANTERNS: slots.append(Rect2(58+i*119,132,111,247))
			Puzzle.Kind.SEALS: slots.append(Rect2(78+i*171,228,155,146))
			Puzzle.Kind.SHADOWS: slots.append(Rect2(133+(i%3)*188,348 if i<3 else 413,180,50))
			Puzzle.Kind.POCKETS:
				slots.append(Rect2(45+(i%3)*247,110 if i<3 else 315,240,192 if i<3 else 124))
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		for i in slots.size():
			if slots[i].has_point(event.position):
				picked.emit(i)
				break

func panel(box: Rect2, color: Color, radius := 12) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,box)

func line_of_text(value: String, y: float, font_size := 21, color := INK, x := 412.0) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	draw_string(font,Vector2(x-width/2,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)

func _draw() -> void:
	if story.is_empty(): return
	if turn > 0:
		var width := maxf(.008,absf(cos(PI*turn)))
		draw_set_transform(Vector2(412*(1-width),0),0,Vector2(width,1))
	panel(Rect2(4,9,824,510),Color("291b1980"),24)
	panel(Rect2(0,0,824,510),Color("b68249"),24)
	panel(Rect2(3,3,818,501),PAPER,23)
	if turn >= .5:
		draw_keepsake()
		return
	for side in [1,-1]:
		var x: int = 412+side*230
		draw_line(Vector2(x,36),Vector2(x+side*125,36),Color("b47a44"),2)
		draw_circle(Vector2(x,36),5,RED)
	line_of_text(story.heading,46,31,RED)
	line_of_text(story.rule,81,20)
	match puzzle.kind:
		Puzzle.Kind.PORTRAIT: portrait()
		Puzzle.Kind.LANTERNS: lanterns()
		Puzzle.Kind.SEALS: seals()
		Puzzle.Kind.POCKETS: pockets()
		Puzzle.Kind.SHADOWS: garden_shadows()
	if puzzle.solved():
		panel(Rect2(213,463,398,36),Color("244f41"))
		line_of_text("Ký ức đã trở về",488,20,PAPER)

func portrait() -> void:
	if puzzle.solved():
		draw_texture_rect(PICTURE,Rect2(112,100-lift,600,359),false)
		return
	for i in 6:
		var tile: int = puzzle.cells[i]
		var src := Rect2(tile%3*300,tile/3*270,300,270)
		var box := slots[i]
		if puzzle.selected == i or (lift > 0 and not puzzle.history.is_empty() and puzzle.history.back()[i] != tile):
			box.position.y -= lift
		draw_texture_rect_region(PICTURE,box,src)
		if puzzle.selected == i:
			draw_rect(box,GOLD,false,6)
		else:
			draw_circle(slots[i].position+Vector2(17,17),13,Color("263831ed"))
			line_of_text(str(i+1),slots[i].position.y+23,17,PAPER,slots[i].position.x+17)
	line_of_text("Chọn mảnh thứ hai" if puzzle.selected >= 0 else "Chọn một mảnh tranh",488,19)

func lanterns() -> void:
	panel(Rect2(39,105,746,308),Color("213e41"),19)
	draw_line(Vector2(49,145),Vector2(775,145),Color("cb9862"),4)
	for i in 6:
		var x := slots[i].get_center().x
		var on: bool = puzzle.cells[i] == 1
		var y := 244.0+(i%2)*24
		draw_line(Vector2(x,145),Vector2(x,y+88),Color("e3a355"),4)
		if last_slot >= 0 and absi(last_slot-i) <= 1 and slot_flash > 0:
			draw_arc(Vector2(x,y),59-slot_flash*7,0,TAU,36,Color(1,.93,.68,slot_flash),3,true)
		if on: draw_circle(Vector2(x,y),65,Color("ffbf341a"))
		panel(Rect2(x-33,y-63,66,126),Color("ad5631"),5)
		panel(Rect2(x-46,y-52,92,104),GOLD if on else Color("627575"),29)
		for k in [-1,1]:
			draw_line(Vector2(x+k*28,y-50),Vector2(x+k*28,y+50),Color("4c302858"),3)
		line_of_text(str(i+1),y+10,30,INK if on else PAPER,x)
		line_of_text("Sáng" if on else "Tắt",386,19,GOLD if on else PAPER,x)
	if not puzzle.solved(): line_of_text("%d / 6 đèn sáng" % puzzle.cells.count(1),460,23,RED)

func seals() -> void:
	for i in 2: line_of_text(story.clues[i],132+39*i,23)
	for i in 4:
		var x := slots[i].get_center().x
		var pos := puzzle.cells.find(i)
		var color := RED if pos >= 0 else Color("245346")
		panel(slots[i],color)
		if last_slot == i and slot_flash > 0:
			draw_rect(slots[i].grow(-4),Color(1,.89,.58,slot_flash),false,3,true)
		var center := Vector2(x,283)
		match i:
			0:
				var outline := PackedVector2Array()
				for j in 10:
					outline.append(center+Vector2.UP.rotated(j*PI/5)*(38 if j%2==0 else 17))
				draw_colored_polygon(outline,GOLD)
			1:
				draw_circle(center+Vector2(0,28),7,GOLD)
				draw_circle(center+Vector2(0,-25),7,GOLD)
				panel(Rect2(x-24,260,48,47),GOLD,21)
				draw_colored_polygon(PackedVector2Array([center+Vector2(-22,-7),center+Vector2(22,-7),center+Vector2(34,22),center+Vector2(-34,22)]),GOLD)
			2:
				draw_colored_polygon(PackedVector2Array([center+Vector2(-25,26),center+Vector2(-27,-5),center+Vector2(-10,-24),center+Vector2(30,-34),center+Vector2(21,7),center+Vector2(4,24)]),GOLD)
				draw_line(center+Vector2(-25,26),center+Vector2(15,-18),color,3)
			3:
				draw_circle(center,33,GOLD)
				draw_circle(center+Vector2(14,-9),29,color)
		line_of_text("%d   %s" % [i+1,Puzzle.SEALS[i]],351,20,PAPER,x)
		line_of_text(str(pos+1) if pos >= 0 else "–",410,23,RED,x)
	if puzzle.cells.size() == 4 and not puzzle.solved():
		line_of_text("Chưa khớp lời hẹn. Rút một dấu để sửa.",466,21,RED)
	else:
		var names := PackedStringArray()
		for i in puzzle.cells: names.append(Puzzle.SEALS[i])
		line_of_text("   →   ".join(names) if names.size() else "Chọn dấu đầu tiên",466,23)

func draw_keepsake() -> void:
	panel(Rect2(103,74,618,362),Color("bc884c"),10)
	panel(Rect2(106,77,612,356),Color("f6dfae"),9)
	draw_rect(Rect2(121,92,582,326),Color("c9965b"),false,2)
	line_of_text(story.inscription,148,22)
	line_of_text("Lumi",242,82,RED)
	for i in 6:
		var x := 197.0+i*86
		var y := 307.0+sin(i*PI/5)*25
		if i < 5:
			draw_line(Vector2(x,y-35),Vector2(x+86,272+sin((i+1)*PI/5)*25),INK,2,true)
		draw_line(Vector2(x,y-35),Vector2(x,y+48),RED,3)
		panel(Rect2(x-15,y-32,30,64),INK,4)
		panel(Rect2(x-25,y-25,50,50),RED,15)
		panel(Rect2(x-15,y-25,30,50),Color("e98b3b"),14)
		panel(Rect2(x-6,y-25,12,50),GOLD,6)

func pockets() -> void:
	for i in 3:
		var box := slots[i]
		var x := box.get_center().x
		panel(box,Color("ead7b3"))
		if puzzle.selected == i or (last_slot == i and slot_flash > 0):
			draw_rect(box.grow(-3),RED,false,3,true)
		line_of_text("%d  %s" % [i+1,story.garments[i]],139,20,INK,x)
		var center := Vector2(x,192)
		var outline := PackedVector2Array()
		var points := [
			[Vector2(-21,-32),Vector2(-45,-22),Vector2(-52,14),Vector2(-34,22),Vector2(-25,5),Vector2(-25,36),Vector2(25,36),Vector2(25,5),Vector2(34,22),Vector2(52,14),Vector2(45,-22),Vector2(21,-32),Vector2(0,-18)],
			[Vector2(-15,-35),Vector2(-21,-8),Vector2(-42,32),Vector2(0,38),Vector2(42,32),Vector2(21,-8),Vector2(15,-35)],
			[Vector2(-24,-35),Vector2(-42,-28),Vector2(-33,-5),Vector2(-34,34),Vector2(34,34),Vector2(33,-5),Vector2(42,-28),Vector2(24,-35),Vector2(0,-5)]
		]
		for point: Vector2 in points[i]:
			outline.append(center+point)
		draw_colored_polygon(outline,[Color("496b67"),Color("a45836"),Color("72634a")][i])
		draw_rect(Rect2(center+Vector2(-13,3),Vector2(26,19)),Color("d7b784"),false,2)
		draw_rect(Rect2(center+Vector2(8,-22),Vector2(12,8)),PAPER)
		line_of_text("  ·  ".join(story.contents[i]),252,19,INK,x)
		var who: int = puzzle.cells[i]
		line_of_text("Chưa ghép" if who < 0 else story.owners[who],281,17,RED,x)
		var role := slots[i+3]
		panel(role,Color("294d41"))
		line_of_text("%d  %s" % [i+4,story.owners[i]],349,20,PAPER,x)
		var clue: String = story.clues[i]
		var words := clue.split(" ")
		var split := 0
		var length := 0
		while split < words.size() and length+words[split].length() <= 23:
			length += words[split].length()+1
			split += 1
		line_of_text(" ".join(words.slice(0,split)),381,17,PAPER,x)
		line_of_text(" ".join(words.slice(split)),404,17,PAPER,x)
	if not puzzle.cells.has(-1) and not puzzle.solved():
		line_of_text("Có cặp chưa khớp lời kể. Chọn lại áo để sửa.",473,20,RED)
	elif not puzzle.solved():
		line_of_text("Chọn một chiếc áo" if puzzle.selected < 0 else "Ai đã để những món này trong túi?",473,20,INK)

func garden_shadows() -> void:
	const Garden = preload("res://game/garden_scene.gd")
	panel(Rect2(232,109,360,226),Color("e8c895"))
	for i in 3:
		var plant: int = puzzle.cells[i]
		var points := Garden.silhouette(plant,i,puzzle.cells[plant+3] == 1)
		for j in points.size():
			points[j] = Vector2(412,250)+Vector2(points[j].x,-points[j].y)*92
		draw_colored_polygon(points,Color("5b6050"))
		var x := slots[i].get_center().x
		panel(slots[i],RED if puzzle.selected == i else Color("31564a"))
		line_of_text("%d   Chậu %d" % [i+1,i+1],380,20,PAPER,x)
		panel(slots[i+3],Color("e6c899"))
		line_of_text("%d   Xoay lá" % (i+4),446,20,INK,x)
	if not puzzle.solved():
		line_of_text("Chọn chậu thứ hai" if puzzle.selected >= 0 else "Ghép ba bóng thành một giọt nước",486,19,INK)
