extends SceneTree

const Progress = preload("res://systems/save/progress.gd")
var path := "/tmp/tale-intro-%s.json" % Time.get_ticks_usec()

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var fresh := Progress.new(path)
	assert(not fresh.intro_seen)
	var saved := fresh.acknowledge_intro()
	assert(saved and Progress.new(path).intro_seen)
	var boot := preload("res://scenes/boot.tscn").instantiate()
	var cover = boot.get_node("Cover/Book")
	cover.save_path = path
	root.add_child(boot)
	while is_instance_valid(cover) and not cover.is_queued_for_deletion():
		await process_frame
		if is_instance_valid(cover) and cover.begin != null:
			push_error("Prologue shown twice")
			quit(1)
			return
	var village = boot.get_node("Village")
	assert(village.level == 0 and village.progress.completed.is_empty())
	village.open_book()
	var book = village.menu
	for pressed in [true,false]:
		var swipe := InputEventMouseButton.new()
		swipe.button_index = MOUSE_BUTTON_LEFT
		swipe.position = book.get_global_transform() * Vector2(820 if pressed else 540,220)
		swipe.pressed = pressed
		root.push_input(swipe,true)
	while book.flipping: await process_frame
	assert(book.chapter_index == 1)
	for index in range(2,12):
		book.flip(1)
		while book.flipping: await process_frame
		assert(book.chapter_index == index and not book.action.visible)
		assert(book.chapter.size.x < 410)
	book.flip(1)
	assert(not book.flipping and not book.forward.visible)
	village.close_book()
	assert(village.level == 0 and village.progress.completed.is_empty())
	var old := FileAccess.open(path,FileAccess.WRITE)
	old.store_string('{"version":1,"completed":["ch01_l001"]}')
	old.close()
	assert(Progress.new(path).intro_seen)
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
	print("PASS second launch, swipe, 12 chapters, last page, old save")
	quit()
