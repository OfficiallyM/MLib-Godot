extends RefCounted

# The colours and the Godot theme that everything is drawn with.

const Icons := preload("res://mods-unpacked/OfficiallyM-MLib/ui/icons.gd")

# Surfaces, roughly darkest to lightest.
const INSET := Color("0b0b0b")
const TRACK := Color("0e0e0e")
const WINDOW := Color("161616")
const PANEL := Color("1a1a1a")
const BAR := Color("1c1c1c")
const RAISED := Color("2a2a2a")
const HOVER := Color("363636")
const TILE := Color("1d1d1d")

const WINDOW_BORDER := Color("3a3a3a")
const DIVIDER := Color("303030")
const BORDER := Color("3c3c3c")
const BORDER_HOVER := Color("6a6a6a")
const SELECTED_BORDER := Color("7a2bb0")

const TEXT := Color("eeeeee")
const TEXT_SOFT := Color("c8c8c8")
const TEXT_MUTED := Color("8c8c8c")

const ACCENT := Color("500084")
const GOOD := Color("3fb96b")
const WARNING := Color("e5a93a")
const BAD := Color("e5575a")
const INFO := Color("4da3ff")

const SHADOW := Color("000000")
const CLEAR := Color(0, 0, 0, 0)

const TEXT_SIZE := 14
const CONTROL_HEIGHT := 28
const SPACING := 6
const RADIUS := 2
const PADDING := 14

const FONTS: PackedStringArray = ["Segoe UI", "Inter", "Roboto", "Noto Sans", "DejaVu Sans", "Liberation Sans", "Helvetica Neue", "Arial"]

static var font := _font(400)
static var bold := _font(700)
static var _theme: Theme


## How many real pixels one UI unit covers. Text and icons are redrawn at that size, so they stay sharp.
static func set_pixel_scale(scale: float) -> void:
	font.oversampling = scale
	bold.oversampling = scale
	Icons.set_pixel_scale(scale)


## Without zeros at the end, so 2.50 is "2.5" and 3.0 is "3".
static func number_text(value: float, decimals: int) -> String:
	return String.num(value, decimals).trim_suffix(".0")


## A readable version of a colour, for text on the dark surfaces.
static func as_text(color: Color) -> Color:
	return with_lightness(color, 0.72)


static func lighten(color: Color, amount: float) -> Color:
	return with_lightness(color, _lightness(color) + amount)


## The same hue and saturation at another HSL lightness.
static func with_lightness(color: Color, lightness: float) -> Color:
	var high := maxf(color.r, maxf(color.g, color.b))
	var low := minf(color.r, minf(color.g, color.b))
	var old := (high + low) * 0.5
	var saturation := 0.0 if high == low else (high - low) / (1.0 - absf(2.0 * old - 1.0))
	var light := clampf(lightness, 0.0, 1.0)
	# HSL to HSV, which is what Godot can turn into a colour.
	var value := light + saturation * minf(light, 1.0 - light)
	return Color.from_hsv(color.h, 0.0 if value == 0.0 else 2.0 * (1.0 - light / value), value, color.a)


static func text_on(background: Color) -> Color:
	return Color.BLACK if background.get_luminance() > 0.5 else Color.WHITE


static func box(fill: Color, border := CLEAR, padding := Vector2.ZERO) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(RADIUS)
	if border.a > 0.0:
		style.border_color = border
		style.set_border_width_all(1)
	style.content_margin_left = padding.x
	style.content_margin_right = padding.x
	style.content_margin_top = padding.y
	style.content_margin_bottom = padding.y
	return style


static func get_theme() -> Theme:
	if _theme == null:
		_theme = _make_theme()
	return _theme


static func _font(weight: int) -> SystemFont:
	var made := SystemFont.new()
	made.font_names = FONTS
	made.font_weight = weight
	return made


static func _lightness(color: Color) -> float:
	return (maxf(color.r, maxf(color.g, color.b)) + minf(color.r, minf(color.g, color.b))) * 0.5


