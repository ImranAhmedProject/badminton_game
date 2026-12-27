extends Resource
## BWF court dimensions in metres. X = across, Z = along, net at Z = 0.
@export var length := 13.4
@export var doubles_width := 6.1
@export var singles_width := 5.18
@export var short_service := 1.98
@export var doubles_service_inset := 0.76
@export var line_width := 0.04
@export var net_centre := 1.524
@export var post_height := 1.55

## Lines belong to the court, so a point on a line is in.
func is_in(point: Vector3, doubles: bool) -> bool:
	var width := doubles_width if doubles else singles_width
	return absf(point.x) <= width / 2.0 and absf(point.z) <= length / 2.0

## server_side: 1 = near (+Z), -1 = far (-Z). The target box is diagonal.
func is_in_service_court(point: Vector3, server_side: int, from_right: bool, doubles: bool) -> bool:
	var x := point.x * -server_side * (1 if from_right else -1)
	var z := point.z * -server_side
	var side := (doubles_width if doubles else singles_width) / 2.0
	var back := length / 2.0 - (doubles_service_inset if doubles else 0.0)
	return x >= -line_width / 2.0 and x <= side and z >= short_service and z <= back

func net_height(x: float) -> float:
	return lerpf(net_centre, post_height, pow(x / (doubles_width / 2.0), 2))
