extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/color_pick.gd"

# Colours to pick from next to each other, with the choices that aren't a colour before them.

const Options := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/options.gd")

const SWATCH := Vector2(24, 24)

var _others: Options
var _other_buttons: Array[Button] = []
var _colors: Array
var _swatches: Array[Button] = []


func _init(text: String, bound: Binding, make_ui: Callable, colors: Array, others: Variant) -> void:
	super(text, bound, make_ui)
	_colors = colors
	_others = Options.new(others, bound.read())
	var line := HFlowContainer.new()
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_theme_constant_override("h_separation", 3)
	line.add_theme_constant_override("v_separation", 3)
	body.add_child(line)
	for i in _others.names.size():
		var button := Button.new()
		button.text = str(_others.names[i])
		button.theme_type_variation = &"MLibSegment"
		button.toggle_mode = true
		button.custom_minimum_size.y = SWATCH.y
		button.pressed.connect(func() -> void: _pick(_others.values[i]))
		line.add_child(button)
		_other_buttons.append(button)
	for color: Color in _colors:
		var swatch := Button.new()
		swatch.custom_minimum_size = SWATCH
		swatch.add_theme_stylebox_override("focus", Style._focus_ring())
		swatch.pressed.connect(_pick.bind(color))
		line.add_child(swatch)
		_swatches.append(swatch)
	# This one opens the sliders.
	_button.custom_minimum_size = Vector2(76, SWATCH.y)
	_button.size_flags_horizontal = Control.SIZE_FILL
	_button.reparent(line)


## Names for the colours, in the same order. They show when the mouse is over them.
func names(all: Array) -> Control:
	for i in mini(all.size(), _swatches.size()):
		_swatches[i].set_meta(&"mlib_tip", str(all[i]))
	return self


## Only the colours in the list.
func without_custom() -> Control:
	_button.hide()
	return self


func show_value(value: Variant) -> void:
	var other := _others.find(value)
	for i in _other_buttons.size():
		_other_buttons[i].set_pressed_no_signal(i == other)
	var chosen := _colors.find(value) if value is Color else -1
	for i in _swatches.size():
		_show_swatch(_swatches[i], _colors[i], i == chosen)
	var is_custom := value is Color and chosen < 0
	super.show_value(value if is_custom else Style.RAISED)
	if not is_custom:
		_button.text = "Custom"


func _show_swatch(swatch: Button, color: Color, is_chosen: bool) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := Style.box(color, Style.TEXT if is_chosen or state == "hover" else Style.BORDER)
		if is_chosen:
			style.set_border_width_all(3)
		swatch.add_theme_stylebox_override(state, style)


# Clicking the chosen one again would switch it off.
func _pick(value: Variant) -> void:
	commit(value)
	refresh()
