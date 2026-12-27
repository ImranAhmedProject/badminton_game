extends Node
## One set of actions for keyboard, gamepad and touch.
const KEYS := {
	"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE], "sprint": [KEY_SHIFT], "switch_camera": [KEY_C], "back": [KEY_ESCAPE],
}
const PAD := {"jump": JOY_BUTTON_A, "sprint": JOY_BUTTON_RIGHT_SHOULDER,
	"switch_camera": JOY_BUTTON_Y, "back": JOY_BUTTON_START}
const STICK := {"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
	"move_forward": [JOY_AXIS_LEFT_Y, -1.0], "move_back": [JOY_AXIS_LEFT_Y, 1.0]}

func _ready() -> void:
	for action in KEYS:
		InputMap.add_action(action, 0.2)
		for code in KEYS[action]:
			var key := InputEventKey.new()
			key.physical_keycode = code
			_bind(action, key)
	for action in PAD:
		var button := InputEventJoypadButton.new()
		button.button_index = PAD[action]
		_bind(action, button)
	for action in STICK:
		var motion := InputEventJoypadMotion.new()
		motion.axis = STICK[action][0]
		motion.axis_value = STICK[action][1]
		_bind(action, motion)

func _bind(action: String, event: InputEvent) -> void:
	event.device = -1
	InputMap.action_add_event(action, event)
