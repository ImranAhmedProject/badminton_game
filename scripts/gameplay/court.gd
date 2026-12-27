extends Node3D
## Builds floor, lines, net and posts from CourtConfig.
const Config := preload("res://scripts/gameplay/court_config.gd")
var config := Config.new()

func _ready() -> void:
	var w := config.doubles_width
	var half := config.length / 2.0
	var lw := config.line_width
	_box(Vector3(12, 0.1, 19), Vector3(0, -0.07, 0), Color("24344d"), true)
	_box(Vector3(w, 0.1, config.length), Vector3(0, -0.055, 0), Color("1f7a5a"), true)
	for s in [-1, 1]:
		for width in [w, config.singles_width]:
			_line(Vector2(lw, config.length), Vector2(s * (width - lw) / 2.0, 0))
		for z in [half - lw / 2, half - config.doubles_service_inset - lw / 2, config.short_service + lw / 2]:
			_line(Vector2(w, lw), Vector2(0, s * z))
		_line(Vector2(lw, half - config.short_service), Vector2(0, s * (half + config.short_service) / 2))
	var segment := w / 12.0
	for i in 12:
		var x := -w / 2.0 + segment * (i + 0.5)
		var top := config.net_height(x)
		_box(Vector3(segment, 0.685, 0.01), Vector3(x, top - 0.4175, 0), Color(0.04, 0.05, 0.08, 0.55), true)
		_box(Vector3(segment, 0.075, 0.015), Vector3(x, top - 0.0375, 0), Color.WHITE)
	for s in [-1, 1]:
		_box(Vector3(0.06, config.post_height, 0.06), Vector3(s * w / 2, config.post_height / 2, 0), Color("e8b04b"), true)

func _line(size: Vector2, at: Vector2) -> void:
	_box(Vector3(size.x, 0.004, size.y), Vector3(at.x, 0, at.y), Color.WHITE)

func _box(size: Vector3, at: Vector3, color: Color, solid := false) -> void:
	var box := BoxMesh.new()
	box.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var mesh := MeshInstance3D.new()
	mesh.mesh = box
	mesh.material_override = material
	mesh.position = at
	add_child(mesh)
	if solid:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		body.add_child(collider)
		mesh.add_child(body)
