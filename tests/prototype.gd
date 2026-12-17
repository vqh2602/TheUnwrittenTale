extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var boot := preload("res://scenes/boot.tscn").instantiate()
	root.add_child(boot)
	var village = boot.get_node("Village")
	var capture := DisplayServer.get_name() != "headless"
	for shot in ["gameplay-wide","gameplay-rotated","forest-cinematic","restored"]:
		await process_frame
		if capture:
			await RenderingServer.frame_post_draw
			var error := root.get_texture().get_image().save_png("res://docs/screenshots/"+shot+".png")
			assert(error == OK)
			print(shot," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		if shot == "forest-cinematic":
			village.next_view()
			village.action.pressed.emit()
			await create_timer(3).timeout
			assert(village.restored and village.lumi.position.z < -2.4)
		elif shot != "restored":
			village.next_view()
	village.toggle()
	assert(not village.restored and village.lumi.position == village.START)
	village.toggle()
	await create_timer(.15).timeout
	village.toggle()
	assert(village.bridge.rotation.y > .85 and not village.restored)
	print("PASS views, crossing, undo, interruption")
	quit()