static func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font
	t.default_font_size = TEXT_SIZE

	t.set_color("font_color", "Label", TEXT)
	_label(t, &"MLibTitle", 17, TEXT, true)
	_label(t, &"MLibHeader", 19, TEXT, true)
	_label(t, &"MLibSubheader", 15, TEXT, true)
	_label(t, &"MLibBold", TEXT_SIZE, TEXT, true)
	_label(t, &"MLibSoft", TEXT_SIZE, TEXT_SOFT, false)
	_label(t, &"MLibHint", 12, TEXT_MUTED, false)

	t.set_constant("separation", "BoxContainer", SPACING)
	t.set_constant("separation", "HBoxContainer", SPACING)
	t.set_constant("separation", "VBoxContainer", SPACING)
	t.set_constant("h_separation", "HFlowContainer", SPACING)
	t.set_constant("v_separation", "HFlowContainer", SPACING)
	t.set_constant("h_separation", "GridContainer", SPACING)
	t.set_constant("v_separation", "GridContainer", SPACING)

	_solid_button(t, &"MLibPrimary", ACCENT)
	_solid_button(t, &"MLibDanger", BAD)

	_button(t, &"MLibSecondary", box(RAISED, BORDER, Vector2(14, 0)), box(HOVER, BORDER_HOVER, Vector2(14, 0)), box(TRACK, BORDER_HOVER, Vector2(14, 0)), TEXT, TEXT)

	var none := box(CLEAR, CLEAR, Vector2(12, 0))
	var filled := box(HOVER, CLEAR, Vector2(12, 0))
	_button(t, &"MLibGhost", none, filled, filled, TEXT_SOFT, TEXT)

	# The top of a fold stays pressed while it is open.
	_button(t, &"MLibFold", none, filled, none, TEXT_SOFT, TEXT)
	t.set_stylebox("hover_pressed", &"MLibFold", filled)

	# Rows in the sidebar and in dropdowns. The chosen one stays pressed.
	var chosen := box(ACCENT, SELECTED_BORDER, Vector2(12, 0))
	_button(t, &"MLibRow", box(CLEAR, CLEAR, Vector2(12, 0)), box(HOVER, CLEAR, Vector2(12, 0)), chosen, TEXT_SOFT, TEXT)

	var segment := box(ACCENT, CLEAR, Vector2(12, 0))
	_button(t, &"MLibSegment", box(CLEAR, CLEAR, Vector2(12, 0)), box(HOVER, CLEAR, Vector2(12, 0)), segment, TEXT_SOFT, TEXT)
	var segment_hover := segment.duplicate()
	segment_hover.bg_color = lighten(ACCENT, 0.1)
	t.set_stylebox("hover_pressed", &"MLibSegment", segment_hover)

	var tile := box(TILE, CLEAR, Vector2(4, 4))
	var tile_hover := box(RAISED, CLEAR, Vector2(4, 4))
	_button(t, &"MLibTile", tile, tile_hover, box(ACCENT, CLEAR, Vector2(4, 4)), TEXT, TEXT)
	t.set_font_size("font_size", &"MLibTile", 12)
	t.set_font("font", &"MLibTile", font)

	for type in ["LineEdit", "TextEdit"]:
		var padding := Vector2(10, 0) if type == "LineEdit" else Vector2(10, 8)
		t.set_stylebox("normal", type, box(INSET, BORDER, padding))
		t.set_stylebox("read_only", type, box(INSET, BORDER, padding))
		t.set_stylebox("focus", type, box(CLEAR, SELECTED_BORDER, padding))
		t.set_color("font_color", type, TEXT)
		t.set_color("font_readonly_color", type, TEXT)
		t.set_color("font_uneditable_color", type, TEXT)
		t.set_color("font_placeholder_color", type, TEXT_MUTED)
		t.set_color("caret_color", type, TEXT)
		t.set_color("selection_color", type, Color(as_text(ACCENT), 0.35))
		t.set_color("clear_button_color", type, TEXT_SOFT)
		t.set_color("clear_button_color_pressed", type, TEXT)
	t.set_icon("clear", "LineEdit", Icons.get_icon("close", 14))
	t.set_constant("minimum_character_width", "LineEdit", 0)

	var track := box(TRACK, BORDER)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", box(lighten(ACCENT, 0.06)))
	t.set_stylebox("grabber_area_highlight", "HSlider", box(lighten(ACCENT, 0.14)))
	t.set_stylebox("focus", "HSlider", _focus_ring())
	t.set_icon("grabber", "HSlider", Icons.get_icon("knob", 18))
	t.set_icon("grabber_highlight", "HSlider", Icons.get_icon("knob_bright", 18))
	t.set_icon("grabber_disabled", "HSlider", Icons.get_icon("knob", 18))
	t.set_constant("center_grabber", "HSlider", 0)

	t.set_stylebox("background", "ProgressBar", box(TRACK, BORDER))
	t.set_stylebox("fill", "ProgressBar", box(lighten(ACCENT, 0.1)))

	for type in ["VScrollBar", "HScrollBar"]:
		var groove := box(Color(TRACK, 0.6))
		groove.content_margin_left = 3
		groove.content_margin_right = 3
		groove.content_margin_top = 3
		groove.content_margin_bottom = 3
		t.set_stylebox("scroll", type, groove)
		t.set_stylebox("scroll_focus", type, groove)
		t.set_stylebox("grabber", type, box(BORDER))
		t.set_stylebox("grabber_highlight", type, box(BORDER_HOVER))
		t.set_stylebox("grabber_pressed", type, box(BORDER_HOVER))
	t.set_constant("scrollbar_h_separation", "ScrollContainer", 8)
	t.set_stylebox("focus", "ScrollContainer", StyleBoxEmpty.new())

	# Panels are only set apart by a line, above them or next to them. The first one doesn't need it.
	var ruled := StyleBoxFlat.new()
	ruled.draw_center = false
	ruled.border_color = DIVIDER
	ruled.border_width_top = 1
	ruled.content_margin_top = 10
	ruled.content_margin_bottom = 6
	_panel(t, &"MLibPanel", ruled)
	var beside := StyleBoxFlat.new()
	beside.draw_center = false
	beside.border_color = DIVIDER
	beside.border_width_left = 1
	# The line is drawn in the gap, so that panels next to each other get the same room.
	beside.expand_margin_left = PADDING
	beside.content_margin_left = 0
	beside.content_margin_bottom = 6
	_panel(t, &"MLibSidePanel", beside)
	var first := StyleBoxEmpty.new()
	first.content_margin_bottom = 6
	_panel(t, &"MLibFirstPanel", first)
	_panel(t, &"MLibHud", box(Color(WINDOW, 0.9), BORDER, Vector2(10, 8)))
	_panel(t, &"MLibTrack", box(TRACK, BORDER, Vector2(3, 3)))
	var frame := box(WINDOW, WINDOW_BORDER, Vector2(1, 1))
	frame.shadow_color = Color(0, 0, 0, 0.3)
	frame.shadow_size = 12
	_panel(t, &"MLibWindow", frame)
	var popover := box(PANEL, BORDER, Vector2(8, 8))
	popover.shadow_color = Color(0, 0, 0, 0.4)
	popover.shadow_size = 10
	_panel(t, &"MLibPopover", popover)
	var bar := box(BAR, CLEAR, Vector2(PADDING, 0))
	bar.border_color = DIVIDER
	bar.border_width_bottom = 1
	_panel(t, &"MLibBar", bar)
	var footer := box(BAR, CLEAR, Vector2(PADDING, 4))
	footer.border_color = DIVIDER
	footer.border_width_top = 1
	_panel(t, &"MLibFooter", footer)
	var side := box(PANEL, CLEAR, Vector2(10, 10))
	side.border_color = DIVIDER
	side.border_width_right = 1
	_panel(t, &"MLibSidebar", side)

	var line := StyleBoxLine.new()
	line.color = DIVIDER
	t.set_stylebox("separator", "HSeparator", line)
	t.set_constant("separation", "HSeparator", 1)
	return t


