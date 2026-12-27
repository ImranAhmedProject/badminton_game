extends CharacterBody3D
## Movement, jumping, state machine and blended poses for a stand-in figure.
enum State { READY, RUN, SPRINT, JUMP, LAND }
const GRAVITY := 9.81
@export var run_speed := 4.2
@export var sprint_speed := 5.8
@export var acceleration := 28.0
@export var jump_speed := 3.3

var controlled := false
var side := 1.0  # 1 = near half, -1 = far half
var shirt := Color("3da5ff")
var state := State.READY
var stride := 0.0
var landing := 0.0
var hips: Node3D
var joints: Array[Node3D] = []  # torso, thighs, knees, arms, elbows (left first)
var pose := [0.84, -0.2, 0.45, 0.45, -0.85, -0.85, 0.5, 0.6, 1.0, 1.2]

func _ready() -> void:
	add_to_group("player")
	var shape := CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.75
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.875
	add_child(collider)
	rotation.y = 0.0 if side > 0 else PI
	_build_body()

func _physics_process(delta: float) -> void:
	var wish := Vector3.ZERO
	var sprinting := false
	if controlled:
		var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var view := get_viewport().get_camera_3d().global_basis
		var right := Vector3(view.x.x, 0, view.x.z).normalized()
		var forward := Vector3(-view.z.x, 0, -view.z.z).normalized()
		wish = right * input.x - forward * input.y
		sprinting = Input.is_action_pressed("sprint")
	var airborne := not is_on_floor()
	var speed := (sprint_speed if sprinting else run_speed) * (0.5 if landing > 0.0 else 1.0)
	var grip := acceleration * (0.2 if airborne else 1.0)
	var flat := Vector3(velocity.x, 0, velocity.z).move_toward(wish * speed, grip * delta)
	velocity.x = flat.x
	velocity.z = flat.z
	if airborne:
		velocity.y -= GRAVITY * delta
	elif controlled and landing <= 0.0 and Input.is_action_just_pressed("jump"):
		velocity.y = jump_speed
	var before := position
	move_and_slide()
	position.x = clampf(position.x, -4.5, 4.5)
	position.z = side * clampf(position.z * side, 0.3, 8.5)
	var travelled := Vector2(position.x - before.x, position.z - before.z).length()
	landing = maxf(landing - delta, 0.0)
	if airborne and is_on_floor():
		landing = 0.15
	_update_state(travelled / delta)
	var facing := 0.0 if side > 0 else PI
	if state == State.SPRINT:  # turn into a forward sprint, backpedal otherwise
		var turn := wrapf(atan2(-velocity.x, -velocity.z) - facing, -PI, PI)
		if absf(turn) <= PI / 2:
			facing += turn
	rotation.y = lerp_angle(rotation.y, facing, 1.0 - exp(-12.0 * delta))
	stride += travelled * 4.2
	_animate(delta)

func _update_state(speed: float) -> void:
	if not is_on_floor():
		state = State.JUMP
	elif landing > 0.0:
		state = State.LAND
	elif speed > run_speed + 0.3:
		state = State.SPRINT
	elif speed > 0.3:
		state = State.RUN
	else:
		state = State.READY

# Pose: hip height, torso, thigh L/R, knee L/R, arm L/R, elbow L/R (radians).
func _animate(delta: float) -> void:
	var target: Array
	match state:
		State.READY:
			var breathe := sin(Time.get_ticks_msec() / 300.0) * 0.008
			target = [0.84 + breathe, -0.2, 0.45, 0.45, -0.85, -0.85, 0.5, 0.6, 1.0, 1.2]
		State.RUN, State.SPRINT:
			var fast := state == State.SPRINT
			var swing := sin(stride) * (0.9 if fast else 0.6)
			var knee_l := -0.2 - maxf(cos(stride), 0.0) * 1.2
			var knee_r := -0.2 - maxf(-cos(stride), 0.0) * 1.2
			target = [0.88, -0.35 if fast else -0.18, swing, -swing, knee_l, knee_r,
				-swing, 0.6 + swing * 0.4, 1.0, 1.1]
		State.JUMP:
			target = [0.92, 0.08, 0.5, 0.2, -1.1, -0.7, 1.6, 2.6, 0.4, 0.5]
		State.LAND:
			target = [0.72, -0.35, 0.8, 0.8, -1.5, -1.5, 0.4, 0.5, 0.9, 1.0]
	var blend := 1.0 - exp(-18.0 * delta)
	for i in pose.size():
		pose[i] = lerpf(pose[i], target[i], blend)
	hips.position.y = pose[0]
	for i in joints.size():
		joints[i].rotation.x = pose[i + 1]

func _build_body() -> void:
	var skin := Color("b97a55")
	var shorts := Color("1b2233")
	hips = _pivot(self, Vector3(0, pose[0], 0))
	_part(hips, _capsule(0.15, 0.32), Vector3.ZERO, shorts)
	var torso := _pivot(hips, Vector3.ZERO)
	_part(torso, _capsule(0.17, 0.62), Vector3(0, 0.33, 0), shirt)
	_part(torso, _capsule(0.12, 0.25), Vector3(0, 0.76, 0), skin)
	_part(torso, _capsule(0.125, 0.25), Vector3(0, 0.8, 0.03), Color("1c120b"))
	var thighs: Array[Node3D] = []
	var knees: Array[Node3D] = []
	var arms: Array[Node3D] = []
	var elbows: Array[Node3D] = []
	for x in [-1.0, 1.0]:
		var thigh := _pivot(hips, Vector3(x * 0.11, 0, 0))
		_part(thigh, _capsule(0.07, 0.48), Vector3(0, -0.22, 0), skin)
		_part(thigh, _capsule(0.09, 0.28), Vector3(0, -0.09, 0), shorts)
		var knee := _pivot(thigh, Vector3(0, -0.44, 0))
		_part(knee, _capsule(0.06, 0.46), Vector3(0, -0.21, 0), skin)
		var shoe := BoxMesh.new()
		shoe.size = Vector3(0.12, 0.09, 0.26)
		_part(knee, shoe, Vector3(0, -0.43, -0.05), Color.WHITE)
		var arm := _pivot(torso, Vector3(x * 0.23, 0.55, 0))
		_part(arm, _capsule(0.055, 0.32), Vector3(0, -0.13, 0), shirt)
		var elbow := _pivot(arm, Vector3(0, -0.28, 0))
		_part(elbow, _capsule(0.042, 0.3), Vector3(0, -0.13, 0), skin)
		thighs.append(thigh)
		knees.append(knee)
		arms.append(arm)
		elbows.append(elbow)
	joints = [torso]
	for pair in [thighs, knees, arms, elbows]:
		joints.append_array(pair)
	# Racket in the right hand.
	var racket := _pivot(elbows[1], Vector3(0, -0.27, 0))
	racket.rotation.x = 0.8
	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.012
	shaft.bottom_radius = 0.012
	shaft.height = 0.42
	_part(racket, shaft, Vector3(0, -0.2, 0), Color("e8e8ee"))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.095
	ring.outer_radius = 0.112
	var frame := _part(racket, ring, Vector3(0, -0.54, 0), Color("ffd166"))
	frame.rotation.x = PI / 2
	frame.scale.z = 1.25

func _pivot(parent: Node3D, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = at
	parent.add_child(node)
	return node

func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return mesh

func _part(parent: Node3D, mesh: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node
