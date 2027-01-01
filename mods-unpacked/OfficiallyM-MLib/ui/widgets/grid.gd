extends VBoxContainer

const Icons := preload("res://mods-unpacked/OfficiallyM-MLib/ui/icons.gd")
const Style := preload("res://mods-unpacked/OfficiallyM-MLib/ui/style.gd")

# How long it may add tiles for in one frame, so that hundreds of them don't make the game stutter.
const MAKE_TIME_USEC := 4000
const GEAR_SIZE := 22.0

var _tile_size := Vector2(98, 96)
var _action: Callable
var _items: Array = []
# In the same order as the items. There are fewer while they are still being made.
var _tiles: Array[Button] = []
# From with_options(), and the gear of each tile that has one, by the number of its item.
var _open_options: Callable
var _is_changed: Callable
var _gears := {}
# From search_with(). Without it, every word has to be in the text.
var _find: Callable
var _is_sorted := false
var _found: Array = []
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


## Puts a gear on the items with "has_options". The action gets the same as the grid's own. It is also called for a right
## click on the tile. The gear lights up while the second function returns true for the item.
func with_options(action: Callable, is_changed := Callable()) -> VBoxContainer:
	_open_options = action
	_is_changed = is_changed
	return self


## For when what the gears show may have changed.
func update_gears() -> void:
	for index: int in _gears:
		_light_gear(index)


## Searches in another way. The function gets the text, and returns the numbers of the items to show, best one first.
func search_with(find: Callable) -> VBoxContainer:
	_find = find
	return self


## Replaces all of the items. The search stays.
func set_items(items: Array) -> void:
	_items = items
	for tile in _tiles:
		tile.queue_free()
	_tiles.clear()
	_gears.clear()
	_is_sorted = false
	set_process(true)
	_filter()


func _process(_delta: float) -> void:
	var until := Time.get_ticks_usec() + MAKE_TIME_USEC
	while _tiles.size() < _items.size() and Time.get_ticks_usec() < until:
		_add_tile(_items[_tiles.size()])
	if _tiles.size() == _items.size():
		set_process(false)
	if _is_searching_with_find():
		_show_found()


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
	# With a search of its own, _show_found() decides.
	tile.visible = not _is_searching_with_find() and (_find.is_valid() or _matches(item))
	tile.pressed.connect(func() -> void: _action.call(_value_of(item)))
	_grid.add_child(tile)
	_tiles.append(tile)
	if _open_options.is_valid() and item.get("has_options", false):
		_add_gear(tile, item)


func _add_gear(tile: Button, item: Dictionary) -> void:
	var gear := Button.new()
	gear.theme_type_variation = &"MLibGhost"
	gear.icon = Icons.get_icon("gear")
	gear.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear.focus_mode = Control.FOCUS_NONE
	gear.set_meta(&"mlib_tip", "Options")
	for state in ["normal", "hover", "pressed"]:
		gear.add_theme_stylebox_override(state, Style.box(Style.CLEAR if state == "normal" else Style.HOVER))
	tile.add_child(gear)
	gear.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	gear.offset_left = -GEAR_SIZE - 2
	gear.offset_right = -2
	gear.offset_top = 2
	gear.offset_bottom = GEAR_SIZE + 2
	var open := func() -> void: _open_options.call(_value_of(item))
	gear.pressed.connect(open)
	tile.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			tile.accept_event()
			open.call())
	_gears[_tiles.size() - 1] = gear
	_light_gear(_tiles.size() - 1)


func _light_gear(index: int) -> void:
	var is_lit: bool = _is_changed.is_valid() and _is_changed.call(_value_of(_items[index]))
	_gears[index].modulate = Style.as_text(Style.ACCENT) if is_lit else Style.TEXT_SOFT


func _value_of(item: Dictionary) -> Variant:
	return item.get("value", item)


func _filter() -> void:
	if _find.is_valid():
		_filter_with_find()
		return
	var shown := 0
	for i in _items.size():
		var is_match := _matches(_items[i])
		if is_match:
			shown += 1
		if i < _tiles.size():
			_tiles[i].visible = is_match
	_show_count(shown)


func _filter_with_find() -> void:
	var is_searching := _is_searching_with_find()
	_found = _find.call(_search.text) if is_searching else range(_items.size())
	_show_count(_found.size())
	for tile in _tiles:
		tile.hide()
	_show_found()
	_is_sorted = is_searching


# The ones that are still being made come later.
func _show_found() -> void:
	# Moving them is only needed when a search has changed the order.
	var is_moving := _is_sorted or _is_searching_with_find()
	var place := 0
	for index: int in _found:
		if index >= _tiles.size():
			continue
		if is_moving:
			_grid.move_child(_tiles[index], place)
		_tiles[index].show()
		place += 1


func _is_searching_with_find() -> bool:
	return _find.is_valid() and _search.text.strip_edges() != ""


func _show_count(shown: int) -> void:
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