static func _label(t: Theme, type: StringName, size: int, color: Color, is_bold: bool) -> void:
	t.set_type_variation(type, "Label")
	t.set_font_size("font_size", type, size)
	t.set_color("font_color", type, color)
	if is_bold:
		t.set_font("font", type, bold)


static func _panel(t: Theme, type: StringName, style: StyleBox) -> void:
	t.set_type_variation(type, "PanelContainer")
	t.set_stylebox("panel", type, style)


static func _solid_button(t: Theme, type: StringName, color: Color) -> void:
	var padding := Vector2(14, 0)
	_button(t, type, box(color, CLEAR, padding), box(lighten(color, 0.08), CLEAR, padding), box(lighten(color, -0.08), CLEAR, padding), text_on(color), text_on(color))


static func _button(t: Theme, type: StringName, normal: StyleBox, hover: StyleBox, pressed: StyleBox, color: Color, strong: Color) -> void:
	t.set_type_variation(type, "Button")
	t.set_stylebox("normal", type, normal)
	t.set_stylebox("disabled", type, normal)
	t.set_stylebox("hover", type, hover)
	t.set_stylebox("pressed", type, pressed)
	t.set_stylebox("hover_pressed", type, pressed)
	t.set_stylebox("focus", type, _focus_ring())
	t.set_font("font", type, bold)
	t.set_constant("h_separation", type, 8)
	for kind in ["font", "icon"]:
		t.set_color("%s_color" % kind if kind == "font" else "icon_normal_color", type, color)
		t.set_color("%s_disabled_color" % kind, type, color)
		t.set_color("%s_focus_color" % kind, type, color)
		t.set_color("%s_hover_color" % kind, type, strong)
		t.set_color("%s_pressed_color" % kind, type, strong)
		t.set_color("%s_hover_pressed_color" % kind, type, strong)


# Godot only draws this while the keyboard or a gamepad is used.
static func _focus_ring() -> StyleBoxFlat:
	var ring := box(CLEAR)
	ring.draw_center = false
	ring.border_color = as_text(ACCENT)
	ring.set_border_width_all(2)
	return ring
