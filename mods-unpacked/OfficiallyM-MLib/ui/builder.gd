extends RefCounted

# The "ui" that pages are built with. Every function adds something below (or in a row, next to) what is there already.

const Binding := preload("res://mods-unpacked/OfficiallyM-MLib/ui/binding.gd")
# Itself, so that what the layout functions return has a type.
const Ui := preload("res://mods-unpacked/OfficiallyM-MLib/ui/builder.gd")

const Icons := preload("res://mods-unpacked/OfficiallyM-MLib/ui/icons.gd")
const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")
const Watcher := preload("res://mods-unpacked/OfficiallyM-MLib/ui/watcher.gd")

const Bar := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/bar.gd")
const Choice := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/choice.gd")
const ColorChoice := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/color_choice.gd")
const ColorPick := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/color_pick.gd")
const Dropdown := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/dropdown.gd")
const FitScroll := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/fit_scroll.gd")
const Grid := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/grid.gd")
const MButton := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/button.gd")
const NumberField := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/number.gd")
const Section := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/section.gd")
const Segments := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/segments.gd")
const SliderField := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/slider.gd")
const TextBox := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/text_box.gd")
const TextField := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/text.gd")
const Toggle := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/toggle.gd")
const VectorField := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/vector.gd")

## The Godot container that everything is added to.
var box: BoxContainer

# How wide each cell is compared to the others, only for columns().
var _weights: Array = []


func _init(container: BoxContainer, weights: Array = []) -> void:
	box = container
	_weights = weights


## Adds any Godot control, for what the library doesn't have.
func add(control: Control) -> Control:
	if not _weights.is_empty():
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		control.size_flags_stretch_ratio = _weights[box.get_child_count() % _weights.size()]
	elif not box.vertical and control.size_flags_vertical == Control.SIZE_FILL:
		control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(control)
	return control


# --- Text. Each of these also takes a function instead of text, and then stays up to date with what it returns.

func label(text: Variant) -> Label:
	return _text(text, &"", false)


## Text that continues on the next line when there is no room.
func paragraph(text: Variant) -> Label:
	return _text(text, &"MLibSoft", true)


func header(text: Variant) -> Label:
	return _text(text, &"MLibHeader", false)


func subheader(text: Variant) -> Label:
	return _text(text, &"MLibSubheader", false)


## Small text to explain something.
func hint(text: Variant) -> Label:
	return _text(text, &"MLibHint", true)


## A name with a value on the right, like "Speed    80 km/h".
func info(name: String, value: Variant) -> HBoxContainer:
	var line := HBoxContainer.new()
	var title := Label.new()
	title.text = name
	title.theme_type_variation = &"MLibSoft"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(title)
	var shown := Label.new()
	shown.theme_type_variation = &"MLibBold"
	_set_text(shown, value)
	line.add_child(shown)
	add(line)
	return line


## A small coloured mark. Style has the usual colours, like Style.GOOD.
func badge(text: Variant, color := Style.as_text(Style.ACCENT)) -> Label:
	var pill := Label.new()
	pill.add_theme_stylebox_override("normal", Style.box(Style.WINDOW.lerp(color, 0.18), Style.WINDOW.lerp(color, 0.45), Vector2(9, 2)))
	pill.add_theme_color_override("font_color", Style.lighten(color, 0.2))
	pill.add_theme_font_override("font", Style.bold)
	pill.add_theme_font_size_override("font_size", 12)
	pill.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_set_text(pill, text)
	add(pill)
	return pill


# --- Pictures

func icon(name: String, size := 16, color := Style.TEXT) -> TextureRect:
	var picture := image(Icons.get_icon(name, size), Vector2(size, size))
	picture.modulate = color
	return picture


func image(texture: Texture2D, size: Vector2) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = texture
	picture.custom_minimum_size = size
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	picture.mouse_filter = Control.MOUSE_FILTER_PASS
	add(picture)
	return picture


