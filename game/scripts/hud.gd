extends CanvasLayer
## Flight-test HUD: stamina bar, current state, noise, prompts and controls.

@export var pigeon_path: NodePath

var _pigeon: Node
var _stamina_bar: ProgressBar
var _state_label: Label
var _prompt_label: Label


func _ready() -> void:
	_pigeon = get_node_or_null(pigeon_path)

	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)

	var title := Label.new()
	title.text = "Stamina"
	box.add_child(title)

	_stamina_bar = ProgressBar.new()
	_stamina_bar.custom_minimum_size = Vector2(240, 18)
	_stamina_bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.3, 0.8, 0.4)
	_stamina_bar.add_theme_stylebox_override("fill", fill)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.15, 0.15, 0.15)
	_stamina_bar.add_theme_stylebox_override("background", back)
	box.add_child(_stamina_bar)

	_state_label = Label.new()
	box.add_child(_state_label)

	_prompt_label = Label.new()
	_prompt_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	box.add_child(_prompt_label)

	var help := Label.new()
	help.text = "WASD move   Mouse look   Space hop, hold to climb\nHold click boost   Hold right click nose dive\nHold Shift glide   E perch   Esc free mouse"
	help.add_theme_font_size_override("font_size", 12)
	box.add_child(help)


func _process(_delta: float) -> void:
	if _pigeon == null:
		return
	_stamina_bar.max_value = _pigeon.max_stamina
	_stamina_bar.value = _pigeon.stamina
	var noise_text := "loud" if _pigeon.noise > 0.5 else "quiet"
	var boost_text := "   Boosting" if _pigeon.boosting else ""
	_state_label.text = "%s%s   Noise: %s" % [_pigeon.state_name(), boost_text, noise_text]
	if _pigeon.state_name() == "Perched":
		_prompt_label.text = "Space or E: take off"
	elif _pigeon.nearest_perch_in_range() != null:
		_prompt_label.text = "E: perch"
	else:
		_prompt_label.text = ""
