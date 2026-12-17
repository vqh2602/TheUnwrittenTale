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

const FlowerGrid = preload("res://systems/puzzle/flower_grid.gd")
var flower_cursor := 0
var mark_empty := false
var direct_pressed := -1
var direct_pointer := Vector2.ZERO
var water_source := -1
var water_feedback := false
var roof_feedback := false
var house_feedback := false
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
	flower_cursor = 0
	mark_empty = false
	clear_direct_selection()
	puzzle.start(index)
	slots.clear()
	var count := 4 if index == Puzzle.Kind.SEALS else 6
	if index == Puzzle.Kind.WATER: count = 4
	if index == Puzzle.Kind.ROOF: count = 9
	if index == Puzzle.Kind.HOUSE: count = 8
	if index == Puzzle.Kind.FLOWERS: count = FlowerGrid.COUNT+1
	for i in count:
		match index:
			Puzzle.Kind.PORTRAIT: slots.append(Rect2(112+(i%3)*201,100+(i/3)*181,198,178))
			Puzzle.Kind.LANTERNS: slots.append(Rect2(58+i*119,132,111,247))
			Puzzle.Kind.SEALS: slots.append(Rect2(78+i*171,228,155,146))
			Puzzle.Kind.FLOWERS:
				if i == FlowerGrid.COUNT: slots.append(Rect2(590,243,191,59))
				else: slots.append(Rect2(198+(i%7)*49,164+(i/7)*49,46,46))
			Puzzle.Kind.ROOF:
				var position := [1,2,0][i%3] as int if i < 3 or i >= 6 else i%3
				if i < 3: slots.append(Rect2(153+position*177,321,119,121))
				elif i < 6: slots.append(Rect2(153+position*177,146,165,148))
				else: slots.append(Rect2(281+position*177,347,42,53))
			Puzzle.Kind.HOUSE:
				if i < 3: slots.append(Rect2(38+i*88,226,82,106))
				elif i < 7: slots.append(Rect2(310+(i-3)*117,354,107,81))
				else: slots.append(Rect2(56,389,216,55))
			Puzzle.Kind.WATER: slots.append([Rect2(230,211,146,218),Rect2(440,147,146,282),Rect2(40,196,147,190),Rect2(628,242,150,145)][i])
			Puzzle.Kind.SHADOWS: slots.append(Rect2(238+(i%3)*119,387 if i<3 else 294,109,65 if i<3 else 93))
			Puzzle.Kind.POCKETS:
				slots.append(Rect2(45+(i%3)*247,110 if i<3 else 315,240,192 if i<3 else 124))
	queue_redraw()

func clear_direct_selection() -> void:
	direct_pressed = -1
	water_source = -1
	water_feedback = false
	roof_feedback = false
	house_feedback = false

func slot_at(point: Vector2) -> int:
	for i in slots.size():
		if slots[i].has_point(point): return i
	return -1

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and direct_pressed >= 0:
		direct_pointer = event.position
		queue_redraw()
		return
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT): return
	accept_event()
	var slot := slot_at(event.position)
	if puzzle.kind in [Puzzle.Kind.WATER,Puzzle.Kind.SHADOWS,Puzzle.Kind.ROOF]:
		if puzzle.solved():
			clear_direct_selection()
			return
		if event.pressed:
			direct_pressed = slot
			direct_pointer = event.position
			queue_redraw()
		else:
			if direct_pressed >= 0 and slot >= 0:
				if puzzle.kind == Puzzle.Kind.WATER: use_water_objects(direct_pressed,slot)
				elif puzzle.kind == Puzzle.Kind.ROOF:
					if direct_pressed < 3 and slot in [3,4,5] and not puzzle.cells[direct_pressed]:
						puzzle.selected = direct_pressed
						picked.emit(slot)
					elif direct_pressed == slot: picked.emit(slot)
				elif direct_pressed < 3 and slot < 3 and direct_pressed != slot:
					if puzzle.selected != direct_pressed: puzzle.selected = direct_pressed
					picked.emit(slot)
				elif direct_pressed == slot: picked.emit(slot)
			direct_pressed = -1
			queue_redraw()
	elif event.pressed and slot >= 0:
		picked.emit(slot)

func use_water_objects(origin: int, target: int) -> void:
	if puzzle.solved(): return
	water_feedback = false
	if origin != target:
		water_source = origin
	elif origin == water_source:
		water_source = -1
		queue_redraw()
		return
	elif water_source < 0:
		if origin != 3: water_source = origin
		queue_redraw()
		return
	var action := water_action(water_source,target)
	if action >= 0:
		water_source = -1
		picked.emit(action)
	elif target != 3:
		water_source = target
	queue_redraw()

