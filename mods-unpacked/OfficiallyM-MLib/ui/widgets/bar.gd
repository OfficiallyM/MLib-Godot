extends HBoxContainer

const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")
const Watcher := preload("res://mods-unpacked/OfficiallyM-MLib/ui/watcher.gd")

var _bar: ProgressBar


func _init(text: String, read: Callable) -> void:
	var title := Label.new()
	title.text = text
	title.visible = text != ""
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(title)

	_bar = ProgressBar.new()
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(60, 10)
	_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bar.size_flags_stretch_ratio = 1.6
	add_child(_bar)

	var number := Label.new()
	number.theme_type_variation = &"MLibSoft"
	number.custom_minimum_size.x = 40
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(number)
	Watcher.watch(self, read, func(value: float) -> void:
		_bar.value = value
		number.text = "%d%%" % roundi(value * 100.0))


func with_color(color: Color) -> HBoxContainer:
	_bar.add_theme_stylebox_override("fill", Style.box(color))
	return self
