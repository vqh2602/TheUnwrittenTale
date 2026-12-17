extends Node3D

const Art = preload("res://game/art/woodland.gd")
const VIEWS := [Vector3(.65,8,10), Vector3(-3,8,10), Vector3(-.75,1.56,7.6)]
const START := Vector3(.88,.06,1.7)
const TARGET := Vector3(.24,.065,0)
var camera := Camera3D.new()
var lumi: MeshInstance3D
var bridge: MeshInstance3D
var action := Button.new()
var view := 0
var restored := false
var motion: Tween

func _ready() -> void:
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
	sun.shadow_blur = 2
	sun.light_energy = .85
	add_child(sun)
	var art := Art.new()
	art.forest()
	art.finish(self)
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
	set_view(0)
	var hud := CanvasLayer.new()
	add_child(hud)
	var bar := HBoxContainer.new()
	hud.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.position.y -= 22
	bar.add_theme_constant_override("separation",12)
	for button: Button in [action,Button.new()]:
		bar.add_child(button)
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(224,52)
		button.add_theme_font_size_override("font_size",20)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("263e32")
		style.set_corner_radius_all(16)
		button.add_theme_stylebox_override("normal",style)
		if button == action:
			button.text = "Ghép đường"
			button.pressed.connect(toggle)
		else:
			button.text = "Đổi góc nhìn"
			button.pressed.connect(next_view)

func set_view(index: int) -> void:
	view = index
	camera.fov = 42 if view != 2 else 51
	camera.position = VIEWS[view]
	camera.look_at(Vector3(0,1.55 if view == 2 else .46,-.65))

func next_view() -> void:
	set_view((view+1)%VIEWS.size())

func toggle() -> void:
	if motion: motion.kill()
	restored = not restored
	if restored:
		motion = create_tween().set_trans(Tween.TRANS_SINE)
		action.text = "Hoàn tác"
		motion.tween_property(bridge,"rotation:y",0.0,.42)
		motion.tween_property(bridge,"position",TARGET,.21)
		for i in 16:
			var z := 1.7-i*.255
			motion.tween_property(lumi,"position",Vector3(.24+sin(z*1.15)*.75,.07+.045*(i%2),z),.09)
		motion.tween_property(lumi,"position",Vector3(1.36,.06,-2.49),.47)
		motion.tween_callback(func(): action.text = "Đã đến làng · Hoàn tác")
	else:
		action.text = "Ghép đường"
		lumi.position = START
		bridge.position = TARGET+Vector3.UP*.15
		bridge.rotation.y = .86

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or (restored and event.is_action_pressed("ui_cancel")):
		toggle()
	elif event.is_action_pressed("ui_right"):
		next_view()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.position.distance_to(camera.unproject_position(bridge.position)) < 72:
			toggle()
