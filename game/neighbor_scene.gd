extends Node3D

const Art = preload("res://game/art/woodland.gd")
const BENCH := Vector3(.16,.07,-2.44)
const APRON_REST := Vector3(.15,.62,-2.21)
const APRON_FOUND := Vector3(.82,.64,-1.52)
const SEED_FOUND := Vector3(.82,1.12,-1.52)
const CUP_TABLE := Vector3(2.37,.06,-1.42)
var garment_rack: MeshInstance3D
var apron: MeshInstance3D
var seed_packet: MeshInstance3D
var second_cup: MeshInstance3D
var cup_motion: Tween
var audio := AudioStreamPlayer.new()

func _ready() -> void:
	add_child(audio)
	audio.bus = &"SFX"
	var furniture := Art.new()
	furniture.place(BENCH)
	furniture.rect(-.66,0,.12,.88,"674231",0,.15)
	furniture.rect(.54,0,.12,.88,"674231",0,.15)
	furniture.rect(-.68,.83,1.38,.11,"a46641",.015,.18)
	furniture.rect(-.65,.27,1.33,.09,"825136",.015,.14)
	for side in [-1,1]:
		var x: float = side*.4
		var ink := "52746e" if side < 0 else "7a6a4b"
		furniture.cut([x-.07,.87,x-.17,.77,x-.21,.56,x-.13,.52,x-.1,.61,x-.11,.36,x+.1,.35,x+.12,.62,x+.17,.51,x+.22,.57,x+.18,.77,x+.08,.87],ink,.11)
		furniture.rect(x-.045,.49,.09,.064,"c6aa82",.14,.012)
		furniture.rect(x+.035,.76,.072,.04,"fff0cf",.14,.012)
	garment_rack = furniture.finish(self)

	var garment := Art.new()
	garment.cut([-.096,.3,-.11,.16,-.23,-.24,0,-.27,.24,-.21,.12,.13,.081,.3],"a35237",0,.033)
	garment.cut([-.059,.271,-.073,.122,-.182,-.22,-.11,-.23,-.008,.05,.031,.273],"ba7348",.02,.013)
	garment.cut([-.09,.021,.09,.021,.072,-.13,0,-.161,-.079,-.13],"d1915b",.039,.014)
	garment.rect(.032,.205,.076,.046,"fff0cb",.04,.011)
	apron = garment.finish(self)

	var table := Art.new()
	table.place(CUP_TABLE)
	table.rect(-.57,0,.11,.52,"674532",-.23,.12)
	table.rect(.47,0,.11,.52,"674532",-.23,.12)
	table.rect(-.61,.45,1.22,.10,"ab7449",.32,.73)
	table.place(CUP_TABLE+Vector3(.77,0,.06),.74,.38)
	table.rect(-.23,.08,.13,.9,"684c35",-.1,.14)
	table.rect(.21,.08,.13,.9,"684c35",-.1,.14)
	table.rect(-.24,.85,.59,.16,"9b734c",.009,.11)
	table.rect(-.28,.45,.64,.083,"b58d5b",.25,.54)
	table.finish(self)
	var cup := build_cup("e6d8aa")
	cup.position = CUP_TABLE+Vector3(-.30,.55,-.035)
	second_cup = build_cup("dcbd88")

	var seeds := Art.new()
	seeds.cut([-.075,-.10,.075,-.10,.08,.07,0,.1,-.08,.07],"f5d990",0,.02)
	seeds.cut([-.035,-.033,0,.048,.04,-.032,0,-.07],"6c803a",.018,.008)
	seed_packet = seeds.finish(self)

func build_cup(ink: String) -> MeshInstance3D:
	var cup := Art.new()
	cup.oval(.108,.109,.085,.069,ink,.012)
	cup.oval(.108,.109,.046,.039,"73593c",.037)
	cup.cut([-.12,.16,-.097,.04,-.058,0,.055,0,.10,.05,.118,.16],ink,.046,.10)
	cup.oval(0,.162,.12,.034,"f7e9ca",.055)
	cup.oval(0,.168,.085,.018,"a8744c",.073)
	return cup.finish(self)

func reset(active: bool) -> void:
	visible = active
	audio.stop()
	if cup_motion: cup_motion.kill()
	apron.position = APRON_REST
	apron.rotation = Vector3.ZERO
	seed_packet.hide()
	seed_packet.position = SEED_FOUND-Vector3.UP*.47
	second_cup.position = CUP_TABLE+Vector3(.28,.55,-.035)

func show_reward() -> void:
	apron.position = APRON_FOUND
	apron.rotation.z = -.13
	seed_packet.position = SEED_FOUND
	seed_packet.show()

func set_second_cup() -> void:
	if cup_motion: cup_motion.kill()
	play(preload("res://game/audio/lift.wav"),.84)
	cup_motion = create_tween().set_trans(Tween.TRANS_SINE)
	cup_motion.tween_property(second_cup,"position",CUP_TABLE+Vector3(.35,.68,-.02),.24)
	cup_motion.tween_property(second_cup,"position",CUP_TABLE+Vector3(.45,.55,-.01),.33)
	cup_motion.tween_callback(play.bind(preload("res://game/audio/paper_tap.wav"),.88))

func play(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()
