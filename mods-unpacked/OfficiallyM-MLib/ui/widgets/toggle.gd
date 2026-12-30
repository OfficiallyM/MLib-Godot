extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/field.gd"

var _switch: Switch


func _init(text: String, bound: Binding) -> void:
	super("", bound)
	_switch = Switch.new()
	_switch.text = text
	_switch.toggled.connect(func(on: bool) -> void: commit(on))
	body.add_child(_switch)


func show_value(value: Variant) -> void:
	_switch.set_on(bool(value))


# The tick box, with the name next to it.
class Switch extends Button:
	const BOX_SIZE := 18

	func _init() -> void:
		toggle_mode = true
		alignment = HORIZONTAL_ALIGNMENT_LEFT
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var padding := StyleBoxEmpty.new()
		padding.content_margin_left = BOX_SIZE + 8
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(state, padding)
		add_theme_stylebox_override("focus", Style._focus_ring())
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
			add_theme_color_override(state, Style.TEXT)

	func set_on(on: bool) -> void:
		if button_pressed != on:
			set_pressed_no_signal(on)
			queue_redraw()

	func _draw() -> void:
		var is_lit := is_hovered() and not disabled
		var square := Rect2(0, roundf((size.y - BOX_SIZE) * 0.5), BOX_SIZE, BOX_SIZE)
		draw_style_box(Style.box(Style.INSET, Style.BORDER_HOVER if is_lit else Style.BORDER), square)
		if button_pressed:
			draw_rect(square.grow(-4), Style.lighten(Style.ACCENT, 0.12))
