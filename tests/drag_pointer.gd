extends RefCounted

static func gesture(tree: SceneTree, start: Vector2, finish: Vector2) -> void:
	var press := InputEventMouseButton.new()
	press.position = start
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	tree.root.push_input(press,true)
	await tree.process_frame
	if start != finish:
		for i in range(1,6):
			var pointer := InputEventMouseMotion.new()
			pointer.position = start.lerp(finish,i/5.0)
			pointer.button_mask = MOUSE_BUTTON_MASK_LEFT
			tree.root.push_input(pointer,true)
			await tree.process_frame
	var release := InputEventMouseButton.new()
	release.position = finish
	release.button_index = MOUSE_BUTTON_LEFT
	tree.root.push_input(release,true)
	await tree.process_frame
