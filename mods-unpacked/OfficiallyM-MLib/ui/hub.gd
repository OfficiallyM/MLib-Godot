extends Node

# Holds everything the library has on screen, and decides which of it gets the mouse and the keys.

const Hotkey := preload("res://mods-unpacked/OfficiallyM-MLib/ui/hotkey.gd")
const Icons := preload("res://mods-unpacked/OfficiallyM-MLib/ui/icons.gd")
const MButton := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/button.gd")
const MWindow := preload("res://mods-unpacked/OfficiallyM-MLib/ui/window.gd")
const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")

# The game's menu is on 110 and the loader's list of mods on 112. Windows can be opened over the main menu.
const WINDOW_LAYER := 111
# Below all of the game's menus.
const HUD_LAYER := 78

# The screen height that everything is sized for. Other sizes are scaled.
const BASE_HEIGHT := 1080.0
const TIP_DELAY := 0.4
const NOTICE_TIME := 4.0

# The game's developer keys that do something in the world. They'd work while a window is open.
const BLOCKED_ACTIONS: Array[StringName] = [&"dev_delete", &"spawn_again", &"dev_undo"]

static var instance: Node

var _windows_layer: CanvasLayer
var _windows: Control
# Popovers, questions, tips and messages, which are always over the windows.
var _overlay: Control
var _huds_layer: CanvasLayer
var _huds: Control
var _notices: VBoxContainer

var _hotkeys: Array[Hotkey] = []

var _popover: Control
var _popover_anchor: Control
var _question: Control
var _tip: Label
var _tip_for: Control
var _tip_wait := 0.0
var _has_blocked_hotkeys := false
# Whether the game is paused because of a window. It can also be the game's own menu.
var _has_paused := false


static func create() -> void:
	instance = new()


func _init() -> void:
	name = "MLib"
	process_mode = Node.PROCESS_MODE_ALWAYS

	_huds_layer = CanvasLayer.new()
	_huds_layer.layer = HUD_LAYER
	add_child(_huds_layer)
	_huds = _make_root(_huds_layer)

	_windows_layer = CanvasLayer.new()
	_windows_layer.layer = WINDOW_LAYER
	# The game's key to hide the HUD would hide an open window too, but leave the mouse with it.
	_windows_layer.add_to_group(&"always_shown")
	add_child(_windows_layer)
	_windows = _make_root(_windows_layer)
	_overlay = _make_root(_windows_layer)

	_notices = VBoxContainer.new()
	_notices.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_notices.offset_left = -380
	_notices.offset_right = -20
	_notices.offset_top = 20
	_notices.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_notices)

	_tip = Label.new()
	_tip.add_theme_stylebox_override("normal", Style.box(Style.INSET, Style.BORDER_HOVER, Vector2(10, 5)))
	_tip.add_theme_font_size_override("font_size", 13)
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.z_index = 1
	_tip.hide()
	_overlay.add_child(_tip)


func _ready() -> void:
	get_viewport().size_changed.connect(_fit)
	_fit()


func add_window(window: MWindow) -> void:
	_windows.add_child(window)
	# Right away, because the game's menu can open right after a window closes.
	window.opened.connect(_update_pause)
	window.closed.connect(_update_pause)


func add_hud(hud: Control) -> void:
	_huds.add_child(hud)


func add_hotkey(hotkey: Hotkey) -> void:
	_hotkeys.append(hotkey)


## The size of the screen in UI units.
func screen_size() -> Vector2:
	return _windows.size


func open_popover(anchor: Control, width: float, build: Callable) -> void:
	close_popover()
	_popover_anchor = anchor
	# Covers the screen, so that a click anywhere else closes it.
	_popover = Control.new()
	_popover.set_anchors_preset(Control.PRESET_FULL_RECT)
	_popover.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			close_popover())
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"MLibPopover"
	panel.custom_minimum_size.x = width
	var column := VBoxContainer.new()
	panel.add_child(column)
	_popover.add_child(panel)
	_overlay.add_child(_popover)
	build.call(column)

	# Under the anchor, or above it if there is no room.
	var place := func() -> void:
		var at := _rect_of(anchor)
		panel.size = Vector2.ZERO
		var y := at.end.y + 4
		if y + panel.size.y > _overlay.size.y:
			y = maxf(at.position.y - panel.size.y - 4, 0)
		panel.position = Vector2(clampf(at.position.x, 0, maxf(_overlay.size.x - panel.size.x, 0)), y)
	place.call()
	panel.minimum_size_changed.connect(func() -> void: place.call_deferred())
	_focus_first(column)


