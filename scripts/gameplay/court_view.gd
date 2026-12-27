extends Node3D
const Court := preload("res://scripts/gameplay/court.gd")
const Player := preload("res://scripts/player/player_controller.gd")
const Touch := preload("res://scripts/ui/touch_controls.gd")
const VIEWS := [
	[Vector3(0, 5.5, 11.5), Vector3(0, 0, 1)],
	[Vector3(12, 4, 0), Vector3(0, 0.8, 0)],
]
var camera := Camera3D.new()
var view := 0

func _ready() -> void:
	add_child(Court.new())
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("0f1a2e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b8c4d6")
	env.ambient_light_energy = 0.6
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-60, 30, 0)
	sun.shadow_enabled = SettingsManager.high_quality
	add_child(sun)
	camera.fov = 50
	add_child(camera)
	_apply_view()
	_add_spawns()
	_add_hud()

func _add_spawns() -> void:
	var spots := [Vector3(0.9, 0, 2.9), Vector3(-0.9, 0, -2.9)]
	if SceneManager.doubles:
		spots += [Vector3(-1.4, 0, 4.4), Vector3(1.4, 0, -4.4)]
	for spot in spots:
		var marker := Marker3D.new()
		marker.position = spot
		marker.add_to_group("spawn")
		var disc := CylinderMesh.new()
		disc.top_radius = 0.3
		disc.bottom_radius = 0.3
		disc.height = 0.02
		var material := StandardMaterial3D.new()
		material.albedo_color = Color("3da5ff") if spot.z > 0 else Color("ff7a45")
		var mesh := MeshInstance3D.new()
		mesh.mesh = disc
		mesh.material_override = material
		mesh.position.y = 0.012
		marker.add_child(mesh)
		add_child(marker)
		var player := Player.new()
		player.controlled = spot == spots[0]
		player.side = signf(spot.z)
		player.shirt = material.albedo_color
		player.position = spot
		add_child(player)

func _add_hud() -> void:
	var row := HBoxContainer.new()
	row.position = Vector2(24, 24)
	row.add_theme_constant_override("separation", 16)
	for item in [["Change camera", _next_view], ["Back to menu", _menu]]:
		var button := Button.new()
		button.text = item[0]
		button.custom_minimum_size = Vector2(200, 64)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(item[1])
		row.add_child(button)
	var hud := CanvasLayer.new()
	hud.add_child(row)
	var touch := Touch.new()
	touch.visible = DisplayServer.is_touchscreen_available()
	hud.add_child(touch)
	if not touch.visible:
		var hint := Label.new()
		hint.text = "Move: WASD or arrows. Sprint: Shift. Jump: Space. Camera: C."
		hint.anchor_top = 1.0
		hint.anchor_bottom = 1.0
		hint.offset_left = 24
		hint.offset_top = -48
		hud.add_child(hint)
	add_child(hud)

func _apply_view() -> void:
	camera.look_at_from_position(VIEWS[view][0], VIEWS[view][1])

func _next_view() -> void:
	view = (view + 1) % VIEWS.size()
	_apply_view()

func _menu() -> void:
	SceneManager.go_to(SceneManager.MENU)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_camera"):
		_next_view()
	elif event.is_action_pressed("back"):
		_menu()
