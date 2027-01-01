extends ScrollContainer

# As high as what is in it, until that is more than a part of the height it is in. Then it scrolls.

var _most: float
var _column: Control


func _init(column: Control, most: float) -> void:
	_column = column
	_most = most
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	follow_focus = true
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(column)
	column.minimum_size_changed.connect(_fit, CONNECT_DEFERRED)


func _ready() -> void:
	get_parent_control().resized.connect(_fit, CONNECT_DEFERRED)
	_fit()


func _fit() -> void:
	if is_inside_tree():
		custom_minimum_size.y = minf(_column.get_combined_minimum_size().y, get_parent_control().size.y * _most)
