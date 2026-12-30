extends PanelContainer

signal opened
signal closed

# Itself, so that chained calls have a type.
const MWindow := preload("res://mods-unpacked/OfficiallyM-MLib/ui/window.gd")

const Icons := preload("res://mods-unpacked/OfficiallyM-MLib/ui/icons.gd")
const MButton := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/button.gd")
const Page := preload("res://mods-unpacked/OfficiallyM-MLib/ui/page.gd")
const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")

const HEADER_HEIGHT := 38
const SIDEBAR_WIDTH := 130
const SLIDE_TIME := 0.25

# The input action that opens and closes it, if it has one.
var action := &""

var _pages: Array[Page] = []
var _page: Page
var _is_open := false
# Where it is when it isn't sliding.
var _place := Rect2(0, 0, 900, 600)
var _smallest := Vector2(480, 320)
var _was_placed := false
var _slides_from := SIDE_LEFT
var _tween: Tween
# From only_when(). Always allowed without it.
var _condition: Callable
# From pauses_game().
var _pauses_game := false
# From the mouse to what is being dragged, while something is.
var _grab: Variant

var _sidebar: PanelContainer
var _top_buttons: VBoxContainer
var _bottom_buttons: VBoxContainer
var _content: MarginContainer
var _column: VBoxContainer
# The title and the button to close it.
var _title_line: HBoxContainer


func _init(title: String) -> void:
	theme_type_variation = &"MLibWindow"
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	add_child(column)
	_column = column

	var bar := PanelContainer.new()
	bar.theme_type_variation = &"MLibBar"
	bar.custom_minimum_size.y = HEADER_HEIGHT
	bar.gui_input.connect(_drag.bind(true))
	column.add_child(bar)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(line)
	_title_line = line
	var name_label := Label.new()
	name_label.text = title
	name_label.theme_type_variation = &"MLibTitle"
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(name_label)
	var x := MButton.new("", close).with_icon("close").ghost()
	x.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	x.focus_mode = Control.FOCUS_NONE
	line.add_child(x)

	var middle := HBoxContainer.new()
	middle.add_theme_constant_override("separation", 0)
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(middle)
	_make_sidebar(middle)

	_content = MarginContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Or a page that needs more room would make the window bigger.
	_content.clip_contents = true
	for side in ["left", "right", "top", "bottom"]:
		_content.add_theme_constant_override("margin_" + side, Style.PADDING)
	middle.add_child(_content)

	var grip := TextureRect.new()
	grip.texture = Icons.get_icon("grip", 14)
	grip.modulate = Style.TEXT_MUTED
	grip.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	grip.custom_minimum_size = Vector2(18, 18)
	grip.size_flags_horizontal = Control.SIZE_SHRINK_END
	grip.size_flags_vertical = Control.SIZE_SHRINK_END
	grip.mouse_filter = Control.MOUSE_FILTER_STOP
	grip.mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
	grip.gui_input.connect(_drag.bind(false))
	add_child(grip)


## Adds a page, with a button for it in the sidebar. The function gets the "ui" to build it with.
func page(title: String, build: Callable, icon := "") -> Page:
	var made := Page.new(title, build)
	var button := Button.new()
	button.text = title
	button.theme_type_variation = &"MLibRow"
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.toggle_mode = true
	button.custom_minimum_size.y = Style.CONTROL_HEIGHT
	button.set_meta(&"bottom", _bottom_buttons)
	if icon != "":
		button.icon = Icons.get_icon(icon)
	button.pressed.connect(func() -> void: _show(made))
	_top_buttons.add_child(button)
	made.button = button
	_pages.append(made)
	_sidebar.show()
	return made


## For a window with only one page, which doesn't need a sidebar.
func content(build: Callable) -> Page:
	var made := page("", build)
	_sidebar.hide()
	return made


## The key that opens and closes it. It has its own name in the game's controls, where the player can change the key.
func opened_by(action_name: StringName, label: String, key: Key) -> MWindow:
	action = action_name
	if not InputMap.has_action(action):
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.add_action(action)
		InputMap.action_add_event(action, event)
	var setup := "res://addons/alapok_core/input_setup.gd"
	if ResourceLoader.exists(setup):
		load(setup).set_label(action, label)
		load(setup).set_category(action, "Mods")
	return self


## It can only be open while the function returns true. Its key goes to the game for as long as it doesn't.
func only_when(condition: Callable) -> MWindow:
	_condition = condition
	return self


## Pauses the game while it is open, except in multiplayer.
func pauses_game() -> MWindow:
	_pauses_game = true
	return self


func is_pausing() -> bool:
	return _is_open and _pauses_game


func can_open() -> bool:
	return not _condition.is_valid() or _condition.call()


## A thin bar along the bottom, for things like the version of the mod and who made it.
func footer(left: String, right := "") -> MWindow:
	var bar := PanelContainer.new()
	bar.theme_type_variation = &"MLibFooter"
	var line := HBoxContainer.new()
	bar.add_child(line)
	for text: String in [left, right]:
		var label := Label.new()
		label.text = text
		label.theme_type_variation = &"MLibHint"
		line.add_child(label)
	line.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# The corner to resize the window with is there.
	line.add_spacer(false).size_flags_horizontal = Control.SIZE_FILL
	line.get_child(2).custom_minimum_size.x = 6
	_column.add_child(bar)
	return self


