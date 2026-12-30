extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/field.gd"

const NumberBox := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/number_box.gd")

var _box: NumberBox
var _step := 1.0


func _init(text: String, bound: Binding) -> void:
	super(text, bound)
	_box = NumberBox.new()
	_box.decimals = 0 if typeof(bound.read()) == TYPE_INT else 4
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.changed.connect(func(value: float) -> void: commit(value))
	body.add_child(MButton.new("", _move.bind(-1)).with_icon("minus").secondary())
	body.add_child(_box)
	body.add_child(MButton.new("", _move.bind(1)).with_icon("plus").secondary())


func limits(lowest: float, highest: float) -> Control:
	_box.lowest = lowest
	_box.highest = highest
	return self


## How much the buttons add or take away.
func step(amount: float) -> Control:
	_step = amount
	return self


func show_value(value: Variant) -> void:
	_box.show_number(value)


func _move(direction: int) -> void:
	var value: Variant = binding.read()
	if value != null:
		# Rounded, because adding 0.1 a few times gives things like 0.30000000000000004.
		commit(snappedf(clampf(value + _step * direction, _box.lowest, _box.highest), 0.000001))
