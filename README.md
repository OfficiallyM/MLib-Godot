# MLib

A UI library for mods of The Long Drive (the Godot version). The MLibDemo mod shows everything in it: press F10 in the game, and look at its code in [demo](demo/mods-unpacked/OfficiallyM-MLibDemo) for examples.

## Getting started

Add `"dependencies": ["OfficiallyM-MLib"]` to your mod's `manifest.json`. Then:

```gdscript
extends Node

const MLib := preload("res://mods-unpacked/OfficiallyM-MLib/mlib.gd")

var god_mode := false
var walk_speed := 3.5


func _ready() -> void:
	var window := MLib.window("My mod").opened_by(&"my_mod", "My mod", KEY_F10)
	window.page("Player", _build_player)


func _build_player(ui: MLib.Ui) -> void:
	ui.header("Player")
	ui.toggle("God mode", self, "god_mode")
	ui.slider("Walk speed", self, "walk_speed", 1, 10).step(0.5).resets_to(3.5)
	ui.button("Heal", _heal).with_icon("plus")


func _heal() -> void:
	MLib.notify_success("Healed")
```

That is all there is to it. The window frees the mouse, closes with Escape, stays on the screen, and its key is in the game's controls.

A page is built once, when it is first opened. After that, widgets follow their value, whether the player or the game changes it.

## Windows

| | |
|---|---|
| `MLib.window(title)` | Makes a window. |
| `.sized(width, height)`, `.smallest(width, height)` | Sizes are for a 1080p screen, and scale with others. |
| `.opened_by(action, label, key)` | The key that opens and closes it. |
| `.only_when(function)` | It can only be open while the function returns true, for example to keep it off the main menu. |
| `.slides_from(SIDE_RIGHT)` | Where it comes from. The left if you don't say. |
| `.pauses_game()` | Pauses the game while it is open, except in multiplayer. |
| `.title_button(text, action)` | A small button in the title bar, on every page. |
| `.footer(left, right)` | Small text along the bottom, like the version and who made it. |
| `.page(title, build)` | Adds a page with a button in the sidebar. An icon for it can go last. |
| `.content(build)` | For a window with only one page, without a sidebar. |
| `.open()`, `.close()`, `.toggle()`, `.is_open()`, `.show_page(title)` | |
| `opened`, `closed` | Signals. |

Pages have `.without_scroll()` (for a grid or panes), `.at_bottom()` (of the sidebar) and `.rebuild()`.

## Other things on the screen

| | |
|---|---|
| `MLib.notify(title, message)` | Also `notify_success`, `notify_warning` and `notify_error`. |
| `MLib.ask(title, message, button, action)` | A question. The action is only called on a yes. |
| `MLib.hud(Control.PRESET_TOP_LEFT, build)` | A panel that is always there. Has `.visible_when(function)` and `.without_background()`. |
| `MLib.hotkey(action, label, key, function)` | A key that does something in the world, which the player can change in the game's controls. Has `.only_when(function)`, and `.text()` for what the key is now. |
| `MLib.add_icon(name, svg)` | Adds an icon. It should be white, and 24 by 24. |

## Text and pictures

`header`, `subheader`, `label`, `paragraph`, `hint`, `info(name, value)`, `badge(text, color)`, `icon(name)`, `image(texture, size)` and `progress(name, function)`.

Text can also be a function, and then it stays up to date: `ui.info("FPS", Engine.get_frames_per_second)`.

## Buttons

`button(text, action)` and `icon_button(icon, tip, action)`. Then any of:

- `.secondary()`, `.ghost()`, `.danger()` for how it looks
- `.with_icon(name)`, `.wide()`, `.tip(text)`
- `.confirm()` to need a second click
- `.enabled_when(function)`, `.visible_when(function)`

## Values

These take a name, the object (or dictionary) that has the value, and what the value is called in there. For a part of something, use a colon: `"position:x"`.

| | |
|---|---|
| `toggle(name, target, property)` | |
| `slider(name, target, property, lowest, highest)` | `.step(amount)`, `.percent()`, `.suffix(text)` |
| `number(name, target, property)` | `.limits(lowest, highest)`, `.step(amount)` |
| `text_field(name, target, property)` | `.placeholder(text)`, `.max_length(length)`, `.on_submit(function)` |
| `text_box(name, target, property)` | `.lines(count)` |
| `choice(name, target, property, options)` | Wraps onto more lines when there is not enough room |
| `dropdown(name, target, property, options)` | |
| `color(name, target, property)` | `.with_alpha()` |
| `color_choice(name, target, property, colours, others)` | Colours next to each other, and one to mix. The others are choices that aren't a colour, like `{"Random": "random"}`. `.names(names)`, `.without_custom()` |
| `vector(name, target, property)` | For Vector2, Vector3 and Vector4. |

Options are an array of names, or a dictionary of names and values. An enum works too.

All of them have `.resets_to(value)`, `.on_change(function)`, `.tip(text)`, `.enabled_when(function)` and `.visible_when(function)`.

If the object disappears, its widgets are greyed out.

## Layout

These return another `ui` to add things to.

| | |
|---|---|
| `row()` | Things next to each other. `push()` moves the rest to the right. |
| `columns([1, 2])` | Next to each other and filling the width, here a third and two thirds. |
| `panes([1, 2])` | An array with a `ui` for each part, as high as the page. For a page `.without_scroll()`. |
| `panel(title)` | A group of things, set apart by a line. |
| `scroll()` | A part that scrolls. |
| `fit_scroll(most)` | As high as what is in it, and only scrolls when that is more than a part of the page, like `0.5`. |
| `fold(title, is_open)` | A part that opens and closes. |

And without another `ui`:

| | |
|---|---|
| `tabs({"Engine": build_engine, "Wheels": build_wheels})` | |
| `section(build)` | A part to build again with `.rebuild()`, or by itself with `.rebuild_when(function)` when what the function returns has changed. |
| `grid(items, action)` | Tiles with a search box. `.placeholder(text)`, `.tile_size(width, height)`, `.set_items(items)`, `.with_options(action, is_changed)`, `.search_with(function)` |
| `space()`, `divider()` | |
| `add(control)` | Any Godot control. |

Items of a grid are dictionaries with `text`, and if you want `icon` (a texture), `tip`, `words` (more to find it by) and `value` (what the action gets).

`.with_options(action, is_changed)` puts a gear on the items that have `has_options`. The action is called for the gear and for a right click, and the gear lights up while `is_changed` returns true for the item. Call `.update_gears()` when that may have changed.

`.search_with(function)` replaces the search. The function gets the text and returns the numbers of the items to show, best one first.
