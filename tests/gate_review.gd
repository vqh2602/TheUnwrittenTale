extends SceneTree

const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
const Progress = preload("res://systems/save/progress.gd")
var path := "/tmp/tale-gate-review-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var file := "res://docs/screenshots/ch01_l003/%s.png" % label
	assert(root.get_texture().get_image().save_png(file) == OK)
	print(label," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func run() -> void:
	var progress := Progress.new(path)
	assert(progress.mark("ch01_l001"))
	assert(progress.mark("ch01_l002"))
	var village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 2 and not village.gate_scene.neighbor.visible)
	await create_timer(.85).timeout
	await shot("gate")
	for view in [1,2,0]:
		village.set_view(view)
		await create_timer(.38).timeout
		if view: await shot("view%d"%view)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = village.camera.unproject_position(village.gate_scene.plaque.global_position)
	click.pressed = true
	root.push_input(click,true)
	click.pressed = false
	root.push_input(click,true)
	assert(village.page.visible)
	await create_timer(1.65).timeout
	await shot("puzzle")
	for index in [2,1,0,3]:
		village.choose(index)
		await create_timer(.34).timeout
	await shot("wrong_order")
	await create_timer(.64).timeout
	for index in [0,0]:
		village.choose(index)
		await create_timer(.39).timeout
	await create_timer(1.72).timeout
	await shot("opening")
	while village.busy: await process_frame
	assert(village.gate_scene.neighbor.visible)
	assert(Progress.new(path).completed == ["ch01_l001","ch01_l002","ch01_l003"])
	await create_timer(2.85).timeout
	await shot("arrival")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS gate review")
	quit()