func water_action(source: int, target: int) -> int:
	if source == 2 and target in [0,1]: return target
	if source in [0,1]:
		if target == 3: return source+2
		if target in [0,1] and target != source: return source+4
	return -1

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
		Puzzle.Kind.WATER: water_jugs()
		Puzzle.Kind.FLOWERS: flower_board()
		Puzzle.Kind.ROOF: roof_board()
		Puzzle.Kind.HOUSE: house_board()
	if direct_pressed >= 0 and direct_pressed < slots.size():
		var origin := slots[direct_pressed].get_center()
		if origin.distance_to(direct_pointer) > 26:
			draw_line(origin,direct_pointer,RED,2,true)
			draw_circle(direct_pointer,7,GOLD,true,-1,true)
	if puzzle.solved() and puzzle.kind != Puzzle.Kind.HOUSE:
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
	panel(Rect2(227,101,370,187),Color("e8c895"))
	for i in 3:
		var plant: int = puzzle.cells[i]
		var turned: bool = puzzle.cells[plant+3] == 1
		var points := Garden.silhouette(plant,i,turned)
		for j in points.size():
			points[j] = Vector2(412,222)+Vector2(points[j].x,-points[j].y)*85
		draw_colored_polygon(points,Color("5b6050"))
		var x := slots[i].get_center().x
		var leaf := PackedVector2Array()
		for point in Garden.silhouette(plant,1,turned):
			leaf.append(Vector2(x+point.x*52,356-point.y*43))
		draw_line(Vector2(x,344),Vector2(x,403),Color("5d7649"),4,true)
		draw_colored_polygon(leaf,[Color("68834f"),Color("839c5c"),Color("4c7061")][plant])
		draw_colored_polygon(PackedVector2Array([Vector2(x-40,390),Vector2(x+40,390),
			Vector2(x+30,438),Vector2(x-30,438)]),RED if puzzle.selected == i else Color("a76f49"))
		draw_line(Vector2(x-43,391),Vector2(x+43,391),Color("704d35"),6,true)
		line_of_text(str(i+1),421,20,PAPER,x)
		line_of_text("↻",369,27,INK,x+35)
	if not puzzle.solved():
		line_of_text("Chạm chậu đích để đổi chỗ" if puzzle.selected >= 0 else "Kéo chậu để đổi chỗ · Chạm lá để xoay",480,21,INK)

func water_jugs() -> void:
	for i in slots.size():
		var box := slots[i]
		var origin := direct_pressed if direct_pressed >= 0 else water_source
		var action := water_action(origin,i)
		var amount := Vector2i(puzzle.cells[0],puzzle.cells[1])
		var enabled := action >= 0 and Puzzle.water_move(amount,action) != amount
		if i == water_source or enabled:
			panel(box,Color("e9cf9c") if i == water_source else Color("f6e4bb"))
			if enabled: draw_rect(box.grow(-3),Color("9f824d"),false,2,true)
	for i in 2:
		var capacity := 3 if i == 0 else 5
		var amount: int = puzzle.cells[i]
		var x := slots[i].get_center().x
		var height := capacity*37.0
		var box := Rect2(x-53,371-height,106,height)
		draw_arc(Vector2(box.end.x+8,box.position.y+46),27,-PI/2,PI/2,20,INK,7,true)
		panel(box.grow(4),Color("946847"),8)
		panel(box,Color("ddc08e"),5)
		if amount > 0:
			draw_rect(Rect2(x-51,371-amount*37,102,amount*37),Color("4e9894"))
		for mark in range(1,capacity+1):
			var y := 371.0-mark*37
			draw_line(Vector2(x+32,y),Vector2(x+52,y),INK,2,true)
			if i == 1 and mark == 4:
				draw_line(Vector2(x-44,y),Vector2(x+31,y),RED,2,true)
				line_of_text("4",y-6,17,RED,x)
		line_of_text("%d / %d cốc" % [amount,capacity],409,24,INK,x)
	var source := slots[2].get_center()
	draw_polyline(PackedVector2Array([source+Vector2(-33,20),source+Vector2(-33,-26),
		source+Vector2(21,-26),source+Vector2(21,-8)]),Color("6e674f"),13,true)
	draw_line(source+Vector2(-15,-41),source+Vector2(8,-41),RED,8,true)
	draw_line(source+Vector2(-4,-41),source+Vector2(-4,-27),RED,6,true)
	for i in 3: draw_circle(source+Vector2(21,7+i*12),3,Color("4e9894"),true,-1,true)
	line_of_text("Vòi nước",source.y+63,22,INK,source.x)
	var drain := slots[3].get_center()
	draw_circle(drain,33,Color("8b7966"),true,-1,true)
	draw_circle(drain,28,Color("bca484"),true,-1,true)
	for i in range(-2,3):
		var x := i*8.0
		var y := sqrt(23*23-x*x)
		draw_line(drain+Vector2(x,-y),drain+Vector2(x,y),INK,3,true)
	line_of_text("Thoát nước",drain.y+59,22,INK,drain.x)
	if not puzzle.solved():
		var instruction := "Kéo từ vòi vào bình để múc đầy"
		if puzzle.cells[0]+puzzle.cells[1] > 0:
			instruction = "Kéo sang bình kia để rót · Kéo tới chỗ thoát để đổ bỏ"
		if water_source == 2: instruction = "Chọn chiếc bình muốn múc đầy"
		if water_source in [0,1]:
			instruction = "Chọn bình kia để rót hoặc chọn chỗ thoát nước"
			if puzzle.cells[water_source] == 0: instruction = "Bình đang trống. Chọn vòi nước để múc."
		if water_feedback: instruction = "Mực nước giữ nguyên. Thử chọn nguồn hoặc đích khác."
		line_of_text(instruction,475,20,RED if water_feedback else INK)

