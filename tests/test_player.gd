extends SceneTree
var failed := 0
var total := 0

func check(ok: bool, label: String) -> void:
	total += 1
	if not ok:
		failed += 1
		print("FAIL: ", label)

func step(frames: int) -> void:
	for i in frames:
		await physics_frame

func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func touch(pad: Control, finger: int, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = down
	pad._input(event)

func _initialize() -> void:
	await process_frame
	var view: Node = load("res://scenes/gameplay/court_view.tscn").instantiate()
	root.add_child(view)
	await step(40)
	var me: CharacterBody3D = get_nodes_in_group("player")[0]
	var other: CharacterBody3D = get_nodes_in_group("player")[1]
	var other_start := other.position
	check(me.is_on_floor() and me.state == me.State.READY, "starts ready on floor")

	var z := me.position.z
	Input.action_press("move_forward")
	await step(20)
	check(me.position.z < z - 0.5 and me.state == me.State.RUN, "runs toward net")
	await step(90)
	check(me.position.z >= 0.29, "stays on own half")
	Input.action_release("move_forward")

	Input.action_press("move_right")
	await step(20)
	check(absf(me.velocity.x - me.run_speed) < 0.1, "run speed")
	Input.action_release("move_right")
	Input.action_press("move_left")
	Input.action_press("sprint")
	await step(30)
	check(absf(me.velocity.x + me.sprint_speed) < 0.1 and me.state == me.State.SPRINT, "sprint")
	Input.action_release("move_left")
	Input.action_release("sprint")
	await step(30)
	check(me.velocity.length() < 0.1 and me.state == me.State.READY, "stops")

	Input.action_press("jump")
	var top := 0.0
	var jumped := false
	for i in 60:
		await physics_frame
		top = maxf(top, me.position.y)
		jumped = jumped or me.state == me.State.JUMP
	Input.action_release("jump")
	check(jumped and top > 0.4 and top < 0.7, "jump height")
	check(me.is_on_floor() and me.state == me.State.READY, "lands")

	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	send(key)
	check(Input.is_action_pressed("move_forward"), "keyboard mapping")
	key.pressed = false
	send(key)
	var axis := InputEventJoypadMotion.new()
	axis.axis = JOY_AXIS_LEFT_X
	axis.axis_value = 1.0
	send(axis)
	check(Input.get_action_strength("move_right") > 0.9, "gamepad stick")
	axis.axis_value = 0.0
	send(axis)
	check(not Input.is_action_pressed("move_right"), "stick release")

	var pad: Control = get_first_node_in_group("touch")
	var center := Vector2(190, pad.size.y - 170)
	touch(pad, 0, center + Vector2(110, 0), true)
	touch(pad, 1, Vector2(pad.size.x - 150, pad.size.y - 170), true)
	check(Input.get_action_strength("move_right") > 0.9 and Input.is_action_pressed("jump"), "two-finger touch")
	touch(pad, 0, center, false)
	touch(pad, 1, center, false)
	check(not Input.is_action_pressed("move_right") and not Input.is_action_pressed("jump"), "touch release")
	check(other.position.distance_to(other_start) < 0.05, "other figure stays put")

	print("%d/%d passed" % [total - failed, total])
	quit(1 if failed else 0)
