extends Node3D

const Art = preload("res://game/art/woodland.gd")
const Trail = preload("res://systems/puzzle/cat_trail.gd")
const SPOTS := [Vector3(.74,.075,3.56),Vector3(.90,.075,2.69),Vector3(.98,.075,1.74)]
const BASKET := Vector3(.34,.055,1.02)
var stages: Array[Node3D] = []
var targets: Array[Vector3] = []
var cat: MeshInstance3D
var audio := AudioStreamPlayer.new()

func _ready() -> void:
	audio.bus = &"SFX"
	add_child(audio)
	for step in 3:
		var stage := Node3D.new()
		add_child(stage)
		stages.append(stage)
		for side in Trail.COUNT:
			build_mark(stage,step,side)
	var paper := Art.new()
	paper.place(BASKET)
	paper.cut([-.36,.42,-.27,.07,.28,.07,.39,.42],"a67848",0,.41)
	paper.oval(0,.42,.39,.105,"78523c",.018)
	paper.cut([-.32,.43,-.30,.65,-.16,.77,.15,.77,.32,.62,.34,.43,
		.25,.43,.23,.61,.12,.68,-.13,.68,-.22,.60,-.23,.43],"bd9560",-.11,.048)
	for i in range(1,4):
		paper.rect(-.295,.12+i*.067,.60,.017,"d5a76a",.026,.007)
	for i in 2:
		paper.bush(BASKET+Vector3(-.44 if i == 0 else .48,0,-.16),.67)
	paper.finish(self)

	cat = build_cat(self)

static func build_cat(parent: Node) -> MeshInstance3D:
	var puppet := Art.new()
	puppet.oval(0,.21,.234,.215,"b9693e",0)
	puppet.oval(0,.45,.272,.22,"df9558",.025)
	puppet.cut([-.25,.48,-.24,.74,-.065,.60,.064,.60,.24,.74,.26,.48],"df9558",.031)
	puppet.cut([-.19,.565,-.21,.655,-.105,.573],"ad5c4a",.052,.01)
	puppet.cut([.19,.565,.21,.655,.105,.573],"ad5c4a",.052,.01)
	for side in [-1,1]:
		puppet.oval(.11*side,.465,.035,.046,"47322d",.055)
		puppet.oval(.083*side,.355,.106,.066,"f0cd95",.054)
		for i in 2:
			puppet.cut([side*.15,.38-i*.035,side*.30,.41-i*.047,side*.30,.397-i*.047],
				"674936",.065,.006)
	puppet.oval(0,.394,.035,.025,"a35245",.077)
	puppet.rect(-.19,.24,.38,.08,"9b332b",.045,.028)
	puppet.oval(0,.238,.062,.056,"f2c676",.083)
	puppet.cut([-.031,.249,-.02,.215,.006,.206,.032,.226,.009,.227,.004,.244,.011,.261,-.008,.27],
		"754133",.106,.008)
	return puppet.finish(parent)

func build_mark(stage: Node3D, step: int, side: int) -> void:
	var at: Vector3 = SPOTS[step]+Vector3((side-1)*.78,0,0)
	targets.append(at)
	var mark := Art.new()
	mark.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),at)
	mark.cut([-.25,-.24,.22,-.24,.31,-.13,.29,.20,.19,.27,-.27,.25,-.32,.11],
		"d2b584",0,.024)
	var facing := 1.0 if Trail.FORWARD[step][side] else -1.0
	if facing < 0:
		mark.frame = mark.frame.rotated_local(Vector3.BACK,PI)
	mark.oval(0,-.039,.099,.074,"714735",.016)
	for i in 3:
		var x := (i-1)*.067
		mark.oval(x,.078+.018*(1-abs(i-1)),.023,.036,"714735",.019)
	mark.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),at)
	if not Trail.FRAYED[step][side]:
		mark.oval(.14,-.13,.047,.039,"9f4936",.021)
		mark.oval(.14,-.13,.022,.016,"d2b584",.027)
	else:
		mark.cut([-.17,-.154,-.15,-.141,-.074,-.17,.035,-.135,.17,-.155,.20,-.122,
				.18,-.174,.055,-.159,-.07,-.193,-.151,-.171],"a54533",.024,.008)
		mark.cut([-.15,-.162,-.20,-.20,-.21,-.188,-.16,-.153],"a54533",.023,.006)
		mark.cut([.15,-.162,.21,-.187,.216,-.173,.173,-.145],"a54533",.023,.006)
	mark.finish(stage)

	var number := Label3D.new()
	number.text = str(side+1)
	number.font_size = 48
	number.pixel_size = .003
	number.modulate = Color("6f4835")
	number.outline_size = 0
	number.position = at+Vector3(-.25,.027,.17)
	number.rotation.x = -PI/2
	number.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(number)

func sync(step: int) -> void:
	for i in stages.size(): stages[i].visible = i == step

func reset(active: bool, step: int) -> void:
	visible = active
	audio.stop()
	cat.position = BASKET+Vector3(0,.05,.11)
	cat.hide()
	if active: sync(step)

func reveal_cat() -> void:
	cat.show()

func play(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()
