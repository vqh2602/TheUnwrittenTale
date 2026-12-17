extends SceneTree

const Progress = preload("res://systems/save/progress.gd")
const Village = preload("res://content/chapters/ch01/levels/l001.tscn")
const Pointer = preload("res://tests/drag_pointer.gd")
var path := "/tmp/tale-walking-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://docs/screenshots/walking/%s.png" % label) == OK)

func run() -> void:
	var village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	var walker = village.walking
	assert(village.level == 0 and not walker.route_to(Vector2(-.3,-.99)))
	assert(not walker.walkable(Vector2(2.1,-3.5)))
	assert(not walker.walkable(Vector2(4.46,2.84)))
	var target := Vector3(-.48,.065,4.53)
	var pixel: Vector2 = village.camera.unproject_position(target)
	await Pointer.gesture(self,pixel,pixel)
	assert(not walker.path.is_empty())
	await create_timer(.52).timeout
	assert(walker.destination_marker.visible)
	await shot("direction")
	await create_timer(1.38).timeout
	assert(village.lumi.position.distance_to(target) < .14)
	assert(village.camera.position.distance_to(walker.camera_home) > 1.0)
	await shot("explore")
	var before: Vector3 = village.lumi.position
	Input.action_press(&"walk_right")
	await create_timer(.40).timeout
	Input.action_release(&"walk_right")
	assert(village.lumi.position.x > before.x+.5)
	village.act()
	assert(village.page.visible)
	before = village.lumi.position
	Input.action_press(&"walk_forward")
	await create_timer(.28).timeout
	Input.action_release(&"walk_forward")
	assert(village.lumi.position.distance_to(before) < .06)
	village.act()
	assert(not village.page.visible)
	village.queue_free()
	await process_frame

	var profile := Progress.new(path)
	for i in range(1,4): assert(profile.mark("ch01_l%03d" % i))
	village = Village.instantiate()
	village.save_path = path
	root.add_child(village)
	assert(village.level == 3 and village.walking.bridge_open)
	assert(village.walking.route_to(Vector2(.98,1.29)))
	await create_timer(2.1).timeout
	assert(village.lumi.position.z > 1.10)
	await shot("crossing")
	for level in range(4,village.LEVELS.size()):
		village.progress.completed.append(village.LEVELS[level-1].id)
		village.load_level(level)
		assert(village.level == level and village.walking.walkable(village.walking.flat(village.lumi.position)))
	village.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS ground click, follow camera, keyboard, modal lock, obstacles and unlocked bridge")
	quit()
