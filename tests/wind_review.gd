extends SceneTree

var path := "/tmp/tale-wind-review-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var file := "res://docs/screenshots/wind/%s.png" % label
	assert(root.get_texture().get_image().save_png(file) == OK)
	print(label," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func run() -> void:
	var village = preload("res://content/chapters/ch01/levels/l001.tscn").instantiate()
	village.save_path = path
	root.add_child(village)
	await create_timer(1.4).timeout
	await shot("wide")
	village.set_view(1)
	await create_timer(.9).timeout
	await shot("rotated")
	village.set_view(2)
	await create_timer(2.5).timeout
	await shot("before")
	await create_timer(2.95).timeout
	assert(village.wind.gust_age < village.wind.GUST_DURATION)
	assert(village.wind.leaf_batch.multimesh.visible_instance_count == village.wind.LEAF_COUNT)
	await shot("gust")
	await create_timer(2.65).timeout
	assert(village.wind.leaf_batch.multimesh.visible_instance_count == 0)
	assert(village.wind.until_gust > 12)
	village.page.show()
	village.wind.until_gust = 0
	await process_frame
	assert(village.wind.leaf_batch.multimesh.visible_instance_count == 0)
	village.queue_free()
	await process_frame
	await process_frame
	print("PASS breeze, timed gust, leaves recycled, puzzle suppresses new gust")
	quit()