func flower_board() -> void:
	for row in FlowerGrid.HEIGHT:
		var counts := PackedStringArray()
		for run in FlowerGrid.clues(true,row): counts.append(str(run))
		line_of_text("  ".join(counts),194+row*49,22,INK,142)
	for column in FlowerGrid.WIDTH:
		var counts := FlowerGrid.clues(false,column)
		for i in counts.size():
			line_of_text(str(counts[i]),149-(counts.size()-1-i)*23,22,INK,221+column*49)
	for i in FlowerGrid.COUNT:
		var box := slots[i]
		var center := box.get_center()
		var state: int = puzzle.cells[i]
		panel(box,Color("758c57") if state == FlowerGrid.SEEDED else Color("e7cfa4"),4)
		if state == FlowerGrid.SEEDED:
			for petal in 5:
				draw_circle(center+Vector2.RIGHT.rotated(TAU*petal/5)*7,5,PAPER,true,-1,true)
			draw_circle(center,4,GOLD,true,-1,true)
		elif state == FlowerGrid.EMPTY:
			draw_line(center-Vector2(7,7),center+Vector2(7,7),RED,2,true)
			draw_line(center+Vector2(-7,7),center+Vector2(7,-7),RED,2,true)
		if flower_cursor == i: draw_rect(box.grow(-2),Color("79452e"),false,2,true)
	panel(slots[FlowerGrid.COUNT],Color("31564a"),10)
	line_of_text("Chế độ gieo" if not mark_empty else "Đánh dấu ô trống",280,19,PAPER,686)
	line_of_text("Chạm để đổi chế độ",327,17,INK,686)
	line_of_text("Ô được chọn",378,17,INK,686)
	line_of_text("Hàng %d · Cột %d" % [flower_cursor/7+1,flower_cursor%7+1],405,21,RED,686)

func roof_paper(index: int, flipped: bool, center: Vector2, tint: Color) -> void:
	var outline := PackedVector2Array()
	for point in Puzzle.Roof.shape(index,flipped):
		outline.append(center+Vector2(point.x,-point.y)*260)
	draw_colored_polygon(outline,tint)
	var lean := -1.0 if flipped else 1.0
	for parallel in [-12,0,12]:
		var start := center + Vector2(-21*lean,14+parallel)
		var finish := center + Vector2(20*lean,-11+parallel)
		draw_line(start,finish,Color("d3936b"),2,true)

func roof_board() -> void:
	panel(Rect2(118,126,588,181),Color("a95c43"))
	for i in 3:
		var socket := slots[i+3]
		var piece := slots[i]
		var done: bool = puzzle.cells[i] == 1
		roof_paper(i,false,socket.get_center(),Color("9c4a34") if done else Color("523a2d"))
		draw_rect(socket.grow(-2),Color("c98561"),false,1,true)
		if done: continue
		panel(piece,Color("e9cf9e") if puzzle.selected == i else Color("f4e3bd"))
		if puzzle.selected == i: draw_rect(piece.grow(-2),RED,false,2,true)
		roof_paper(i,puzzle.cells[i+3] == 1,piece.get_center(),Color("ae6045"))
		line_of_text(str(i+1),piece.end.y+13,17,INK,piece.get_center().x)
		panel(slots[i+6],Color("d7b47f"),8)
		line_of_text("↻",380,27,INK,slots[i+6].get_center().x)
	if not puzzle.solved():
		var instruction := "Chạm một miếng rồi chạm lên mái cũng được"
		if puzzle.selected >= 0: instruction = "Chọn lỗ có mép và vân khớp với miếng đang cầm"
		if roof_feedback: instruction = "Mép hoặc đường vân chưa khớp. Thử lật miếng vá."
		line_of_text(instruction,484,20,RED if roof_feedback else INK)

