extends Control

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("0f1a2e")
	background.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	center.add_child(column)
	var title := Label.new()
	title.text = "Badminton Pro 3D"
	title.add_theme_font_size_override("font_size", 64)
	column.add_child(title)
	_button(column, "Singles court", func(): _open(false))
	_button(column, "Doubles court", func(): _open(true))
	var quality := _button(column, "", func(): SettingsManager.toggle_quality())
	quality.pressed.connect(func(): quality.text = _quality_text())
	quality.text = _quality_text()

func _button(parent: Node, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(420, 72)
	button.add_theme_font_size_override("font_size", 26)
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _quality_text() -> String:
	return "Graphics: High" if SettingsManager.high_quality else "Graphics: Low"

func _open(doubles: bool) -> void:
	SceneManager.doubles = doubles
	SceneManager.go_to(SceneManager.COURT)
