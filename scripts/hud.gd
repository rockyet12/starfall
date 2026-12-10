extends CanvasLayer

const CYAN := Color("5cf2ff")
const DIM := Color("7c8ea3")
const HOT := Color("ff7a5c")
const AMBER := Color("ffc35c")

var _score_label: Label
var _best_label: Label
var _lives_label: Label
var _title_panel: Control
var _over_panel: Control
var _over_score: Label


func _ready() -> void:
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_score_label = _label(root, "00000", 36, CYAN)
	_score_label.position = Vector2(34.0, 18.0)
	_score_label.size = Vector2(360.0, 48.0)

	_best_label = _label(root, "BEST 00000", 15, DIM)
	_best_label.position = Vector2(36.0, 64.0)
	_best_label.size = Vector2(360.0, 24.0)

	_lives_label = _label(root, "", 26, AMBER)
	_lives_label.anchor_left = 1.0
	_lives_label.anchor_right = 1.0
	_lives_label.offset_left = -320.0
	_lives_label.offset_right = -34.0
	_lives_label.offset_top = 18.0
	_lives_label.offset_bottom = 54.0
	_lives_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_build_title(root)
	_build_over(root)


func set_values(score: int, lives: int, best: int, max_lives: int) -> void:
	_score_label.text = "%05d" % score
	_best_label.text = "BEST %05d" % best
	_lives_label.text = "◆".repeat(maxi(lives, 0)) + "◇".repeat(maxi(max_lives - lives, 0))


func show_title(on: bool) -> void:
	_title_panel.visible = on


func show_game_over(on: bool, score: int, best: int) -> void:
	if on:
		_over_score.text = "SCORE %05d   ·   BEST %05d" % [score, best]
	_over_panel.visible = on


func _build_title(root: Control) -> void:
	_title_panel = _panel(root, Color(0.02, 0.03, 0.06, 0.82))
	var box := _box(_title_panel)
	_box_label(box, "STARFALL", 88, CYAN)
	_box_label(box, "DODGE THE RAIN  ·  COLLECT THE LIGHT", 18, DIM)
	box.add_child(_spacer(22.0))
	_box_label(box, "ARROWS OR WASD TO MOVE", 16, DIM)
	_blink(_box_label(box, "PRESS SPACE OR CLICK TO START", 22, AMBER))


func _build_over(root: Control) -> void:
	_over_panel = _panel(root, Color(0.03, 0.02, 0.04, 0.86))
	var box := _box(_over_panel)
	_box_label(box, "RUN ENDED", 64, HOT)
	_over_score = _box_label(box, "SCORE 00000   ·   BEST 00000", 24, CYAN)
	box.add_child(_spacer(18.0))
	_blink(_box_label(box, "PRESS SPACE OR CLICK TO FLY AGAIN", 20, AMBER))
	_over_panel.visible = false


func _panel(root: Control, bg: Color) -> Control:
	var layer := Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(layer)

	var rect := ColorRect.new()
	rect.color = bg
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)

	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(center)
	return layer


func _box(layer: Control) -> VBoxContainer:
	var center: CenterContainer = layer.get_node("Center")
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(box)
	return box


func _label(parent: Control, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _box_label(box: VBoxContainer, text: String, font_size: int, color: Color) -> Label:
	var label := _label(box, text, font_size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func _spacer(height: float) -> Control:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, height)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return spacer


func _blink(label: Label) -> void:
	var tween := create_tween().set_loops()
	tween.tween_property(label, "modulate:a", 0.3, 0.65)
	tween.tween_property(label, "modulate:a", 1.0, 0.65)