func house_symbol(id: int, center: Vector2, ink: Color, cut := false) -> void:
	match id:
		Puzzle.House.MOON:
			var outline := PackedVector2Array()
			for i in 15:
				outline.append(center+Vector2.UP.rotated(PI*.13-i*PI*.112)*18)
			outline.append_array(PackedVector2Array([center+Vector2(5,10),center+Vector2(-2,0),center+Vector2(1,-9)]))
			draw_colored_polygon(outline,ink)
		Puzzle.House.STAR:
			var outline := PackedVector2Array()
			for i in 10: outline.append(center+Vector2.UP.rotated(i*PI*.2)*(18 if i%2==0 else 8))
			draw_colored_polygon(outline,ink)
		Puzzle.House.LEAF:
			draw_colored_polygon(PackedVector2Array([center+Vector2(-16,15),center+Vector2(-12,-4),
				center+Vector2(1,-14),center+Vector2(17,-17),center+Vector2(13,1),center+Vector2(4,13)]),ink)
		_:
			draw_colored_polygon(PackedVector2Array([center+Vector2(-17,9),center+Vector2(-10,-9),
				center+Vector2(-5,-15),center+Vector2(5,-15),center+Vector2(10,-9),center+Vector2(17,9)]),ink)
			draw_circle(center+Vector2(0,15),3,ink)
	if cut:
		draw_polyline(PackedVector2Array([center+Vector2(-20,15),center+Vector2(-13,21),
			center+Vector2(-8,13)]),RED,3.5,true)

func house_board() -> void:
	const House = preload("res://systems/puzzle/house_logic.gd")
	line_of_text("Vòng cổ mèo",132,21,INK,166)
	draw_circle(Vector2(166,173),29,Color("d4a65f"),true,-1,true)
	house_symbol(House.COLLAR_GLYPH,Vector2(166,172),INK,true)
	line_of_text("So hình và vết khía",214,16,INK,166)
	for i in 3:
		var box := slots[i]
		panel(box,Color("e9c78b") if puzzle.cells[0] == i else Color("f2dfb6"),8)
		var x := box.get_center().x
		draw_colored_polygon(PackedVector2Array([Vector2(x-28,box.position.y+26),
			Vector2(x+28,box.position.y+26),Vector2(x+20,box.end.y-14),Vector2(x-20,box.end.y-14)]),Color("bb8653"))
		house_symbol(House.POT_GLYPHS[i],Vector2(x,box.get_center().y+5),INK,House.POT_NOTCHED[i])
		if puzzle.cells[0] == i: draw_rect(box.grow(-2),RED,false,2,true)
	panel(Rect2(304,112,477,221),Color("e8d5a9"),12)
	line_of_text("Từ gốc tới ngọn, hai đèn bật liền nhau",140,19,INK,542)
	if puzzle.cells[0] >= 0:
		var pairs: Array = House.SHADOWS[puzzle.cells[0]]
		var x := 412.0
		for pair: Array in pairs:
			draw_colored_polygon(PackedVector2Array([Vector2(x-73,252),Vector2(x-53,194),
				Vector2(x+12,169),Vector2(x+88,179),Vector2(x+65,235),Vector2(x+11,254)]),Color("4f6451"))
			house_symbol(pair[0],Vector2(x-43,223),PAPER)
			house_symbol(pair[1],Vector2(x+52,206),PAPER)
			line_of_text("→",224,30,PAPER,x+4)
			line_of_text("Gốc",281,16,INK,x-43)
			line_of_text("Ngọn",281,16,INK,x+52)
			x += 241
	else:
		line_of_text("Chọn chậu để xem bóng lá",227,23,INK,542)
	line_of_text("Dấu trên vòng cổ sáng sau cùng",311,20,RED,542)
	for i in 4:
		var box := slots[i+3]
		var position := puzzle.cells.slice(1).find(i)
		panel(box,Color("e5b76c") if position >= 0 else Color("31564a"),10)
		var center := box.get_center()
		house_symbol(i,center-Vector2(0,9),INK if position >= 0 else PAPER)
		line_of_text(House.LAMPS[i],center.y+26,18,INK if position >= 0 else PAPER,center.x)
		if position >= 0:
			draw_circle(box.position+Vector2(17,16),12,RED,true,-1,true)
			line_of_text(str(position+1),box.position.y+21,16,PAPER,box.position.x+17)
	if puzzle.cells.size() == 5:
		panel(slots[7],Color("a55238"),10)
		line_of_text("Xác nhận",425,22,PAPER,slots[7].get_center().x)
	var feedback := "Bốn đèn chỉ sáng khi xác nhận cả thứ tự."
	if house_feedback: feedback = "Chậu hoặc thứ tự chưa khớp. Hoàn tác để xem lại."
	line_of_text(feedback,480,20,RED if house_feedback else INK)
