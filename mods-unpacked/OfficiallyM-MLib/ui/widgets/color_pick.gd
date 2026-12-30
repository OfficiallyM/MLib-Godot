extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/field.gd"

const Hub := preload("res://mods-unpacked/OfficiallyM-MLib/ui/hub.gd")

const PRESETS: Array[Color] = [
	Color("ffffff"), Color("b3b3b3"), Color("666666"), Color("262626"), Color("000000"), Color("e8241f"),
	Color("8c1a1a"), Color("e88c1f"), Color("e6d126"), Color("668014"), Color("00b002"), Color("0f7a4a"),
	Color("0f8070"), Color("1acbd9"), Color("2976db"), Color("0f2159"), Color("802699"), Color("e680a6"),
]

# The sliders in the popup work on these.
var red: int:
	get: return _color().r8
	set(value): _change(func(c: Color) -> Color: c.r8 = value; return c)
var green: int:
	get: return _color().g8
	set(value): _change(func(c: Color) -> Color: c.g8 = value; return c)
var blue: int:
	get: return _color().b8
	set(value): _change(func(c: Color) -> Color: c.b8 = value; return c)
var alpha: float:
	get: return _color().a
	set(value): _change(func(c: Color) -> Color: c.a = value; return c)
var hex: String:
	get: return _color().to_html(_has_alpha)
	set(value):
		# Shorter ones are valid too, but not what the player is in the middle of typing.
		if Color.html_is_valid(value) and value.trim_prefix("#").length() >= 6:
			_change(func(c: Color) -> Color: return Color(Color.html(value), Color.html(value).a if _has_alpha else c.a))

var _button: Button
var _fill := Style.box(Color.WHITE, Style.BORDER)
var _fill_hover := Style.box(Color.WHITE, Style.BORDER_HOVER)
var _has_alpha := false
var _make_ui: Callable


func _init(text: String, bound: Binding, make_ui: Callable) -> void:
	super(text, bound)
	_make_ui = make_ui
	_button = Button.new()
	_button.custom_minimum_size = Vector2(120, Style.CONTROL_HEIGHT)
	_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button.add_theme_font_override("font", Style.bold)
	_button.add_theme_stylebox_override("focus", Style._focus_ring())
	for state in ["normal", "disabled"]:
		_button.add_theme_stylebox_override(state, _fill)
	for state in ["hover", "pressed"]:
		_button.add_theme_stylebox_override(state, _fill_hover)
	_button.pressed.connect(func() -> void: Hub.instance.open_popover(_button, 340, _build_picker))
	body.add_child(_button)


## Lets the player change how see-through it is.
func with_alpha() -> Control:
	_has_alpha = true
	refresh()
	return self


func show_value(value: Variant) -> void:
	_fill.bg_color = value
	_fill_hover.bg_color = value
	_button.text = "#" + (value as Color).to_html(_has_alpha)
	# Something see-through shows the dark window behind it.
	var text_color := Style.text_on(Style.WINDOW.lerp(Color(value, 1.0), value.a))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		_button.add_theme_color_override(state, text_color)


func _build_picker(column: VBoxContainer) -> void:
	var ui: RefCounted = _make_ui.call(column)
	ui.slider("Red", self, "red", 0, 255)
	ui.slider("Green", self, "green", 0, 255)
	ui.slider("Blue", self, "blue", 0, 255)
	if _has_alpha:
		ui.slider("Opacity", self, "alpha", 0, 1).percent()
	ui.space(2)

	var swatches := GridContainer.new()
	swatches.columns = 9
	ui.add(swatches)
	for preset in PRESETS:
		var swatch := Button.new()
		swatch.custom_minimum_size = Vector2(26, 26)
		swatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for state in ["normal", "hover", "pressed"]:
			swatch.add_theme_stylebox_override(state, Style.box(preset, Style.BORDER if state == "normal" else Style.TEXT))
		swatch.add_theme_stylebox_override("focus", Style._focus_ring())
		swatch.pressed.connect(func() -> void: _change(func(c: Color) -> Color: return Color(preset, c.a)))
		swatches.add_child(swatch)
	ui.space(2)

	var line: RefCounted = ui.row()
	line.text_field("", self, "hex").max_length(9).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.icon_button("copy", "Copy", func() -> void: DisplayServer.clipboard_set("#" + hex))
	line.icon_button("paste", "Paste", func() -> void: hex = DisplayServer.clipboard_get().strip_edges())


func _color() -> Color:
	var value: Variant = binding.read()
	return value if value is Color else Color.WHITE


func _change(edit: Callable) -> void:
	commit(edit.call(_color()))
