extends Node3D

const Art = preload("res://game/art/woodland.gd")
var reflections: Array[MeshInstance3D] = []
var stitches: Array[MeshInstance3D] = []
var audio := AudioStreamPlayer.new()

func _ready() -> void:
	add_child(audio)
	audio.bus = &"SFX"
	for i in 6:
		var paper := Art.new()
		paper.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3.ZERO)
		for j in 3:
			var y := j*.13-.13
			var w := .21-.045*absi(j-1)
			paper.cut([-w,y,w*.65,y+.025,w,y+.063,-w*.6,y+.045],
				["c2824b","ffe28f","efb457"][j],0,.008)
		var reflection := paper.finish(self)
		reflection.position = Vector3((i-2.5)*.91,.055, .19*cos(i*1.5))
		reflections.append(reflection)

	for i in 7:
		var paper := Art.new()
		paper.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3.ZERO)
		paper.cut([-.47,-.046,.44,.002,.45,.066,-.47,.025],"a86530",0,.014)
		paper.cut([-.45,-.02,.42,.028,.39,.043,-.43,.009],"fff0ab",.012,.008)
		var stitch := paper.finish(self)
		stitch.position = Vector3(.24+sin((.51-i*.17)*1.15)*.45,.08,.51-i*.17)
		stitch.rotation.y = .22 if i%2 == 0 else -.22
		stitches.append(stitch)

func sync_lights(cells: Array) -> void:
	for i in reflections.size():
		reflections[i].visible = i < cells.size() and cells[i] == 1

func reset(active: bool, cells: Array) -> void:
	visible = active
	audio.stop()
	for stitch in stitches:
		stitch.hide()
	if active:
		sync_lights(cells)

func play(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()
