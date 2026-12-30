extends RefCounted

# The options of a choice or dropdown. See dropdown() in builder.gd for what they can be given as.

var names: Array
var values: Array


func _init(options: Variant, current: Variant) -> void:
	if options is Dictionary:
		names = options.keys()
		# The names in enums are written like ROUGH_ROAD.
		if names.all(func(name: Variant) -> bool: return str(name) == str(name).to_upper()):
			names = names.map(func(name: Variant) -> String: return str(name).capitalize())
		values = options.values()
	else:
		names = options
		values = names if current is String or current is StringName else range(names.size())


# -1 if it isn't one of them.
func find(value: Variant) -> int:
	for i in values.size():
		if typeof(values[i]) == typeof(value) and values[i] == value:
			return i
	# Numbers from JSON are always floats.
	return values.find(int(value)) if value is float and value == floorf(value) else -1
