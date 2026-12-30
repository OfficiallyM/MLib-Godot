extends RefCounted

# One page of a window. It is built the first time the player opens it.

# Itself, so that chained calls have a type.
const Page := preload("res://mods-unpacked/OfficiallyM-MLib/ui/page.gd")

const Builder := preload("res://mods-unpacked/OfficiallyM-MLib/ui/builder.gd")

var title: String
var button: Button
# Null until it has been opened.
var root: Control

var _build: Callable
var _scrolls := true
var _is_waiting := false


func _init(name: String, build: Callable) -> void:
	title = name
	_build = build


## For pages with a grid or panes(), which use the height of the window and scroll by themselves.
func without_scroll() -> Page:
	_scrolls = false
	return self


## Moves its button to the bottom of the sidebar.
func at_bottom() -> Page:
	button.reparent(button.get_meta(&"bottom"), false)
	return self


## Builds the page again, at the end of this frame. For only a part of a page, use section() instead.
func rebuild() -> void:
	if root and not _is_waiting:
		_is_waiting = true
		_rebuild_now.call_deferred()


func open_in(parent: Control) -> void:
	if root == null:
		_make(parent)
	root.show()


func _rebuild_now() -> void:
	_is_waiting = false
	var parent := root.get_parent()
	var was_visible := root.visible
	parent.remove_child(root)
	root.queue_free()
	_make(parent)
	root.visible = was_visible


func _make(parent: Control) -> void:
	var column: VBoxContainer
	if _scrolls:
		column = Builder.make_scroll()
		root = column.get_meta(&"scroll")
		root.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
		# Only for rows that don't fit. Without it they would make the window wider than the player wants.
		root.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	else:
		column = VBoxContainer.new()
		root = column
	parent.add_child(root)
	_build.call(Builder.new(column))