func close_popover() -> void:
	if _popover == null:
		return
	_popover.queue_free()
	_popover = null
	if is_instance_valid(_popover_anchor) and _popover_anchor.is_visible_in_tree():
		_popover_anchor.grab_focus(true)


func ask(title: String, message: String, button: String, action: Callable) -> void:
	_close_question()
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"MLibWindow"
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 400
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)
	column.add_child(_label(title, &"MLibTitle"))
	column.add_child(_label(message, &"MLibSoft"))
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	column.add_child(buttons)
	var cancel := MButton.new("Cancel", _close_question).secondary()
	buttons.add_child(cancel)
	buttons.add_child(MButton.new(button, func() -> void:
		_close_question()
		action.call()).danger())
	_question = dim
	_overlay.add_child(dim)
	cancel.grab_focus.call_deferred(true)
	_call_core(&"request_free_mouse")


func notify(title: String, message: String, color: Color, icon: String) -> void:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"MLibPopover"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	panel.add_child(line)
	var strip := ColorRect.new()
	strip.color = color
	strip.custom_minimum_size.x = 3
	line.add_child(strip)
	var picture := TextureRect.new()
	picture.texture = Icons.get_icon(icon, 20)
	picture.modulate = color
	picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	line.add_child(picture)
	var texts := VBoxContainer.new()
	texts.add_theme_constant_override("separation", 0)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(texts)
	texts.add_child(_label(title, &"MLibBold"))
	if message != "":
		texts.add_child(_label(message, &"MLibSoft"))
	for node: Control in panel.find_children("*", "Control", true, false):
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notices.add_child(panel)

	# A tween needs the tree, which isn't there yet if a mod does this while it loads.
	if not is_inside_tree():
		await ready
	panel.modulate.a = 0.0
	var tween := panel.create_tween().set_ignore_time_scale()
	tween.tween_property(panel, ^"modulate:a", 1.0, 0.15)
	# Long messages take longer to read.
	tween.tween_interval(NOTICE_TIME + message.length() * 0.03)
	tween.tween_property(panel, ^"modulate:a", 0.0, 0.4)
	tween.tween_callback(panel.queue_free)


func _process(delta: float) -> void:
	# The player can still open the game's menu, which also happens when the game loses focus.
	_windows_layer.visible = not _is_paused()
	if _popover and (not is_instance_valid(_popover_anchor) or not _popover_anchor.is_visible_in_tree()):
		close_popover()
	for window: MWindow in _windows.get_children():
		if window.is_open() and not window.can_open():
			window.close()
	# Loading a save unpauses the game.
	_update_pause()
	_update_hotkeys()
	_update_tip(delta)


# The game's nodes that come earlier in the tree get events after this.
func _input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if _is_paused():
		_open_from_pause(event)
		return
	var window := _get_open_window()
	var is_typing := _is_typing()

	if window or _popover or _question:
		if _is_pressed(event, &"ui_cancel") or _is_pressed(event, &"menu"):
			if _question:
				_close_question()
			elif _popover:
				close_popover()
			else:
				window.close()
			get_viewport().set_input_as_handled()
			return
		if not is_typing and BLOCKED_ACTIONS.any(func(action: StringName) -> bool: return _is_pressed(event, action)):
			get_viewport().set_input_as_handled()
			return
		if window and not _popover and not _question:
			for action: StringName in [&"menu_prev_tab", &"menu_next_tab"]:
				if _is_pressed(event, action):
					window.move_page(-1 if action == &"menu_prev_tab" else 1)
					get_viewport().set_input_as_handled()
					return

	# A key that types something belongs to the text field.
	if _is_choosing_key() or _question or (is_typing and event is InputEventKey and event.unicode != 0):
		return
	for other: MWindow in _windows.get_children():
		if _is_key_of(other, event):
			close_popover()
			other.toggle()
			get_viewport().set_input_as_handled()
			return

	# These are for the world. The chat is the game's, and typing in it shouldn't press them either.
	var focused := get_viewport().gui_get_focus_owner()
	if window or _popover or focused is LineEdit or focused is TextEdit:
		return
	for hotkey in _hotkeys:
		if hotkey.try_press(event):
			get_viewport().set_input_as_handled()
			return


func _update_pause() -> void:
	var should_pause := _can_pause() and _windows.get_children().any(func(window: MWindow) -> bool: return window.is_pausing())
	if should_pause and not get_tree().paused:
		get_tree().paused = true
		_has_paused = true
	elif not should_pause and _has_paused:
		_has_paused = false
		# The game's menu leaves it to whoever paused first, so it could be open now without having paused.
		if not _is_paused():
			get_tree().paused = false


