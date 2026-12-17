extends Node3D

const Art = preload("res://game/art/woodland.gd")
const Patches = preload("res://systems/puzzle/roof_patches.gd")
const CENTER := Vector3(-1.95,.06,-2.21)
const BORDER := [
	Vector2(-.36,-.39),Vector2(0,-.39),Vector2(.36,-.39),Vector2(.36,0),
	Vector2(.36,.39),Vector2(0,.39),Vector2(-.36,.39),Vector2(-.36,0)
]
const TILE_COLORS := ["a34f37","b46543","9f4e38"]
var house: MeshInstance3D
var patches: Array[MeshInstance3D] = []
var yarn: MeshInstance3D
var audio := AudioStreamPlayer.new()

static func xy(points: PackedVector2Array) -> Array:
	var result := []
	for point in points: result.append_array([point.x,point.y])
	return result

func _ready() -> void:
	audio.bus = &"SFX"
	add_child(audio)
	var paper := Art.new()
	paper.place(CENTER)
	paper.rect(-1.02,0,2.04,1.49,"ebcc96",-.41,.95)
	paper.rect(-1.03,0,2.06,.16,"966445",-.38,.09)
	paper.oval(-.49,.69,.22,.28,"835439",-.375)
	paper.rect(-.70,.15,.42,.53,"ab754c",-.34,.065)
	paper.rect(.13,.57,.63,.43,"7c4938",-.37,.04)
	paper.rect(.18,.61,.53,.34,"f9c473",-.33,.04)
	paper.rect(.43,.6,.046,.36,"865638",-.28,.02)
	paper.rect(.16,.76,.59,.04,"865638",-.285,.02)

	for side in [-1,1]:
		paper.place(CENTER+Vector3(side*1.02,0,-.87),1,PI/2)
		paper.cut([-.46,1.43,.49,1.43,.49,1.56,0,2.09,-.46,1.48],"dcb787",0,.03)
	paper.frame = Transform3D(Basis(Vector3.RIGHT,.77),CENTER+Vector3(0,1.78,-1.19))
	paper.rect(-1.14,-.48,2.28,.96,"8d4835",0,.105)
	for row in 4:
		paper.rect(-1.14,-.47+row*.235,2.28,.205,["a0553c","b46848"][row%2],.014,.038)

	var roof_frame := Transform3D(Basis(Vector3.RIGHT,-.63),CENTER+Vector3(0,1.80,-.62))
	paper.frame = roof_frame
	for i in 3:
		paper.frame = roof_frame.translated_local(Vector3((i-1)*.75,0,0))
		var inner := Patches.shape(i)
		for j in BORDER.size():
			var n := (j+1)%BORDER.size()
			paper.cut(xy(PackedVector2Array([BORDER[j],BORDER[n],inner[n],inner[j]])),
				TILE_COLORS[i],0,.058)
		paper.rect(-.36,-.44,.72,.048,"733e2c",.018,.023)
		paper.rect(-.36,.39,.72,.038,"bc7651",.014,.028)
		var leaf := Art.new()
		leaf.frame = paper.frame
		leaf.cut(xy(inner),TILE_COLORS[i],.009,.052)
		leaf.cut([-.105,-.07,.12,.09,.12,.11,-.105,-.045],"d69265",.016,.005)
		patches.append(leaf.finish(self))
	paper.frame = roof_frame
	paper.rect(-1.13,-.41,.035,.83,"774332",.02,.027)
	paper.rect(1.10,-.41,.035,.83,"774332",.02,.027)
	house = paper.finish(self)

	var thread := Art.new()
	thread.frame = roof_frame.translated_local(Vector3(.67,-.19,.10))
	thread.cut([-.14,-.10,-.067,.08,.016,.13,.12,.079,.116,-.02,.05,-.10,
		.029,-.071,.084,-.007,.087,.056,.013,.094,-.042,.062,-.111,-.124],"cd382b",0,.024)
	yarn = thread.finish(self)

func sync(cells: Array) -> void:
	for i in patches.size(): patches[i].visible = cells[i] == 1

func reset(active: bool, cells: Array) -> void:
	visible = active
	audio.stop()
	yarn.hide()
	if active: sync(cells)

func play(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()
