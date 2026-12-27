extends Node
const PATH := "user://settings.cfg"
const VERSION := 1
var high_quality := not OS.has_feature("mobile")

func _ready() -> void:
	var file := ConfigFile.new()
	if file.load(PATH) == OK and file.get_value("meta", "version", 0) == VERSION:
		high_quality = bool(file.get_value("graphics", "high_quality", high_quality))
	apply()

func toggle_quality() -> void:
	high_quality = not high_quality
	apply()
	var file := ConfigFile.new()
	file.set_value("meta", "version", VERSION)
	file.set_value("graphics", "high_quality", high_quality)
	file.save(PATH)

func apply() -> void:
	get_tree().root.msaa_3d = Viewport.MSAA_4X if high_quality else Viewport.MSAA_DISABLED
