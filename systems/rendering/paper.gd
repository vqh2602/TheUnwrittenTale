extends RefCounted

static var material: ShaderMaterial
var surface := SurfaceTool.new()
var flat := false
var wind_response := 0.0
var wind_root_y := 0.0
var frame := Transform3D.IDENTITY

func _init() -> void:
	if not material:
		material = ShaderMaterial.new()
		material.shader = preload("res://systems/rendering/paper.gdshader")
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)

func place(at: Vector3, size := 1.0, yaw := 0.0) -> void:
	frame = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), at)

func triangle(a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	surface.set_normal((c-a).cross(b-a).normalized())
	var linear := tint.srgb_to_linear()
	for v in [a,b,c]:
		# The opaque shader uses vertex alpha as the flex weight.
		var weight := wind_response * maxf(0.0,v.y-wind_root_y)
		surface.set_color(Color(linear.r,linear.g,linear.b,minf(weight,1.0)))
		surface.add_vertex(v)

# Coordinates are in the sheet's local plane. Positive depth faces the viewer.
func cut(points: Array, ink: String, z := 0.0, thickness := 0.035) -> void:
	var outline := PackedVector2Array()
	for i in range(0,points.size(),2):
		outline.append(Vector2(points[i],points[i+1]))
	var ids := Geometry2D.triangulate_polygon(outline)
	assert(not ids.is_empty(),str(points))
	var tint := Color(ink)
	var relief := not flat and thickness > .01
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	for v in outline:
		front.append(frame * Vector3(v.x,v.y,z))
		back.append(frame * Vector3(v.x,v.y,z-thickness))
	for i in range(0,ids.size(),3):
		var a := ids[i]
		var b := ids[i+1]
		var c := ids[i+2]
		triangle(front[a],front[c],front[b],tint)
		if relief: triangle(back[a],back[b],back[c],tint)
	if not relief: return
	for i in front.size():
		triangle(front[i-1],front[i],back[i],tint.lightened(.14))
		triangle(back[i],back[i-1],front[i-1],tint.lightened(.14))

func rect(x: float,y: float,w: float,h: float,ink: String,z := 0.0,d := .035) -> void:
	cut([x,y,x+w,y,x+w,y+h,x,y+h],ink,z,d)

func oval(x: float,y: float,w: float,h: float,ink: String,z := 0.0, scallop := 0.0) -> void:
	var points := []
	var steps := 36 if scallop > 0 and w > .5 else 16
	for i in steps:
		var angle := TAU*i/steps
		var r := 1.0 + scallop*cos(9*angle)
		points.append_array([x+w*cos(angle)*r,y+h*sin(angle)*r])
	cut(points,ink,z)

func finish(parent: Node) -> MeshInstance3D:
	var model := MeshInstance3D.new()
	surface.index()
	model.mesh = surface.commit()
	parent.add_child(model)
	return model
