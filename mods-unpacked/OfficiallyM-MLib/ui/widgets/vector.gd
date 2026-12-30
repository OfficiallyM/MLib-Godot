extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/field.gd"

const NumberBox := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/number_box.gd")

const NAMES := ["X", "Y", "Z", "W"]
const COLORS: Array[Color] = [Color("e5575a"), Color("3fb96b"), Color("4da3ff"), Color("e5a93a")]
const SIZES := {TYPE_VECTOR2: 2, TYPE_VECTOR3: 3, TYPE_VECTOR4: 4}

var _boxes: Array[NumberBox] = []


func _init(text: String, bound: Binding) -> void:
	super(text, bound)
	for axis: int in SIZES.get(typeof(bound.read()), 3):
		var name_label := Label.new()
		name_label.text = NAMES[axis]
		name_label.theme_type_variation = &"MLibBold"
		name_label.add_theme_color_override("font_color", COLORS[axis])
		body.add_child(name_label)
		var box := NumberBox.new()
		box.decimals = 3
		box.custom_minimum_size.x = 48
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.changed.connect(_set_axis.bind(axis))
		body.add_child(box)
		_boxes.append(box)
	body.add_child(MButton.new("", _copy).with_icon("copy").ghost().tip("Copy"))
	body.add_child(MButton.new("", _paste).with_icon("paste").ghost().tip("Paste"))


func show_value(value: Variant) -> void:
	for axis in _boxes.size():
		_boxes[axis].show_number(value[axis])


func _set_axis(number: float, axis: int) -> void:
	var value: Variant = binding.read()
	if value != null:
		value[axis] = number
		commit(value)


func _copy() -> void:
	var value: Variant = binding.read()
	if value != null:
		DisplayServer.clipboard_set(", ".join(range(_boxes.size()).map(func(axis: int) -> String: return str(value[axis]))))


# Takes what copy gives, with or without brackets around it.
func _paste() -> void:
	var parts := DisplayServer.clipboard_get().lstrip("( ").rstrip(") ").split(",")
	var value: Variant = binding.read()
	if value == null or parts.size() != _boxes.size():
		return
	for axis in parts.size():
		if not parts[axis].strip_edges().is_valid_float():
			return
		value[axis] = parts[axis].to_float()
	commit(value)
