extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/field.gd"

const Options := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/options.gd")
const Segments := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/segments.gd")

var _options: Options
var _segments: Segments


func _init(text: String, bound: Binding, options: Variant) -> void:
	super(text, bound)
	_options = Options.new(options, bound.read())
	_segments = Segments.new(_options.names)
	_segments.picked.connect(func(index: int) -> void:
		# Clicking the chosen one again would switch it off.
		_segments.select(index)
		commit(_options.values[index]))
	body.add_child(_segments)


func show_value(value: Variant) -> void:
	_segments.select(_options.find(value))
