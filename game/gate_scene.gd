extends Node3D

const Art = preload("res://game/art/woodland.gd")
const STAMP = preload("res://game/audio/seal_stamp.wav")
const MISMATCH = preload("res://game/audio/seal_mismatch.wav")
const LATCH = preload("res://game/audio/gate_latch.wav")
const HINGE = preload("res://game/audio/gate_hinge.wav")
const VISITOR := Vector3(1.98,.06,-2.38)

var neighbor: MeshInstance3D
var plaque: Node3D
var marks: Array[MeshInstance3D] = []
var audio := AudioStreamPlayer.new()

func _ready() -> void:
	add_child(audio)
	audio.bus = &"SFX"
	var cloak := Art.new()
	cloak.oval(0,.13,.26,.075,"443b3e",.02)
	cloak.cut([-.34,.13,-.25,.56,-.14,.81,.15,.81,.26,.55,.31,.14,.03,.17],"31534c",.05)
	cloak.cut([-.24,.23,-.14,.72,-.01,.69,-.04,.20],"658471",.075)
	cloak.oval(0,.89,.245,.25,"e2c7a1",.09)
	cloak.cut([-.26,.83,-.25,1.01,-.13,1.15,.12,1.15,.24,1.03,.24,.83,.1,.992,-.08,.98],"b8aeaa",.114)
	cloak.oval(.06,1.15,.097,.079,"b8aeaa",.086)
	cloak.oval(-.09,.89,.024,.037,"392a34",.133)
	cloak.oval(.087,.89,.024,.037,"392a34",.133)
	cloak.cut([-.22,.75,.2,.75,.115,.64,-.025,.62,-.18,.68],"d8a04e",.13)
	cloak.cut([.1,.71,.23,.69,.25,.45,.12,.51],"bc7c40",.142)
	cloak.oval(-.235,.5,.064,.066,"e2c7a1",.139)
	cloak.oval(.237,.49,.061,.067,"e2c7a1",.142)
	neighbor = cloak.finish(self)
	neighbor.name = "Neighbor"
	neighbor.position = VISITOR
	neighbor.rotation.y = -.24

	var board := Art.new()
	board.rect(-.56,-1.10,.14,1.2,"795439",-.03,.05)
	board.cut([-.66,-.15,.61,-.16,.66,.14,-.63,.16],"784d38",0,.05)
	board.rect(-.6,-.12,1.2,.24,"e8c68a",.016,.019)
	plaque = board.finish(self)
	plaque.position = Vector3(-.42,1.02,-1.34)
	plaque.rotation.x = -.42
	for i in 4:
		var stamp := Art.new()
		stamp.oval(0,0,.084,.083,"a54432",.026)
		stamp.oval(0,0,.047,.046,"ffc77a",.053)
		var mark := stamp.finish(plaque)
		mark.position = Vector3((i-1.5)*.27,0,.01)
		marks.append(mark)

func sync_seals(count: int) -> void:
	for i in marks.size():
		marks[i].visible = i < count

func reset(active: bool, count: int) -> void:
	visible = active
	audio.stop()
	neighbor.hide()
	neighbor.position = VISITOR
	neighbor.rotation.z = 0
	plaque.show()
	sync_seals(count)

func reveal_neighbor() -> void:
	plaque.hide()
	neighbor.show()

func enter_neighbor() -> void:
	reveal_neighbor()
	neighbor.position = VISITOR + Vector3(.26,0,-.44)

func play(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()
