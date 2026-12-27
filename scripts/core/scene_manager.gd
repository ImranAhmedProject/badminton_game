extends Node
const MENU := "res://scenes/menus/main_menu.tscn"
const COURT := "res://scenes/gameplay/court_view.tscn"
var doubles := false

func go_to(path: String) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