# --- Buttons

func button(text: String, action: Callable) -> MButton:
	return add(MButton.new(text, action))


## A square button with only an icon. The tip says what it does.
func icon_button(icon_name: String, tip: String, action: Callable) -> MButton:
	return add(MButton.new("", action).with_icon(icon_name).ghost().tip(tip))


# --- Values. The target is an object or a dictionary, and the property is the name of the value in it.

func toggle(text: String, target: Variant, property: String) -> Toggle:
	return add(Toggle.new(text, Binding.new(target, property)))


func slider(text: String, target: Variant, property: String, lowest: float, highest: float) -> SliderField:
	return add(SliderField.new(text, Binding.new(target, property), lowest, highest))


func number(text: String, target: Variant, property: String) -> NumberField:
	return add(NumberField.new(text, Binding.new(target, property)))


## One line of text.
func text_field(text: String, target: Variant, property: String) -> TextField:
	return add(TextField.new(text, Binding.new(target, property)))


## Several lines of text.
func text_box(text: String, target: Variant, property: String) -> TextBox:
	return add(TextBox.new(text, Binding.new(target, property)))


## A few options next to each other. The options are explained at dropdown().
func choice(text: String, target: Variant, property: String, options: Variant) -> Choice:
	return add(Choice.new(text, Binding.new(target, property), options))


## A list that opens to pick from. The options are one of:
## - An array of names. The value is the name if it is text, and otherwise the number of the option, counting from 0.
## - A dictionary of names and the values they stand for. Enums are these too.
func dropdown(text: String, target: Variant, property: String, options: Variant) -> Dropdown:
	return add(Dropdown.new(text, Binding.new(target, property), options, Ui._make))


func color(text: String, target: Variant, property: String) -> ColorPick:
	return add(ColorPick.new(text, Binding.new(target, property), Ui._make))


## Colours to pick from, and one to mix. The others are choices that aren't a colour, like {"Random": "random"}. They are
## given in the same way as the options of dropdown().
func color_choice(text: String, target: Variant, property: String, colors: Array, others: Variant = {}) -> ColorChoice:
	return add(ColorChoice.new(text, Binding.new(target, property), Ui._make, colors, others))


## Works with Vector2, Vector3 and Vector4.
func vector(text: String, target: Variant, property: String) -> VectorField:
	return add(VectorField.new(text, Binding.new(target, property)))


## A bar that fills up. The function returns how full it is, from 0 to 1.
func progress(text: String, read: Callable) -> Bar:
	return add(Bar.new(text, read))


## Tiles to pick from, with a search box. Each item is a dictionary with "text", and optionally "icon" (a texture),
## "tip", "words" (more text to find it by), "value" and "has_options" (for with_options()). The action gets the value, or the whole item without one.
func grid(items: Array, action: Callable) -> Grid:
	return add(Grid.new(items, action))


# --- Layout. These return another "ui" to add things to.

## Things next to each other, each as wide as it needs to be.
func row() -> Ui:
	var line := HBoxContainer.new()
	line.custom_minimum_size.y = Style.CONTROL_HEIGHT
	add(line)
	return _make(line)


## Things next to each other that fill the width. columns([1, 2]) gives a third and two thirds.
func columns(weights: Array) -> Ui:
	var line := HBoxContainer.new()
	add(line)
	return _make(line, weights)


## Splits what is left of the height into separate parts side by side, and returns a "ui" for each of them.
func panes(weights: Array) -> Array[Ui]:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", Style.PADDING)
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add(line)
	var made: Array[Ui] = []
	for weight: float in weights:
		var pane := VBoxContainer.new()
		pane.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pane.size_flags_stretch_ratio = weight
		line.add_child(pane)
		made.append(_make(pane))
	return made


