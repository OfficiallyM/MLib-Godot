extends LineEdit

# A text field for one number. What is being typed is left alone, so that "1." and "-" work.

const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")

signal changed(value: float)

var decimals := 2
var lowest := -INF
var highest := INF
# What the number is multiplied by to show it. 100 for percentages.
var shown_scale := 1.0

var _value := 0.0


func _init() -> void:
	alignment = HORIZONTAL_ALIGNMENT_RIGHT
	context_menu_enabled = false
	select_all_on_focus = true
	custom_minimum_size = Vector2(60, Style.CONTROL_HEIGHT)
	text_changed.connect(_on_typed)
	text_submitted.connect(func(_text: String) -> void: release_focus())
	focus_exited.connect(func() -> void: text = _format(_value))


func show_number(value: float) -> void:
	_value = value
	if not has_focus():
		text = _format(value)


func _on_typed(typed: String) -> void:
	# Many keyboards have a comma on the number pad.
	var number := typed.replace(",", ".")
	if not number.is_valid_float():
		return
	_value = clampf(number.to_float() / shown_scale, lowest, highest)
	changed.emit(_value)


func _format(value: float) -> String:
	return Style.number_text(value * shown_scale, decimals)
