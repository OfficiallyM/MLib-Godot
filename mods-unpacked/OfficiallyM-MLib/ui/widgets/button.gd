extends Button

# Itself, so that chained calls have a type.
const MButton := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/button.gd")

const Icons := preload("res://mods-unpacked/OfficiallyM-MLib/ui/icons.gd")
const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")
const Watcher := preload("res://mods-unpacked/OfficiallyM-MLib/ui/watcher.gd")

const CONFIRM_TIME := 3.0

var _action: Callable
# What it says while it waits for the second click. Empty if one click is enough.
var _question := ""
var _label := ""
var _asked_at := -1


func _init(label: String, action: Callable) -> void:
	text = label
	_action = action
	_set_style(&"MLibPrimary")
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	custom_minimum_size = Vector2(Style.CONTROL_HEIGHT, Style.CONTROL_HEIGHT)
	icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if label == "" else HORIZONTAL_ALIGNMENT_LEFT
	pressed.connect(_on_pressed)


## Grey, for everything but the main action.
func secondary() -> MButton:
	_set_style(&"MLibSecondary")
	return self


## Without a background until the mouse is over it.
func ghost() -> MButton:
	_set_style(&"MLibGhost")
	return self


## Red, for deleting things.
func danger() -> MButton:
	_set_style(&"MLibDanger")
	return self


## As wide as the page or panel it is in.
func wide() -> MButton:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return self


func with_icon(icon_name: String) -> MButton:
	icon = Icons.get_icon(icon_name)
	return self


## Needs a second click before it does anything.
func confirm(question := "Are you sure?") -> MButton:
	_question = question
	return self


## Explains it when the mouse is over it.
func tip(description: String) -> MButton:
	set_meta(&"mlib_tip", description)
	return self


## Greys it out while the function returns false.
func enabled_when(condition: Callable) -> MButton:
	Watcher.watch(self, condition, func(on: bool) -> void:
		disabled = not on
		modulate.a = 1.0 if on else 0.45)
	return self


func visible_when(condition: Callable) -> MButton:
	Watcher.watch(self, condition, func(on: bool) -> void: visible = on)
	return self


func _set_style(type: StringName) -> void:
	theme_type_variation = type
	if text != "":
		return
	# The room next to the text would make a button with only an icon too wide.
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var square := Style.get_theme().get_stylebox(state, type).duplicate()
		square.content_margin_left = 8
		square.content_margin_right = 8
		add_theme_stylebox_override(state, square)


func _process(_delta: float) -> void:
	if _asked_at >= 0 and Time.get_ticks_msec() - _asked_at > CONFIRM_TIME * 1000.0:
		_stop_asking()


func _on_pressed() -> void:
	if _question != "" and _asked_at < 0:
		_asked_at = Time.get_ticks_msec()
		_label = text
		text = _question
		return
	if _asked_at >= 0:
		_stop_asking()
	if _action.is_valid():
		_action.call()


func _stop_asking() -> void:
	_asked_at = -1
	text = _label