## A small button in the title bar, which stays there on every page.
func title_button(text: String, pressed_action: Callable) -> MButton:
	var button := MButton.new(text, pressed_action).secondary()
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 24
	_title_line.add_child(button)
	_title_line.move_child(button, -2)
	return button


func sized(width: float, height: float) -> MWindow:
	_place.size = Vector2(width, height)
	return self


func smallest(width: float, height: float) -> MWindow:
	_smallest = Vector2(width, height)
	return self


## Which edge of the screen it slides in from.
func slides_from(side: Side) -> MWindow:
	_slides_from = side
	return self


func is_open() -> bool:
	return _is_open


func toggle() -> void:
	if _is_open:
		close()
	else:
		open()


func open() -> void:
	if _is_open:
		move_to_front()
		return
	if not can_open():
		return
	_is_open = true
	fit()
	if not visible:
		position = _hidden_position()
	show()
	move_to_front()
	if _page == null and not _pages.is_empty():
		_show(_pages[0])
	_slide(_place.position)
	_call_core(&"request_free_mouse")
	if _page and _page.button.is_visible_in_tree():
		_page.button.grab_focus(true)
	opened.emit()


func close() -> void:
	if not _is_open:
		return
	_is_open = false
	_grab = null
	var focused := get_viewport().gui_get_focus_owner()
	if focused and is_ancestor_of(focused):
		focused.release_focus()
	_call_core(&"release_free_mouse")
	_slide(_hidden_position()).tween_callback(hide)
	closed.emit()


func show_page(title: String) -> void:
	for candidate in _pages:
		if candidate.title == title:
			_show(candidate)
			return


# To the one before or after this one.
func move_page(by: int) -> void:
	if _pages.size() > 1:
		_show(_pages[wrapi(_pages.find(_page) + by, 0, _pages.size())])
		_page.button.grab_focus()


# Keeps it on the screen, and puts it in the middle the first time.
func fit() -> void:
	if not is_inside_tree():
		return
	var screen: Vector2 = get_parent_control().size
	_place.size = _place.size.max(_smallest).min(screen)
	if not _was_placed:
		_place.position = ((screen - _place.size) * 0.5).round()
		_was_placed = true
	_place.position = _place.position.min(screen - _place.size).max(Vector2.ZERO)
	size = _place.size
	if _is_open and (_tween == null or not _tween.is_running()):
		position = _place.position


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		move_to_front()


func _show(shown: Page) -> void:
	_page = shown
	for other in _pages:
		other.button.set_pressed_no_signal(other == shown)
		if other != shown and other.root:
			other.root.hide()
	shown.open_in(_content)


func _drag(event: InputEvent, is_moving: bool) -> void:
	if not event is InputEventMouse:
		return
	var mouse: Vector2 = get_parent_control().get_global_transform().affine_inverse() * event.global_position
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_grab = (_place.position if is_moving else _place.end) - mouse if event.pressed else null
		move_to_front()
	elif event is InputEventMouseMotion and _grab != null and _is_open:
		if is_moving:
			_place.position = mouse + _grab
		else:
			_place.end = (mouse + _grab).min(get_parent_control().size)
			# What is in it can need more room than the smallest size it was given.
			_place.size = _place.size.max(get_combined_minimum_size())
		fit()


func _slide(to: Vector2) -> Tween:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_ignore_time_scale().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, ^"position", to, SLIDE_TIME)
	return _tween


func _hidden_position() -> Vector2:
	# A bit further, for the shadow.
	const EXTRA := 16
	var screen: Vector2 = get_parent_control().size
	match _slides_from:
		SIDE_LEFT: return Vector2(-_place.size.x - EXTRA, _place.position.y)
		SIDE_RIGHT: return Vector2(screen.x + EXTRA, _place.position.y)
		SIDE_TOP: return Vector2(_place.position.x, -_place.size.y - EXTRA)
	return Vector2(_place.position.x, screen.y + EXTRA)


func _call_core(method: StringName) -> void:
	var core := get_node_or_null(^"/root/Core")
	if core and core.has_method(method):
		core.call(method, self)


func _make_sidebar(parent: Control) -> void:
	_sidebar = PanelContainer.new()
	_sidebar.theme_type_variation = &"MLibSidebar"
	_sidebar.custom_minimum_size.x = SIDEBAR_WIDTH
	_sidebar.hide()
	parent.add_child(_sidebar)
	var column := VBoxContainer.new()
	_sidebar.add_child(column)
	var area := ScrollContainer.new()
	area.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	area.follow_focus = true
	area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(area)
	_top_buttons = VBoxContainer.new()
	_top_buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_buttons.add_theme_constant_override("separation", 4)
	area.add_child(_top_buttons)
	_bottom_buttons = VBoxContainer.new()
	_bottom_buttons.add_theme_constant_override("separation", 4)
	column.add_child(_bottom_buttons)
