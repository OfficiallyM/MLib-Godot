extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/field.gd"

const Icons := preload("res://mods-unpacked/OfficiallyM-MLib/ui/icons.gd")
const Hub := preload("res://mods-unpacked/OfficiallyM-MLib/ui/hub.gd")
const Options := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/options.gd")

const MOST_SHOWN := 9
const ROW_HEIGHT := 26

var _options: Options
var _button: Button
var _make_ui: Callable


func _init(text: String, bound: Binding, options: Variant, make_ui: Callable) -> void:
	super(text, bound)
	_make_ui = make_ui
	_options = Options.new(options, bound.read())
	_button = Button.new()
	_button.theme_type_variation = &"MLibSecondary"
	_button.icon = Icons.get_icon("chevron_down")
	_button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_button.clip_text = true
	_button.custom_minimum_size = Vector2(120, Style.CONTROL_HEIGHT)
	_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button.pressed.connect(_open)
	body.add_child(_button)


func show_value(value: Variant) -> void:
	var index := _options.find(value)
	_button.text = str(_options.names[index]) if index >= 0 else "(%s)" % value


func _open() -> void:
	Hub.instance.open_popover(_button, _button.size.x, _build_list)


func _build_list(column: VBoxContainer) -> void:
	column.add_theme_constant_override("separation", 0)
	var list: RefCounted = _make_ui.call(column)
	if _options.names.size() > MOST_SHOWN:
		list = list.scroll()
		list.box.add_theme_constant_override("separation", 0)
		(list.box.get_meta(&"scroll") as Control).custom_minimum_size.y = MOST_SHOWN * ROW_HEIGHT
	var chosen := _options.find(binding.read())
	for index in _options.names.size():
		var option := Button.new()
		option.text = str(_options.names[index])
		option.theme_type_variation = &"MLibRow"
		option.alignment = HORIZONTAL_ALIGNMENT_LEFT
		option.custom_minimum_size.y = ROW_HEIGHT
		option.toggle_mode = true
		option.button_pressed = index == chosen
		option.pressed.connect(func() -> void:
			Hub.instance.close_popover()
			commit(_options.values[index]))
		list.box.add_child(option)
		if index == chosen:
			# Also scrolls to it.
			option.grab_focus.call_deferred(true)
