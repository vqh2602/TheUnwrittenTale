extends SceneTree

const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
const Progress = preload("res://systems/save/progress.gd")
var path := "/tmp/tale-lantern-review-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var file := "res://docs/screenshots/ch01_l002/%s.png" % label
	assert(root.get_texture().get_image().save_png(file) == OK)
	print(label," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func run() -> void:
	assert(Progress.new(path).mark("ch01_l001"))
	var village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 1)
	await create_timer(.8).timeout
	await shot("bank")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = village.camera.unproject_position(village.portrait.robin.global_position+Vector3.UP*.32)
	click.pressed = true
	root.push_input(click,true)
	click.pressed = false
	root.push_input(click,true)
	assert(village.message.text == village.LEVELS[1].bird)
	await create_timer(1.7).timeout
	for view in [1,2,0]:
		village.set_view(view)
		await create_timer(.25).timeout
		if view: await shot("view%d"%view)
	village.act()
	await create_timer(1.8).timeout
	await shot("puzzle")
	for index in [1,3,4]:
		village.choose(index)
		await create_timer(.56).timeout
	await create_timer(1.38).timeout
	await shot("stitches")
	while village.busy: await process_frame
	assert(Progress.new(path).completed == ["ch01_l001","ch01_l002"])
	await create_timer(2.2).timeout
	await shot("ending")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS lantern review")
	quit()
