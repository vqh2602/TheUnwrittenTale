extends Node3D

const Art = preload("res://game/art/woodland.gd")
const CENTER := Vector3(-2.02,1.48,-3.36)
const SPACING := .54
const SHAPES := [
	[.27,-.48,.01,-.36,-.22,-.08,-.24,.15,-.13,.38,.27,.91],
	[-.27,-.48,0,-.55,.27,-.48,.27,.91,0,1.23,-.27,.91],
	[-.27,-.48,.13,-.39,.28,-.18,.28,.13,.11,.42,-.27,.91]
]
var plants: Array[MeshInstance3D] = []
var shadows: Array[MeshInstance3D] = []
var wall: MeshInstance3D
var glow: MeshInstance3D
var audio := AudioStreamPlayer.new()

static func silhouette(plant: int, slot: int, turned: bool) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(0,SHAPES[plant].size(),2):
		var x: float = SHAPES[plant][i]
		points.append(Vector2((slot-1)*SPACING+x*(.40 if turned else 1.0),SHAPES[plant][i+1]))
	return points

func _ready() -> void:
	add_child(audio)
	audio.bus = &"SFX"
	var board := Art.new()
	board.place(CENTER)
	board.cut([-1.32,-1.42,1.32,-1.42,1.32,1.19,0,1.52,-1.32,1.19],"ab7a49",0,.15)
	board.cut([-1.19,-1.28,1.19,-1.28,1.19,1.15,0,1.36,-1.19,1.15],"f3deb0",.027,.028)
	for y in [-1.04,.99]:
		board.rect(-1.27,y,2.54,.075,"b89061",.055,.016)
	wall = board.finish(self)
	for i in 3:
		var pot := Art.new()
		pot.cut([-.24,.55,-.18,.12,.19,.12,.25,.55],["b65b42","c59042","956247"][i])
		pot.rect(-.27,.50,.54,.085,"805642",.025,.05)
		pot.oval(0,.58,.245,.056,"5a463d",.048)
		pot.rect(-.031,.57,.062,.63,"597044",.052)
		pot.place(Vector3(0,1.18,.066))
		pot.cut(SHAPES[i],["69894e","85a357","4d7551"][i],0,.033)
		var plant := pot.finish(self)
		plant.scale = Vector3.ONE*.62
		plants.append(plant)
		var projection := MeshInstance3D.new()
		projection.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(projection)
		shadows.append(projection)
	var mark := Art.new()
	mark.place(CENTER)
	mark.cut([0,1.27,-.68,.36,-.80,-.13,-.65,-.45,-.29,-.58,0,-.63,.29,-.58,.65,-.45,.80,-.13,.68,.36],"edb949",.046,.008)
	glow = mark.finish(self)
	glow.hide()

func sync(cells: Array) -> void:
	for slot in 3:
		var plant: int = cells[slot]
		var turned: bool = cells[plant+3] == 1
		plants[plant].position = CENTER+Vector3((slot-1)*SPACING,-1.43,.52)
		plants[plant].rotation.y = acos(.40) if turned else 0.0
		var art := Art.new()
		art.place(CENTER)
		var shape := []
		for point in silhouette(plant,slot,turned):
			shape.append_array([point.x,point.y])
		art.cut(shape,"606451",.063+slot*.003,.004)
		art.surface.index()
		shadows[slot].mesh = art.surface.commit()

func finish_drop() -> void:
	glow.show()
	for projection in shadows: projection.hide()

func reset(active: bool, cells: Array) -> void:
	visible = active
	audio.stop()
	glow.hide()
	if active:
		sync(cells)
		for projection in shadows: projection.show()

func play(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()
