extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/field.gd"

var _edit: LineEdit


func _init(text: String, bound: Binding) -> void:
	super(text, bound)
	_edit = LineEdit.new()
	_edit.context_menu_enabled = false
	_edit.custom_minimum_size.y = Style.CONTROL_HEIGHT
	_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edit.text_changed.connect(func(typed: String) -> void: commit(typed))
	body.add_child(_edit)


## Shown while it is empty.
func placeholder(text: String) -> Control:
	_edit.placeholder_text = text
	return self


func max_length(length: int) -> Control:
	_edit.max_length = length
	return self


## Calls this with the text when the player presses Enter.
func on_submit(action: Callable) -> Control:
	_edit.text_submitted.connect(action)
	return self


func show_value(value: Variant) -> void:
	# Setting the text moves the cursor, so not for what was just typed.
	if _edit.text != str(value):
		_edit.text = str(value)
