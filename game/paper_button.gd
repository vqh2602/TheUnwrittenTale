extends Button

enum Mark { BOOK, CAMERA, HINT, UNDO, RESET, ACTION }
const INK := Color("344934")
const CREAM := Color("fff3d7")
var mark: Mark

func _init(symbol: Mark, caption: String, description: String, callback: Callable) -> void:
	mark = symbol
	text = caption
	tooltip_text = description
	accessibility_name = description
	focus_mode = FOCUS_NONE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var diameter := 80 if OS.has_feature("mobile") else 58
	custom_minimum_size = Vector2(diameter,diameter)
	add_theme_font_size_override("font_size",22 if OS.has_feature("mobile") else 19)
	var colors := ["fff1d5","fffaf0","e8c897","ddcfb7"]
	if mark == Mark.ACTION:
		colors = ["a33e28","b64b30","80321f","785044"]
	for i in 4:
		var state: String = ["normal","hover","pressed","disabled"][i]
		var paper := StyleBoxFlat.new()
		paper.bg_color = Color(colors[i])
		paper.set_corner_radius_all(diameter/2)
		paper.shadow_color = Color("241c1255")
		paper.shadow_size = 5
		paper.shadow_offset = Vector2(0,1 if i == 2 else 3)
		paper.border_color = Color("fff6da60") if mark == Mark.ACTION else Color("ac733c55")
		paper.set_border_width_all(2)
		paper.content_margin_left = diameter if mark == Mark.BOOK else 0
		paper.content_margin_right = 21 if mark == Mark.BOOK else 0
		if mark == Mark.ACTION:
			paper.content_margin_left = 25
			paper.content_margin_right = 25
		add_theme_stylebox_override(state,paper)
		add_theme_color_override("font_"+("" if i == 0 else state+"_")+"color",CREAM if mark == Mark.ACTION else INK)
	pressed.connect(callback)

func stroke(points: PackedVector2Array) -> void:
	draw_polyline(points,INK,2.4,true)

func _draw() -> void:
	if mark == Mark.ACTION: return
	draw_set_transform(Vector2(size.y/2,size.y/2),0,Vector2.ONE*size.y/56)
	match mark:
		Mark.BOOK:
			for side in [-1,1]:
				var x: int = side*12
				stroke([Vector2(0,10),Vector2(x*.45,8),Vector2(x,8),Vector2(x,-10),Vector2(x*.45,-10),Vector2(0,-8),Vector2(0,10)])
			draw_colored_polygon([Vector2(4,-11),Vector2(8,-11),Vector2(8,0),Vector2(6,-2),Vector2(4,0)],Color("a44432"))
		Mark.CAMERA:
			stroke([Vector2(-12,9),Vector2(-12,-6),Vector2(-6,-6),Vector2(-4,-10),Vector2(4,-10),Vector2(6,-6),Vector2(12,-6),Vector2(12,9),Vector2(-13,9)])
			draw_circle(Vector2(0,1),4.6,INK,false,2.3,true)
		Mark.HINT:
			draw_circle(Vector2(0,-3),8,Color("f6c566"),true,-1,true)
			draw_arc(Vector2(0,-3),8,2.12,7.30,36,INK,2.4,true)
			stroke([Vector2(-4,3),Vector2(-3,8),Vector2(3,8),Vector2(4,3)])
			stroke([Vector2(-2,12),Vector2(2,12)])
			for angle in [-2.8,-1.57,-.34]:
				stroke([Vector2(11,0).rotated(angle)+Vector2(0,-3),Vector2(14,0).rotated(angle)+Vector2(0,-3)])
		Mark.UNDO:
			stroke([Vector2(-4,-11),Vector2(-11,-4),Vector2(-4,3)])
			stroke([Vector2(-10,-4),Vector2(4,-4)])
			draw_arc(Vector2(4,3),7,-PI/2,PI/2,24,INK,2.4,true)
			stroke([Vector2(4,10),Vector2(-5,10)])
		Mark.RESET:
			draw_arc(Vector2.ZERO,10,-PI*.75,PI*.93,40,INK,2.4,true)
			stroke([Vector2(-8,-13),Vector2(-8,-6),Vector2(-1,-6)])
