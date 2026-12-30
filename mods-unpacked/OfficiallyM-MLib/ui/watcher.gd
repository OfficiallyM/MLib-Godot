extends Node

# Keeps a control up to date by reading something every frame. It only does so while the player could see it, and only
# calls back when the value is a new one.

var _read: Callable
var _show: Callable
var _last: Variant
var _has_read := false


static func watch(control: Control, read: Callable, show: Callable) -> void:
	var watcher := new()
	watcher._read = read
	watcher._show = show
	control.add_child(watcher, false, Node.INTERNAL_MODE_BACK)


func _ready() -> void:
	_check()


func _process(_delta: float) -> void:
	# The parent, because the control itself may be hidden until this shows it.
	var parent := get_parent().get_parent() as CanvasItem
	if parent == null or parent.is_visible_in_tree():
		_check()


func _check() -> void:
	# What it reads from can be gone, for example when the mod removed it.
	if not _read.is_valid():
		return
	var value: Variant = _read.call()
	if _has_read and typeof(value) == typeof(_last) and value == _last:
		return
	_has_read = true
	# A copy, or changes inside of it would go unnoticed.
	_last = value.duplicate() if value is Array or value is Dictionary else value
	_show.call(value)
