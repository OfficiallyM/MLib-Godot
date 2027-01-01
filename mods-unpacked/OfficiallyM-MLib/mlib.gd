extends RefCounted

# What other mods use:
#	const MLib := preload("res://mods-unpacked/OfficiallyM-MLib/mlib.gd")

const Hotkey := preload("res://mods-unpacked/OfficiallyM-MLib/ui/hotkey.gd")
const Hub := preload("res://mods-unpacked/OfficiallyM-MLib/ui/hub.gd")
const Hud := preload("res://mods-unpacked/OfficiallyM-MLib/ui/hud.gd")
const Icons := preload("res://mods-unpacked/OfficiallyM-MLib/ui/icons.gd")
const MWindow := preload("res://mods-unpacked/OfficiallyM-MLib/ui/window.gd")
const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")
# The type of the "ui" that pages are built with.
const Ui := preload("res://mods-unpacked/OfficiallyM-MLib/ui/builder.gd")


## A window that starts closed. Give it pages with page(), or a single one with content().
static func window(title: String) -> MWindow:
	var made := MWindow.new(title)
	Hub.instance.add_window(made)
	return made


## A panel that is always on screen while playing and can't be clicked. The corner is one of Control's presets, like
## Control.PRESET_TOP_LEFT.
static func hud(corner: Control.LayoutPreset, build: Callable) -> Hud:
	var made := Hud.new(corner, build)
	Hub.instance.add_hud(made)
	return made


## A key that does something in the world. The player can change it in the game's controls. It does nothing while a window
## or the game's menu is open, or while the player is typing.
static func hotkey(action: StringName, label: String, key: Key, pressed: Callable) -> Hotkey:
	var made := Hotkey.new(action, label, key, pressed)
	Hub.instance.add_hotkey(made)
	return made


## Shows a message in the corner of the screen for a few seconds.
static func notify(title: String, message := "") -> void:
	Hub.instance.notify(title, message, Style.INFO, "info")


static func notify_success(title: String, message := "") -> void:
	Hub.instance.notify(title, message, Style.GOOD, "check")


static func notify_warning(title: String, message := "") -> void:
	Hub.instance.notify(title, message, Style.WARNING, "warning")


static func notify_error(title: String, message := "") -> void:
	Hub.instance.notify(title, message, Style.BAD, "close")


## Asks the player to confirm something. The action only runs if they do.
static func ask(title: String, message: String, button: String, action: Callable) -> void:
	Hub.instance.ask(title, message, button, action)


## Adds an icon, or replaces one. The SVG is what goes inside the <svg> tag, on a 24x24 grid, drawn with white strokes.
static func add_icon(name: String, svg: String) -> void:
	Icons.add(name, svg)
