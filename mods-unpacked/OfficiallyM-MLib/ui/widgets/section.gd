extends VBoxContainer

const Watcher := preload("res://mods-unpacked/OfficiallyM-MLib/ui/watcher.gd")

var _build: Callable
var _make_ui: Callable
var _is_waiting := false


func _init(build: Callable, make_ui: Callable) -> void:
	_build = build
	_make_ui = make_ui
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_build_now()


## Builds it again, at the end of this frame. It is safe to call from a button inside of it.
func rebuild() -> void:
	if not _is_waiting:
		_is_waiting = true
		_build_now.call_deferred()


## Builds it again whenever the function returns something else than before.
func rebuild_when(read: Callable) -> VBoxContainer:
	# The first call is about what was just built.
	var is_first := [true]
	Watcher.watch(self, read, func(_value: Variant) -> void:
		if not is_first[0]:
			rebuild()
		is_first[0] = false)
	return self


func _build_now() -> void:
	_is_waiting = false
	for child in get_children():
		remove_child(child)
		child.queue_free()
	if _build.is_valid():
		_build.call(_make_ui.call(self))
