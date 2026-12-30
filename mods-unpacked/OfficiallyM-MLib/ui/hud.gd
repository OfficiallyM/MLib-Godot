extends PanelContainer

const Builder := preload("res://mods-unpacked/OfficiallyM-MLib/ui/builder.gd")
const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")
const Watcher := preload("res://mods-unpacked/OfficiallyM-MLib/ui/watcher.gd")

const MARGIN := 20
const MIN_WIDTH := 160


func _init(corner: Control.LayoutPreset, build: Callable) -> void:
	theme_type_variation = &"MLibHud"
	set_anchors_and_offsets_preset(corner, Control.PRESET_MODE_MINSIZE, MARGIN)
	# It grows away from the edges it is on.
	grow_horizontal = _grow_from(anchor_left)
	grow_vertical = _grow_from(anchor_top)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	column.custom_minimum_size.x = MIN_WIDTH
	add_child(column)
	build.call(Builder.new(column))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for control: Control in find_children("*", "Control", true, false):
		control.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Hides it while the function returns false.
func visible_when(condition: Callable) -> PanelContainer:
	Watcher.watch(self, condition, func(on: bool) -> void: visible = on)
	return self


func without_background() -> PanelContainer:
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	return self


static func _grow_from(anchor: float) -> Control.GrowDirection:
	if anchor == 0.0:
		return Control.GROW_DIRECTION_END
	return Control.GROW_DIRECTION_BEGIN if anchor == 1.0 else Control.GROW_DIRECTION_BOTH
