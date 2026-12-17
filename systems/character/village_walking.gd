extends Node

const CELL := .25
const RADIUS := .15
const SPEED := 2.45
const GRID_RECT := Rect2i(-27,-32,55,59)
const FLOOR_Y := .065

var actor: Node3D
var camera: Camera3D
var destination_marker: Node3D
var can_move: Callable
var static_footprints: Array[Rect2] = []
var footprints: Array[Rect2] = []
var grid := AStarGrid2D.new()
var path := PackedVector2Array()
var path_cursor := 0
var grounded_y := FLOOR_Y
var gait := 0.0
var bridge_open := false
var gate_locked := false
var camera_home := Vector3.ZERO
var follow_origin := Vector2.ZERO

func rebuild(crossing_open: bool, entrance_locked: bool, scene_footprints: Array[Rect2]) -> void:
	stop()
	bridge_open = crossing_open
	gate_locked = entrance_locked
	footprints.clear()
	footprints.append_array(static_footprints)
	footprints.append_array(scene_footprints)
	grid.region = GRID_RECT
	grid.cell_size = Vector2.ONE*CELL
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for z in range(GRID_RECT.position.y,GRID_RECT.end.y):
		for x in range(GRID_RECT.position.x,GRID_RECT.end.x):
			var id := Vector2i(x,z)
			grid.set_point_solid(id,not walkable(Vector2(id)*CELL))
	grounded_y = actor.position.y

func walkable(point: Vector2) -> bool:
	if not GRID_RECT.has_point(cell_id(point)): return false
	if gate_locked and point.y < -1.28: return false
	if absf(point.y) < .69+RADIUS:
		var crossing_x := .24+sin(point.y*1.15)*.75
		if not bridge_open or absf(point.x-crossing_x) > .56: return false
	for footprint in footprints:
		if footprint.grow(RADIUS).has_point(point): return false
	return true

func cell_id(point: Vector2) -> Vector2i:
	return Vector2i((point/CELL).round())

func flat(point: Vector3) -> Vector2:
	return Vector2(point.x,point.z)

func reframe() -> void:
	camera_home = camera.position
	follow_origin = flat(actor.position)

func stop() -> void:
	destination_marker.hide()
	path.clear()
	path_cursor = 0
	if gait > 0:
		actor.position.y = grounded_y
		actor.rotation.z = 0
	gait = 0

func walk_to(screen_point: Vector2) -> bool:
	stop()
	var hit: Variant = Plane(Vector3.UP,FLOOR_Y).intersects_ray(
		camera.project_ray_origin(screen_point),camera.project_ray_normal(screen_point))
	if hit == null: return false
	return route_to(flat(hit))

func route_to(goal: Vector2) -> bool:
	if not walkable(goal): return false
	var origin := flat(actor.position)
	var start := nearest_open_cell(origin)
	var finish := cell_id(goal)
	if not grid.is_in_boundsv(start) or grid.is_point_solid(finish): return false
	var candidate := grid.get_point_path(start,finish)
	if candidate.is_empty(): return false
	stop()
	path = candidate
	if origin.distance_to(path[0]) < .06: path_cursor = 1
	if (path[path.size()-1] - goal).length_squared() > .0036: path.append(goal)
	destination_marker.position = Vector3(goal.x,FLOOR_Y+.016,goal.y)
	destination_marker.show()
	return true

func nearest_open_cell(point: Vector2) -> Vector2i:
	var id := cell_id(point)
	if grid.is_in_boundsv(id) and not grid.is_point_solid(id): return id
	for radius in range(1,4):
		var best := Vector2i(-1000,-1000)
		var best_distance := INF
		for z in range(-radius,radius+1):
			for x in range(-radius,radius+1):
				var other := id+Vector2i(x,z)
				if not grid.is_in_boundsv(other) or grid.is_point_solid(other): continue
				var distance := point.distance_squared_to(Vector2(other)*CELL)
				if distance < best_distance:
					best = other
					best_distance = distance
		if best_distance < INF: return best
	return Vector2i(-1000,-1000)

func keyboard_direction() -> Vector2:
	var keys := Input.get_vector(&"walk_left",&"walk_right",&"walk_forward",&"walk_back")
	var basis := camera.global_transform.basis
	return (flat(basis.x).normalized()*keys.x+flat(basis.z).normalized()*keys.y).limit_length()

func _physics_process(delta: float) -> void:
	if not can_move.call():
		stop()
		return
	var before := flat(actor.position)
	var now := before
	var step := SPEED*delta
	var keyboard := keyboard_direction()
	if keyboard.length_squared() > .001:
		destination_marker.hide()
		path.clear()
		path_cursor = 0
		var offset := keyboard*step
		if walkable(now+Vector2(offset.x,0)): now.x += offset.x
		if walkable(now+Vector2(0,offset.y)): now.y += offset.y
	else:
		while path_cursor < path.size() and step > 0:
			var distance := now.distance_to(path[path_cursor])
			if distance > step:
				now = now.move_toward(path[path_cursor],step)
				break
			now = path[path_cursor]
			step -= distance
			path_cursor += 1
	if path_cursor >= path.size(): destination_marker.hide()
	if not walkable(now) and walkable(before):
		stop()
		now = before
	if now.distance_squared_to(before) > .000001:
		if gait == 0: grounded_y = actor.position.y
		gait += delta*16
		actor.position = Vector3(now.x,grounded_y+absf(sin(gait))*.039,now.y)
		actor.rotation.z = sin(gait)*.052
	elif gait > 0:
		actor.position.y = grounded_y
		actor.rotation.z = 0
		gait = 0
	var travel := now-follow_origin
	var offset := travel - travel.limit_length(.78)
	var destination := camera_home+Vector3(offset.x,0,offset.y)
	if camera.position.distance_squared_to(destination) > .00001:
		camera.position = camera.position.lerp(destination,1.0-exp(-6.0*delta))
