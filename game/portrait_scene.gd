extends Node3D

const Art = preload("res://game/art/woodland.gd")
const CUES := {
	"lift": preload("res://game/audio/lift.wav"),
	"slide": preload("res://game/audio/slide.wav"),
	"turn": preload("res://game/audio/turn.wav"),
	"robin": preload("res://game/audio/robin.wav"),
	"name": preload("res://game/audio/name.wav"),
}
var robin: MeshInstance3D
var scraps := Node3D.new()
var effects := AudioStreamPlayer.new()
var music := AudioStreamPlayer.new()
var hop: Tween
var flutter: Tween
const PERCH := Vector3(-.67,.07,1.44)

func _ready() -> void:
	add_child(effects)
	effects.bus = &"SFX"
	add_child(music)
	music.bus = &"Music"
	var bird := Art.new()
	for x in [-.07,.07]:
		bird.rect(x,0,.024,.17,"60382b")
		bird.rect(x,.01,.09,.023,"60382b")
	bird.cut([-.12,.16,-.52,.42,-.36,.4,-.48,.51,-.06,.33],"234449")
	bird.oval(0,.29,.27,.21,"315455",.02)
	bird.oval(.07,.255,.206,.162,"ffe3ac",.044)
	bird.oval(.12,.46,.194,.19,"304349",.065)
	bird.oval(.164,.403,.153,.155,"dc5828",.09)
	bird.cut([.29,.48,.45,.424,.29,.398],"ffb938",.11)
	bird.oval(.19,.5,.048,.05,"30242a",.12)
	bird.oval(.204,.519,.015,.016,"fffbd9",.14)
	bird.cut([.04,.38,-.09,.416,-.33,.284,-.22,.274,-.27,.204,-.14,.216,-.16,.163,-.023,.218,.05,.3],"407472",.115)
	bird.cut([-.02,.349,-.205,.28,-.093,.294],"bcd18a",.14)
	robin = bird.finish(self)
	robin.name = "Robin"
	robin.position = PERCH
	robin.rotation.x = -.31
	add_child(scraps)
	scraps.position = Vector3(.37,.23,1.03)
	for i in 6:
		var sheet := Art.new()
		sheet.cut([-.107,-.09,.1,-.08,.1,.08,.04,.066,0,.092,-.105,.08],"ffeabd",0,.014)
		sheet.cut([-.093,-.068,.076,-.063,.072,.06,-.024,.016],["375469","ad392a","dea448"][i%3],.007,.006)
		var piece := sheet.finish(scraps)
		var angle := TAU*i/6
		piece.position = Vector3(.49*cos(angle),.06*(i%2),.37*sin(angle))
		piece.rotation = Vector3(-.66,angle*.15,angle)
	flutter = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	flutter.tween_property(scraps,"position:y",.33,1.3)
	flutter.tween_property(scraps,"position:y",.23,1.3)

func play(cue: String, pitch := 1.0) -> void:
	var player := music if cue == "name" else effects
	player.stream = CUES[cue]
	player.pitch_scale = pitch
	player.play()

func greet() -> void:
	play("robin")
	if hop: hop.kill()
	robin.position = PERCH
	hop = create_tween().set_trans(Tween.TRANS_SINE)
	hop.tween_property(robin,"position",PERCH+Vector3(.08,.24,0),.16)
	hop.parallel().tween_property(robin,"rotation:z",-.23,.16)
	hop.tween_property(robin,"position",PERCH,.19)
	hop.parallel().tween_property(robin,"rotation:z",0.0,.24)

func reset(active: bool) -> void:
	visible = active
	if hop: hop.kill()
	robin.position = PERCH
	robin.rotation.z = 0
	effects.stop()
	music.stop()
	scraps.show()
	if active: flutter.play()
	else: flutter.pause()
