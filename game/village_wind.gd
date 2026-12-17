extends Node3D

const Art = preload("res://game/art/woodland.gd")
const GUST_SOUND = preload("res://game/audio/village_wind.wav")
const GUST_DURATION := 3.4
const LEAF_COUNT := 12

var scenery: MeshInstance3D
var can_start: Callable
var leaf_batch := MultiMeshInstance3D.new()
var audio := AudioStreamPlayer.new()
var rng := RandomNumberGenerator.new()
var origins := PackedVector3Array()
var speeds := PackedFloat32Array()
var sizes := PackedFloat32Array()
var delays := PackedFloat32Array()
var clock := 0.0
var gust_age := GUST_DURATION
var until_gust := 6.0

func _ready() -> void:
	var leaf := Art.new()
	leaf.leaf(.42,"d5a353")
	var model := leaf.finish(self)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = model.mesh
	batch.instance_count = LEAF_COUNT
	batch.visible_instance_count = 0
	model.queue_free()
	leaf_batch.multimesh = batch
	leaf_batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(leaf_batch)
	audio.stream = GUST_SOUND
	audio.bus = &"Ambience"
	audio.volume_db = -5
	add_child(audio)

func _process(delta: float) -> void:
	clock += delta
	scenery.set_instance_shader_parameter(&"breeze_clock",clock)
	if gust_age < GUST_DURATION:
		gust_age += delta
		if gust_age >= GUST_DURATION:
			leaf_batch.multimesh.visible_instance_count = 0
			scenery.set_instance_shader_parameter(&"gust_center",-100.0)
			until_gust = rng.randf_range(14.0,23.0)
			return
		scenery.set_instance_shader_parameter(&"gust_center",lerpf(-9.0,9.0,gust_age/GUST_DURATION))
		update_leaves()
	elif can_start.call():
		until_gust -= delta
		if until_gust <= 0:
			start_gust()

func start_gust() -> void:
	gust_age = 0
	origins.clear()
	speeds.clear()
	sizes.clear()
	delays.clear()
	for i in LEAF_COUNT:
		origins.append(Vector3(rng.randf_range(-5.8,-3.7),rng.randf_range(.27,1.55),
			rng.randf_range(.44,3.5)))
		speeds.append(rng.randf_range(2.65,3.7))
		sizes.append(rng.randf_range(.65,1.22))
		delays.append(.12+i*.075)
	update_leaves()
	leaf_batch.multimesh.visible_instance_count = LEAF_COUNT
	audio.play()

func update_leaves() -> void:
	for i in LEAF_COUNT:
		var age := gust_age-delays[i]
		var fade := smoothstep(0.0,.21,age) * (1.0-smoothstep(2.15,2.43,age))
		var roll := age*(3.8+i%3)+i*1.7
		var position := origins[i] + Vector3(age*speeds[i],
			.24*sin(age*5+i)+.21*age,.33*age+.24*sin(roll*.5))
		var rotation := Basis.from_euler(Vector3(roll*.79,roll,-1.15+.28*cos(roll)))
		var scale := Vector3.ONE * maxf(.001,sizes[i]*fade)
		leaf_batch.multimesh.set_instance_transform(i,Transform3D(rotation.scaled(scale),position))
