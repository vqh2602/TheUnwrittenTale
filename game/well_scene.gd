extends Node3D

const Art = preload("res://game/art/woodland.gd")
const CENTER := Vector3(-1.94,.06,-2.03)
const LOW := .19
const HIGH := .93
const CUP_X := [-.31,.32]
var masonry: MeshInstance3D
var water: MeshInstance3D
var float_ring: MeshInstance3D
var bucket: MeshInstance3D
var seeds: MeshInstance3D
var cups: Array[MeshInstance3D] = []
var audio := AudioStreamPlayer.new()

func _ready() -> void:
	add_child(audio)
	audio.bus = &"SFX"
	var wall := Art.new()
	var stones := ["9b8a68","b1a281","c2ab83","a58e72"]
	for row in 4:
		var floor_y := .225*row
		for i in 11:
			var angle := TAU*i/11.0+row*.26+.018
			var end := angle+TAU/11.0-.035
			var inner := .72
			var outer := 1.02+.034*sin(i*3+row)
			wall.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),CENTER+Vector3.UP*(floor_y+.212))
			wall.cut([inner*cos(angle),inner*sin(angle),outer*cos(angle),outer*sin(angle),
				outer*cos(end),outer*sin(end),inner*cos(end),inner*sin(end)],
				stones[(i+row*3)%4],0,.21)
	wall.place(CENTER+Vector3(0,0,-.45))
	for x in [-.92,.81]:
		wall.rect(x,0,.13,2.17,"795138",0,.16)
		wall.rect(x+.024,.04,.036,2.05,"9f7047",.01,.008)
	wall.cut([-1.08,1.94,1.05,1.94,1.0,2.15,-.94,2.23],"95603d",.018,.18)
	wall.rect(-.15,1.91,.30,.27,"644731",.11,.07)
	wall.oval(0,2.048,.078,.078,"d6b669",.17)
	wall.rect(-.021,.8,.042,1.19,"aa7549",.13,.017)
	masonry = wall.finish(self)

	var pool := Art.new()
	pool.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3.ZERO)
	pool.oval(0,0,.711,.711,"4d908b",0,0)
	for i in 5:
		pool.rect(-.32+i*.075,-.32+i*.13,.20+.05*sin(i),.013,"86bbb0",.014,.004)
	water = pool.finish(self)

	var buoy := Art.new()
	buoy.frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3.ZERO)
	buoy.oval(0,0,.24,.17,"bd8c45",0)
	buoy.oval(0,0,.17,.12,"e3bd72",.031)
	float_ring = buoy.finish(self)

	var pail := Art.new()
	pail.cut([-.26,.31,-.20,.04,.17,.04,.25,.31],"774a30",0,.15)
	pail.oval(0,.31,.27,.057,"926740",.031)
	pail.oval(0,.325,.20,.033,"48372c",.065)
	pail.rect(-.20,.09,.39,.043,"555442",.054,.143)
	for i in 4:
		pail.rect(-.17+i*.104,.143,.014,.14,"c79656",.091,.005)
	bucket = pail.finish(self)

	var packet := Art.new()
	packet.cut([-.092,-.119,.094,-.109,.091,.071,.012,.112,-.086,.079],"f0cc78",0,.023)
	packet.cut([-.041,-.02,-.022,.027,.052,.053,.043,-.011,.012,-.046],"607649",.018,.007)
	seeds = packet.finish(self)

	for i in 2:
		var tray := Art.new()
		tray.place(CENTER+Vector3(CUP_X[i],.02,1.25))
		var height := .34+.12*i
		tray.cut([-.24,height,-.18,0,.18,0,.23,height],"ae7950",0,.3)
		tray.oval(0,height,.235,.047,"c39261",.014)
		tray.oval(0,height,.18,.028,"674933",.037)
		tray.finish(self)
		var level_card := Art.new()
		level_card.rect(-.135,0,.27,height*.66,"65a7a0",0,.011)
		var jug := level_card.finish(self)
		jug.position = CENTER+Vector3(CUP_X[i],.07,1.27)
		cups.append(jug)

func sync(cells: Array) -> void:
	for i in 2:
		cups[i].visible = cells[i] > 0
		cups[i].scale.y = maxf(.001,float(cells[i])/(3.0 if i == 0 else 5.0))

func reset(active: bool, cells: Array) -> void:
	visible = active
	audio.stop()
	if not active: return
	sync(cells)
	water.position = CENTER+Vector3.UP*LOW
	float_ring.position = CENTER+Vector3(.07,LOW+.07,.14)
	set_bucket(LOW)
	seeds.hide()

func set_bucket(y: float) -> void:
	bucket.position = CENTER+Vector3(-.11,y,.22)
	seeds.position = CENTER+Vector3(.16,y-.11,.32)

func show_reward() -> void:
	water.position.y = CENTER.y+HIGH
	float_ring.position.y = CENTER.y+HIGH+.07
	set_bucket(HIGH+.12)
	seeds.position.y = CENTER.y+HIGH+.52
	seeds.show()

func play(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()
