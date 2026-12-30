extends BoxContainer

# What every widget with a value has in common: a name on the left, the control on the right, and a reset button if there
# is something to go back to. In a narrow place the name goes above the control.

const Binding := preload("res://mods-unpacked/OfficiallyM-MLib/ui/binding.gd")
const MButton := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/button.gd")
const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")
const Watcher := preload("res://mods-unpacked/OfficiallyM-MLib/ui/watcher.gd")

const NARROW := 380.0

var binding: Binding
var title: Label
# The controls go in here.
var body: HBoxContainer

var _reset: MButton
var _default: Variant
var _on_change: Array[Callable] = []
var _is_alive := true
var _is_enabled := true


func _init(text: String, bound: Binding) -> void:
	binding = bound
	title = Label.new()
	title.text = text
	title.visible = text != ""
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(title)

	body = HBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_stretch_ratio = 1.6
	body.custom_minimum_size.y = Style.CONTROL_HEIGHT
	add_child(body)
	# Not while the containers are still being laid out.
	resized.connect(_fit, CONNECT_DEFERRED)


func _ready() -> void:
	Watcher.watch(self, _read, _update)


## Explains it when the mouse is over it.
func tip(text: String) -> Control:
	set_meta(&"mlib_tip", text)
	return self


## Adds a button that puts this value back. It only shows while the value is a different one.
func resets_to(value: Variant) -> Control:
	_default = value
	_reset = MButton.new("", func() -> void: commit(_default)).with_icon("undo").ghost().tip("Reset")
	body.add_child(_reset)
	refresh()
	return self


## Calls this when the player changes the value. It gets the new value, if it takes one.
func on_change(action: Callable) -> Control:
	_on_change.append(action)
	return self


## Greys it out while the function returns false.
func enabled_when(condition: Callable) -> Control:
	Watcher.watch(self, condition, func(on: bool) -> void:
		_is_enabled = on
		_update_enabled())
	return self


func visible_when(condition: Callable) -> Control:
	Watcher.watch(self, condition, func(on: bool) -> void: visible = on)
	return self


# Called by widgets when the player changes the value.
func commit(value: Variant) -> void:
	binding.write(value)
	var written: Variant = binding.read()
	for action in _on_change:
		if action.get_argument_count() > 0:
			action.call(written)
		else:
			action.call()


# Shows the value again, for when how it is shown has changed. Widgets are on screen before their settings are made.
func refresh() -> void:
	if is_node_ready():
		_update(binding.read())


# Shows a value without changing it. Every widget has its own.
func show_value(_value: Variant) -> void:
	pass


# Null once the object is gone.
func _read() -> Variant:
	return binding.read()


func _update(value: Variant) -> void:
	_is_alive = value != null
	_update_enabled()
	if not _is_alive:
		return
	show_value(value)
	if _reset:
		# Hidden without giving up its space, or the control would change size.
		var is_default := _is_default(value)
		_reset.modulate.a = 0.0 if is_default else 1.0
		_reset.mouse_filter = Control.MOUSE_FILTER_IGNORE if is_default else Control.MOUSE_FILTER_STOP
		_reset.focus_mode = Control.FOCUS_NONE if is_default else Control.FOCUS_ALL


func _is_default(value: Variant) -> bool:
	if (value is float or value is int) and (_default is float or _default is int):
		return is_equal_approx(value, _default)
	return typeof(value) == typeof(_default) and value == _default


func _update_enabled() -> void:
	var on := _is_alive and _is_enabled
	modulate.a = 1.0 if on else 0.45
	_set_enabled(self, on)


func _set_enabled(node: Node, on: bool) -> void:
	if node is BaseButton:
		node.disabled = not on
	elif node is LineEdit or node is TextEdit or node is Slider:
		node.editable = on
	for child in node.get_children():
		_set_enabled(child, on)


func _fit() -> void:
	vertical = size.x < NARROW and title.visible
	add_theme_constant_override("separation", 2 if vertical else Style.SPACING)
