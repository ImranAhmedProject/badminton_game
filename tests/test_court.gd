extends SceneTree
const Config := preload("res://scripts/gameplay/court_config.gd")
var failed := 0
var total := 0

func check(ok: bool, label: String) -> void:
	total += 1
	if not ok:
		failed += 1
		print("FAIL: ", label)

func _init() -> void:
	var c := Config.new()
	check(c.is_in(Vector3(3.05, 0, 6.7), true), "doubles corner in")
	check(not c.is_in(Vector3(3.0, 0, 0), false), "singles wide out")
	check(not c.is_in(Vector3(0, 0, 6.71), true), "long out")
	check(c.is_in_service_court(Vector3(-1, 0, -3), 1, true, false), "diagonal serve")
	check(not c.is_in_service_court(Vector3(1, 0, -3), 1, true, false), "wrong box")
	check(c.is_in_service_court(Vector3(1, 0, 3), -1, true, false), "far side serve")
	check(not c.is_in_service_court(Vector3(-1, 0, -6.2), 1, true, true), "doubles long serve")
	check(c.is_in_service_court(Vector3(-1, 0, -6.2), 1, true, false), "singles deep serve")
	check(not c.is_in_service_court(Vector3(-1, 0, -1.9), 1, true, false), "short serve")
	check(is_equal_approx(c.net_height(0), 1.524), "net centre")
	check(is_equal_approx(c.net_height(3.05), 1.55), "net at post")
	print("%d/%d passed" % [total - failed, total])
	quit(1 if failed else 0)
