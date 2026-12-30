extends VBoxContainer

const Icons := preload("res://mods-unpacked/OfficiallyM-MLib/ui/icons.gd")
const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")

# How long it may add tiles for in one frame, so that hundreds of them don't make the game stutter.
const MAKE_TIME_USEC := 4000

var _tile_size := Vector2(98, 96)
var _action: Callable
var _items: Array = []
# In the same order as the items. There are fewer while they are still being made.
var _tiles: Array[Button] = []
var _search: LineEdit
var _count: Label
var _nothing: Label
var _area: ScrollContainer
var _grid: GridContainer


func _init(items: Array, action: Callable) -> void:
	_action = action
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	custom_minimum_size.y = 260

	var top := HBoxContainer.new()
	add_child(top)
	_search = LineEdit.new()
	_search.placeholder_text = "Search"
	_search.clear_button_enabled = true
	_search.context_menu_enabled = false
	_search.custom_minimum_size.y = Style.CONTROL_HEIGHT
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.text_changed.connect(func(_text: String) -> void:
		_area.scroll_vertical = 0
		_filter())
	top.add_child(_search)
	_count = Label.new()
	_count.theme_type_variation = &"MLibHint"
	top.add_child(_count)

	_nothing = Label.new()
	_nothing.text = "Nothing found"
	_nothing.theme_type_variation = &"MLibSoft"
	_nothing.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_nothing)

	_area = ScrollContainer.new()
	# It never scrolls sideways. But when that is disabled the window can't get narrower than the columns it has now, so
	# there would never be fewer of them.
	_area.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_area.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	_area.follow_focus = true
	_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_area.resized.connect(_fit)
	add_child(_area)
	_grid = GridContainer.new()
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_area.add_child(_grid)
	set_items(items)


func tile_size(width: float, height: float) -> VBoxContainer:
	_tile_size = Vector2(width, height)
	for tile in _tiles:
		tile.custom_minimum_size = _tile_size
	_fit()
	return self


func placeholder(text: String) -> VBoxContainer:
	_search.placeholder_text = text
	return self


## Replaces all of the items. The search stays.
func set_items(items: Array) -> void:
	_items = items
	for tile in _tiles:
		tile.queue_free()
	_tiles.clear()
	set_process(true)
	_filter()


func _process(_delta: float) -> void:
	var until := Time.get_ticks_usec() + MAKE_TIME_USEC
	while _tiles.size() < _items.size() and Time.get_ticks_usec() < until:
		_add_tile(_items[_tiles.size()])
	if _tiles.size() == _items.size():
		set_process(false)


func _add_tile(item: Dictionary) -> void:
	var tile := Button.new()
	tile.text = item.get("text", "")
	tile.theme_type_variation = &"MLibTile"
	tile.custom_minimum_size = _tile_size
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.clip_text = true
	tile.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tile.icon = item.get("icon")
	tile.expand_icon = true
	tile.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tile.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	tile.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Long names are cut off, so they can always be read here.
	tile.set_meta(&"mlib_tip", item.get("tip", tile.text))
	tile.visible = _matches(item)
	tile.pressed.connect(func() -> void: _action.call(item.get("value", item)))
	_grid.add_child(tile)
	_tiles.append(tile)


func _filter() -> void:
	var shown := 0
	for i in _items.size():
		var is_match := _matches(_items[i])
		if is_match:
			shown += 1
		if i < _tiles.size():
			_tiles[i].visible = is_match
	_count.text = str(shown) if shown == _items.size() else "%d of %d" % [shown, _items.size()]
	_nothing.visible = shown == 0


# Every word has to be in there somewhere, in any order.
func _matches(item: Dictionary) -> bool:
	var text := ("%s %s" % [item.get("text", ""), item.get("words", "")]).to_lower()
	for word in _search.text.to_lower().split(" ", false):
		if not text.contains(word):
			return false
	return true


func _fit() -> void:
	var room := _area.size.x - _area.get_v_scroll_bar().size.x
	_grid.columns = maxi(1, floori((room + Style.SPACING) / (_tile_size.x + Style.SPACING)))
