extends RefCounted

# A key that does something while the player is in the world.

# Itself, so that chained calls have a type.
const Hotkey := preload("res://mods-unpacked/OfficiallyM-MLib/ui/hotkey.gd")

const SETUP := "res://addons/alapok_core/input_setup.gd"

var action: StringName

var _pressed: Callable
# From only_when(). Always allowed without it.
var _condition: Callable


func _init(action_name: StringName, label: String, key: Key, pressed: Callable) -> void:
	action = action_name
	_pressed = pressed
	register(action, label, key)


## The key goes to the game for as long as the function returns false.
func only_when(condition: Callable) -> Hotkey:
	_condition = condition
	return self


## What the player has to press now, like "X".
func text() -> String:
	return key_text(action)


# Whether it was for this key. Other keys may be held too, like the one to run.
func try_press(event: InputEvent) -> bool:
	if not event.is_action_pressed(action) or (_condition.is_valid() and not _condition.call()):
		return false
	_pressed.call()
	return true


## Adds a key to the game's controls, where the player can change it.
static func register(action_name: StringName, label: String, key: Key) -> void:
	if not InputMap.has_action(action_name):
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.add_action(action_name)
		InputMap.action_add_event(action_name, event)
	if ResourceLoader.exists(SETUP):
		load(SETUP).set_label(action_name, label)
		load(SETUP).set_category(action_name, "Mods")


static func key_text(action_name: StringName) -> String:
	if ResourceLoader.exists(SETUP):
		return load(SETUP).action_text(action_name)
	var events := InputMap.action_get_events(action_name)
	return events[0].as_text().trim_suffix(" - Physical") if not events.is_empty() else ""
