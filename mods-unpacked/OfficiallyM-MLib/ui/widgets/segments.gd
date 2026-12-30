extends PanelContainer

# Buttons joined together, of which one is chosen. Used for tabs and choices. They wrap when there isn't enough room.

const WrapLine := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/wrap_line.gd")

signal picked(index: int)

var _buttons: Array[Button] = []


func _init(names: Array) -> void:
	theme_type_variation = &"MLibTrack"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var line := WrapLine.new()
	add_child(line)
	for index in names.size():
		var button := Button.new()
		button.text = str(names[index])
		button.theme_type_variation = &"MLibSegment"
		button.toggle_mode = true
		button.custom_minimum_size.y = 22
		button.pressed.connect(func() -> void: picked.emit(index))
		line.add_child(button)
		_buttons.append(button)


func select(index: int) -> void:
	for i in _buttons.size():
		_buttons[i].set_pressed_no_signal(i == index)
