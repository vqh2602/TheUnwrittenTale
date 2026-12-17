extends SceneTree

var village
var path := "/tmp/portrait-review-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var file := "res://docs/screenshots/ch01_l001/%s.png" % label
	assert(root.get_texture().get_image().save_png(file) == OK)
	print(label," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func run() -> void:
	village = preload("res://content/chapters/ch01/levels/l001.tscn").instantiate()
	village.save_path = path
	root.add_child(village)
	await create_timer(1.2).timeout
	await shot("bank")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = village.camera.unproject_position(village.portrait.robin.position+Vector3.UP*.32)
	root.push_input(click,true)
	click.pressed = false
	root.push_input(click,true)
	await create_timer(.15).timeout
	await shot("bird")
	await create_timer(2.1).timeout
	for i in [1,2,0]:
		village.next_view()
		await create_timer(.9).timeout
		if i: await shot("view%d"%i)
	village.act()
	await create_timer(1.4).timeout
	await shot("puzzle")
	for i in [0,1,1,3,2,5,3,4]:
		village.choose(i)
		await create_timer(.56).timeout
	await shot("restored")
	await create_timer(1.35).timeout
	await shot("name")
	while village.busy: await process_frame
	await create_timer(2.2).timeout
	await shot("ending")
	DirAccess.remove_absolute(path)
	print("PASS portrait review")
	quit()
