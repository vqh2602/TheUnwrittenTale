extends Node3D

const Art = preload("res://game/art/woodland.gd")
const Cat = preload("res://game/cat_scene.gd")
const CENTER := Vector3(-1.83,.06,-2.33)
var cottage: MeshInstance3D
var glow: MeshInstance3D
var flames: Array[MeshInstance3D] = []
var light := OmniLight3D.new()
var audio := AudioStreamPlayer.new()

func _ready() -> void:
	audio.bus = &"SFX"
	add_child(audio)
	var paper := Art.new()
	paper.place(CENTER)
	paper.cut([-1.16,0,1.16,0,1.16,1.26,0,2.26,-1.16,1.26],"dfbc85",-.12,1.48)
	paper.rect(-1.16,0,2.32,.12,"825539",-.08,.12)
	paper.rect(-.34,.02,.68,1.07,"794c36",-.02,.12)
	for i in 4:
		paper.rect(-.30+i*.147,.06,.12,.98,"9f643f",.013,.035)
	paper.oval(.18,.50,.034,.037,"d39b56",.046)
	for side in [-1,1]:
		paper.rect(side*.72-.25,.54,.50,.57,"784c36",-.015,.04)
		paper.rect(side*.72-.19,.60,.38,.43,"505957",.014,.018)
		paper.rect(side*.72-.22,.56,.44,.063,"a5744e",.04,.05)
		paper.place(CENTER)
		paper.frame = paper.frame.translated_local(Vector3(0,2.25,.24)).rotated_local(Vector3.BACK,-side*.71).rotated_local(Vector3.RIGHT,PI/2)
		for row in 5:
			var x: float = side*row*.31
			for shingle in 6:
				var y := -2.06+shingle*.345
				paper.cut([x,y,x+side*.37,y,x+side*.41,y+.13,x+side*.40,y+.26,x+side*.31,y+.36,x,y+.36],
					["9a4d34","a45737","b46a45"][(row+shingle)%3],-.048*row,.044)
		paper.place(CENTER)
	for i in 3:
		var at := CENTER+Vector3(-.70+i*.67,0,.76)
		paper.place(at)
		paper.cut([-.23,.38,-.17,.055,.16,.055,.23,.38],["ae7351","9a6046","b97f51"][i],0,.26)
		paper.oval(0,.39,.25,.057,"6a4a36",.019)
		paper.rect(-.024,.40,.046,.47,"62834d",.023,.028)
		for side in [-1,1]:
			paper.oval(.105*side,.66,.15,.081,"82964f",.038)
		paper.oval(0,.88,.094,.136,"69884c",.036)
	for i in 4:
		paper.place(CENTER+Vector3(-.81+i*.54,1.35,.15))
		paper.rect(-.025,.13,.05,.15,"856340",0,.072)
		paper.oval(0,.065,.111,.122,"936841",.037)
		paper.oval(0,.069,.077,.094,"593f32",.065)
		var lamp := Art.new()
		lamp.frame = paper.frame
		lamp.oval(0,.069,.074,.091,"ffd071",.082)
		flames.append(lamp.finish(self))
	cottage = paper.finish(self)

	var windows := Art.new()
	windows.place(CENTER)
	for side in [-1,1]:
		var x: float = side*.72
		windows.rect(x-.178,.601,.356,.412,"ffd383",.038,.018)
		windows.rect(x-.020,.60,.04,.42,"955d3c",.062,.026)
		windows.rect(x-.19,.789,.38,.043,"955d3c",.062,.026)
	glow = windows.finish(self)
	light.position = CENTER+Vector3(0,1.06,.84)
	light.light_color = Color("ffc975")
	light.light_energy = .74
	light.omni_range = 2.32
	add_child(light)
	var cat := Cat.build_cat(self)
	cat.position = CENTER+Vector3(-.93,.01,1.13)

func awaken() -> void:
	for lamp in flames: lamp.show()
	glow.show()
	light.show()

func reset(active: bool) -> void:
	visible = active
	for lamp in flames: lamp.hide()
	glow.hide()
	light.hide()
	audio.stop()

func play(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()