## A group of things that belong together, with a line between it and what came before.
func panel(title := "") -> Ui:
	var frame := PanelContainer.new()
	if box.get_child_count() == 0:
		frame.theme_type_variation = &"MLibFirstPanel"
	elif box.vertical:
		frame.theme_type_variation = &"MLibPanel"
	else:
		frame.theme_type_variation = &"MLibSidePanel"
		box.add_theme_constant_override("separation", Style.PADDING * 2)
	var column := VBoxContainer.new()
	frame.add_child(column)
	add(frame)
	var inside := _make(column)
	if title != "":
		inside.subheader(title)
	return inside


## A panel that takes up what is left of the height, and scrolls.
func scroll() -> Ui:
	var column := make_scroll()
	add(column.get_meta(&"scroll"))
	return _make(column)


## A panel that is as high as what is in it, up to a part of the height of the page. After that it scrolls.
func fit_scroll(most := 0.5) -> Ui:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add(FitScroll.new(column, most))
	return _make(column)


## A part that the player can open and close.
func fold(title: String, is_open := false) -> Ui:
	var frame := VBoxContainer.new()
	var inside := MarginContainer.new()
	inside.add_theme_constant_override("margin_left", 26)
	inside.visible = is_open
	var column := VBoxContainer.new()
	inside.add_child(column)

	var top := MButton.new(title, Callable()).wide()
	top.theme_type_variation = &"MLibFold"
	top.alignment = HORIZONTAL_ALIGNMENT_LEFT
	top.toggle_mode = true
	top.button_pressed = is_open
	top.with_icon("chevron_down" if is_open else "chevron_right")
	top.toggled.connect(func(on: bool) -> void:
		inside.visible = on
		top.with_icon("chevron_down" if on else "chevron_right"))
	frame.add_child(top)
	frame.add_child(inside)
	add(frame)
	return _make(column)


## Several pages in the same place. Takes a dictionary of names and the functions that build them.
func tabs(pages: Dictionary) -> VBoxContainer:
	var frame := VBoxContainer.new()
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var names := pages.keys()
	var made := {}
	var bar := Segments.new(names)
	frame.add_child(bar)
	bar.picked.connect(func(index: int) -> void:
		bar.select(index)
		if not made.has(index):
			var column := VBoxContainer.new()
			column.size_flags_vertical = Control.SIZE_EXPAND_FILL
			frame.add_child(column)
			made[index] = column
			pages[names[index]].call(_make(column))
		for other: int in made:
			made[other].visible = other == index)
	add(frame)
	if not names.is_empty():
		bar.picked.emit(0)
	return frame


## A part that can be built again when what it shows has changed, with rebuild() or rebuild_when().
func section(build: Callable) -> Section:
	return add(Section.new(build, Ui._make))


## Empty space.
func space(size := 8) -> void:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(size, size)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(gap)


## Pushes what comes after it to the other side of a row.
func push() -> void:
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(gap)


## A thin line.
func divider() -> void:
	add(HSeparator.new())


# The column inside a new scroll area, which has the area itself as its "scroll" meta.
static func make_scroll() -> VBoxContainer:
	var area := ScrollContainer.new()
	area.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	area.follow_focus = true
	area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.set_meta(&"scroll", area)
	area.add_child(column)
	return column


# Widgets that contain others get this to make a "ui" with. It is static because they still need it when the "ui" that
# they were made with is gone, which is as soon as the page is built.
static func _make(container: BoxContainer, weights: Array = []) -> Ui:
	return new(container, weights)


func _text(text: Variant, type: StringName, wraps: bool) -> Label:
	var made := Label.new()
	made.theme_type_variation = type
	if wraps:
		made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		made.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_set_text(made, text)
	add(made)
	return made


func _set_text(target: Label, text: Variant) -> void:
	if text is Callable:
		Watcher.watch(target, text, func(value: Variant) -> void: _set_text(target, value))
	else:
		target.text = Style.number_text(text, 2) if text is float else str(text)
