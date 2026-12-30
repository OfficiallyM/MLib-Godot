extends RefCounted

# One value that a widget shows and changes. It belongs to an object or a dictionary.

var _target: Variant
var _path: NodePath


## The path is a property's name, or its key in a dictionary. For part of a property, use a colon: "position:x".
func _init(target: Variant, path: String) -> void:
	_target = target
	_path = NodePath(path)
	if read() == null:
		push_warning("MLib: nothing called \"%s\" was found in %s" % [path, target])


# Things in the game can disappear while a window is showing them.
func is_alive() -> bool:
	return typeof(_target) == TYPE_DICTIONARY or is_instance_valid(_target)


func read() -> Variant:
	if not is_alive():
		return null
	if _target is Dictionary:
		return _target.get(String(_path))
	return (_target as Object).get_indexed(_path)


func write(value: Variant) -> void:
	if not is_alive():
		return
	# Sliders and number boxes work with floats.
	if typeof(read()) == TYPE_INT and value is float:
		value = roundi(value)
	if _target is Dictionary:
		_target[String(_path)] = value
	else:
		(_target as Object).set_indexed(_path, value)
