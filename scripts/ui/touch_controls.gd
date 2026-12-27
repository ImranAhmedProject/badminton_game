extends Control
## On-screen joystick and buttons. They press the same actions as keys and gamepads.
const RADIUS := 110.0
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
var stick_finger := -1
var stick := Vector2.ZERO
var held := {}  # finger index -> action

func _ready() -> void:
	add_to_group("touch")
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE

func _center() -> Vector2:
	return Vector2(190, size.y - 170)

func _buttons() -> Dictionary:
	return {"jump": [Vector2(size.x - 150, size.y - 170), 80.0, "Jump"],
		"sprint": [Vector2(size.x - 330, size.y - 110), 64.0, "Sprint"]}

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed:
			if event.index == stick_finger:
				stick_finger = -1
				_set_stick(_center())
			elif held.has(event.index):
				Input.action_release(held[event.index])
				held.erase(event.index)
		elif stick_finger < 0 and event.position.distance_to(_center()) < RADIUS * 1.6:
			stick_finger = event.index
			_set_stick(event.position)
		else:
			var buttons := _buttons()
			for action in buttons:
				if event.position.distance_to(buttons[action][0]) <= buttons[action][1]:
					held[event.index] = action
					Input.action_press(action)
		queue_redraw()
	elif event is InputEventScreenDrag and event.index == stick_finger:
		_set_stick(event.position)

func _set_stick(at: Vector2) -> void:
	stick = ((at - _center()) / RADIUS).limit_length(1.0)
	var strength := [-stick.x, stick.x, -stick.y, stick.y]
	for i in 4:
		if strength[i] > 0.0:
			Input.action_press(MOVES[i], strength[i])
		else:
			Input.action_release(MOVES[i])
	queue_redraw()

func _exit_tree() -> void:
	for action in MOVES + held.values():
		Input.action_release(action)

func _draw() -> void:
	draw_circle(_center(), RADIUS, Color(1, 1, 1, 0.15))
	draw_circle(_center() + stick * RADIUS, 48, Color(1, 1, 1, 0.5))
	for button in _buttons().values():
		draw_circle(button[0], button[1], Color(1, 1, 1, 0.2))
		draw_string(ThemeDB.fallback_font, button[0] + Vector2(-button[1], 9), button[2],
			HORIZONTAL_ALIGNMENT_CENTER, button[1] * 2, 26)
