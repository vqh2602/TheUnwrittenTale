extends Node3D

const Art = preload("res://game/art/woodland.gd")
const Grid = preload("res://systems/puzzle/flower_grid.gd")
const CENTER := Vector3(.03,.46,1.78)
const TILE := .35
var bed: MeshInstance3D
var crop := MultiMeshInstance3D.new()
var sprout_mesh: Mesh
var bloom_mesh: Mesh
var bloom_scale := 0.0:
	set(value):
		bloom_scale = value
		if visible: update_crop()
var seedlings: Array[int] = []
var seed_bag: MeshInstance3D
var audio := AudioStreamPlayer.new()
var flowering := false

func ground_point(index: int) -> Vector3:
	return CENTER+Vector3((index%Grid.WIDTH-3)*TILE,.045,(index/Grid.WIDTH-2.5)*TILE)

func _ready() -> void:
	var board := Art.new()
	board.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),CENTER)
	board.cut([-1.27,-1.06,1.18,-1.09,1.36,-.88,1.29,1.01,-1.2,1.11,-1.38,.92],"ac7d4c",0,.42)
	for i in Grid.COUNT:
		var point := ground_point(i)
		board.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),point-Vector3.UP*.032)
		board.cut([-.16,-.158,.149,-.161,.164,-.12,.166,.147,.11,.164,-.147,.159,-.163,.116],
			"72533e" if i%2 == 0 else "876047",0,.023)
		board.rect(-.047,-.012,.094,.023,"a37c56",.009,.005)
	bed = board.finish(self)
	var bag := Art.new()
	bag.cut([-.10,-.12,.103,-.11,.113,.098,.058,.124,-.106,.10],"e9c682",0,.03)
	bag.cut([-.048,-.044,-.022,.039,.063,.062,.045,-.021,-.012,-.06],"738046",.028,.008)
	seed_bag = bag.finish(self)
	seed_bag.position = CENTER+Vector3(1.1,.09,.85)
	seed_bag.rotation.x = -.72
	sprout_mesh = make_crop(false)
	bloom_mesh = make_crop(true)
	crop.multimesh = MultiMesh.new()
	crop.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	crop.multimesh.mesh = sprout_mesh
	crop.multimesh.instance_count = Grid.COUNT
	crop.multimesh.visible_instance_count = 0
	crop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(crop)
	audio.bus = &"SFX"
	add_child(audio)

func make_crop(bloom: bool) -> Mesh:
	var paper := Art.new()
	paper.rect(-.012,0,.024,.15,"526544")
	paper.cut([0,.06,-.09,.115,-.13,.108,-.105,.071,-.014,.034],"6a864b",.018,.018)
	paper.cut([0,.12,.101,.163,.125,.138,.098,.10,.012,.07],"83a04e",.024,.018)
	if bloom:
		paper.rect(-.012,.12,.024,.13,"566d43")
		for i in 5:
			var angle := TAU*i/5.0
			paper.oval(.057*cos(angle),.242+.047*sin(angle),.056,.052,"fff2d5",.039+i*.001)
		paper.oval(0,.248,.036,.033,"dab261",.068)
	paper.surface.index()
	return paper.surface.commit()

func reset(active: bool, cells: Array) -> void:
	visible = active
	audio.stop()
	flowering = false
	bloom_scale = 0
	if active:
		crop.multimesh.mesh = sprout_mesh
		sync(cells)

func sync(cells: Array) -> void:
	seedlings.clear()
	for i in cells.size():
		if cells[i] == Grid.SEEDED: seedlings.append(i)
	update_crop()

func update_crop() -> void:
	for slot in seedlings.size():
		var index := seedlings[slot]
		var factor := lerpf(.54,1.17,clampf(bloom_scale*1.20-float(slot%7)*.031,0,1)) if flowering else .72
		var tilt := Basis.from_euler(Vector3(-.72,.1*sin(index),0))
		crop.multimesh.set_instance_transform(slot,Transform3D(tilt.scaled(Vector3.ONE*factor),ground_point(index)))
	crop.multimesh.visible_instance_count = seedlings.size()

func start_bloom() -> void:
	flowering = true
	crop.multimesh.mesh = bloom_mesh
	bloom_scale = 0.0

func play(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()
