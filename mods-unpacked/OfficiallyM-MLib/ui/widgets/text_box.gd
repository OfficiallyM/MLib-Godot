extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/field.gd"

var _edit: TextEdit


func _init(text: String, bound: Binding) -> void:
	super(text, bound)
	title.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_edit = TextEdit.new()
	_edit.context_menu_enabled = false
	_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edit.text_changed.connect(func() -> void: commit(_edit.text))
	body.add_child(_edit)
	lines(4)


## How many lines fit before it scrolls.
func lines(count: int) -> Control:
	_edit.custom_minimum_size.y = count * 23 + 16
	return self


func show_value(value: Variant) -> void:
	if _edit.text != str(value):
		_edit.text = str(value)
