extends "res://mods-unpacked/OfficiallyM-MLib/ui/widgets/field.gd"

const NumberBox := preload("res://mods-unpacked/OfficiallyM-MLib/ui/widgets/number_box.gd")

var _slider: HSlider
var _box: NumberBox
var _suffix: Label


func _init(text: String, bound: Binding, lowest: float, highest: float) -> void:
	super(text, bound)
	_slider = HSlider.new()
	_slider.min_value = lowest
	_slider.max_value = highest
	# The wheel scrolls the page instead.
	_slider.scrollable = false
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slider.size_flags_vertical = Control.SIZE_FILL
	_slider.custom_minimum_size.x = 60
	_slider.value_changed.connect(_on_moved)
	_slider.gui_input.connect(_on_input)
	body.add_child(_slider)

	_box = NumberBox.new()
	_box.lowest = lowest
	_box.highest = highest
	_box.changed.connect(func(value: float) -> void: commit(value))
	body.add_child(_box)

	_suffix = Label.new()
	_suffix.theme_type_variation = &"MLibSoft"
	_suffix.hide()
	body.add_child(_suffix)
	step(1.0 if typeof(bound.read()) == TYPE_INT else 0.01)


## The smallest amount it moves by.
func step(amount: float) -> Control:
	_slider.step = amount
	_box.decimals = _decimals_of(amount * _box.shown_scale)
	refresh()
	return self


## Shows 0 to 1 as 0% to 100%.
func percent() -> Control:
	_box.shown_scale = 100.0
	step(0.01)
	return suffix("%")


## Text behind the number, like "kg".
func suffix(text: String) -> Control:
	_suffix.text = text
	_suffix.show()
	return self


func show_value(value: Variant) -> void:
	_slider.set_value_no_signal(value)
	_box.show_number(value)


# The arrow keys and a gamepad would take forever with small steps.
func _on_input(event: InputEvent) -> void:
	if not _slider.editable:
		return
	var direction := 0
	if event.is_action_pressed(&"ui_left", true):
		direction = -1
	elif event.is_action_pressed(&"ui_right", true):
		direction = 1
	if direction != 0:
		_slider.value += direction * maxf(_slider.step, (_slider.max_value - _slider.min_value) / 40.0)
		_slider.accept_event()


func _on_moved(value: float) -> void:
	_box.show_number(value)
	commit(value)


static func _decimals_of(amount: float) -> int:
	for count in 6:
		if is_zero_approx(fmod(amount * pow(10, count) + 0.00001, 1.0) - 0.00001):
			return count
	return 6