# The others would go on without this player.
func _can_pause() -> bool:
	var net := get_node_or_null(^"/root/Net")
	return net == null or not net.is_online()


# The game's own developer panel closes the pause menu too when its key is pressed there.
func _open_from_pause(event: InputEvent) -> void:
	if _is_choosing_key():
		return
	for window: MWindow in _windows.get_children():
		if _is_key_of(window, event):
			get_node(^"/root/Menu").close()
			window.open()
			get_viewport().set_input_as_handled()
			return


func _is_key_of(window: MWindow, event: InputEvent) -> bool:
	return window.action != &"" and _is_pressed(event, window.action) and (window.is_open() or window.can_open())


func _is_pressed(event: InputEvent, action: StringName) -> bool:
	return InputMap.has_action(action) and event.is_action_pressed(action, false, true)


# The one in front, if any are open.
func _get_open_window() -> MWindow:
	for i in range(_windows.get_child_count() - 1, -1, -1):
		var window: MWindow = _windows.get_child(i)
		if window.is_open():
			return window
	return null


func _is_typing() -> bool:
	var focused := get_viewport().gui_get_focus_owner()
	return (focused is LineEdit or focused is TextEdit) and is_ancestor_of(focused)


func _is_paused() -> bool:
	var menu := get_node_or_null(^"/root/Menu")
	return menu != null and menu.has_method("is_open") and menu.is_open() and not menu.is_main_menu()


# Set while the player picks a new key on the game's Controls page.
func _is_choosing_key() -> bool:
	var menu := get_node_or_null(^"/root/Menu")
	return menu != null and menu.get("capturing_input") == true


# With developer mode on, typing an X would delete what the player looks at.
func _update_hotkeys() -> void:
	var should_block := _is_typing()
	if should_block == _has_blocked_hotkeys:
		return
	_has_blocked_hotkeys = should_block
	var core := get_node_or_null(^"/root/Core")
	if core and "hotkeys_enabled" in core:
		core.hotkeys_enabled = not should_block


func _update_tip(delta: float) -> void:
	var target := get_viewport().gui_get_hovered_control()
	while target and not target.has_meta(&"mlib_tip"):
		target = target.get_parent() as Control
	if target != _tip_for:
		_tip_for = target
		_tip_wait = TIP_DELAY
		_tip.hide()
	if target == null or _tip.visible or not target.is_visible_in_tree():
		return
	_tip_wait -= delta
	if _tip_wait > 0.0:
		return
	_tip.text = target.get_meta(&"mlib_tip")
	_tip.show()
	_tip.move_to_front()
	_tip.size = Vector2.ZERO
	var at := _overlay.get_local_mouse_position() + Vector2(14, 20)
	_tip.position = at.min(_overlay.size - _tip.size).max(Vector2.ZERO)


func _close_question() -> void:
	if _question:
		_question.queue_free()
		_question = null
		_call_core(&"release_free_mouse")


func _call_core(method: StringName) -> void:
	var core := get_node_or_null(^"/root/Core")
	if core and core.has_method(method):
		core.call(method, self)


func _make_root(layer: CanvasLayer) -> Control:
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = Style.get_theme()
	layer.add_child(root)
	return root


# The game stretches a small canvas over the whole window, so this undoes that and then applies its own size.
func _fit() -> void:
	var viewport := get_viewport()
	var canvas := viewport.get_visible_rect().size
	var stretch := viewport.get_screen_transform().get_scale().y
	var game_scale := get_tree().root.content_scale_factor
	var pixels := clampf(canvas.y * stretch / BASE_HEIGHT, 0.6, 3.0) * game_scale
	for root: Control in [_windows, _overlay, _huds]:
		root.scale = Vector2.ONE * pixels / stretch
		root.size = canvas / root.scale
	Style.set_pixel_scale(pixels)
	for window: MWindow in _windows.get_children():
		window.fit()


# Where a control is, in the overlay's units.
func _rect_of(control: Control) -> Rect2:
	return _overlay.get_global_transform().affine_inverse() * control.get_global_rect()


func _focus_first(parent: Control) -> void:
	for control: Control in parent.find_children("*", "Control", true, false):
		if control.focus_mode == Control.FOCUS_ALL and control.is_visible_in_tree():
			control.grab_focus(true)
			return


func _label(text: String, type: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = type
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label
