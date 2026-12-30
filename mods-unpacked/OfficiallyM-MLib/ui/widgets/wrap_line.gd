extends Container

# Puts its children next to each other over the full width. When they don't fit it uses more lines, with about as many on
# each, so that there is never one left over by itself.

const GAP := 2.0

var _line_count := 1


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		_place_children()


func _get_minimum_size() -> Vector2:
	var smallest := Vector2.ZERO
	for child in _shown():
		smallest = smallest.max(child.get_combined_minimum_size())
	smallest.y = smallest.y * _line_count + GAP * (_line_count - 1)
	return smallest


func _place_children() -> void:
	var children := _shown()
	if children.is_empty() or size.x <= 0.0:
		return
	var count := 1
	while count < children.size() and not _fits(children, count):
		count += 1
	if count != _line_count:
		_line_count = count
		update_minimum_size()

	var height := (size.y - GAP * (count - 1)) / count
	for i in count:
		var line := _get_line(children, i, count)
		var widths := _share_width(line)
		var x := 0.0
		for k in line.size():
			fit_child_in_rect(line[k], Rect2(x, i * (height + GAP), widths[k], height))
			x += widths[k]


func _fits(children: Array[Control], count: int) -> bool:
	for i in count:
		var width := 0.0
		for child in _get_line(children, i, count):
			width += child.get_combined_minimum_size().x
		if width > size.x:
			return false
	return true


func _get_line(children: Array[Control], index: int, count: int) -> Array[Control]:
	# Rounded up, so that the first lines are the fuller ones.
	return children.slice(ceili(float(children.size() * index) / count), ceili(float(children.size() * (index + 1)) / count))


# All the same, except for the ones that need more than that.
func _share_width(line: Array[Control]) -> Array[float]:
	var widths: Array[float] = []
	widths.resize(line.size())
	var room := size.x
	var left := range(line.size())
	while not left.is_empty():
		var share := room / left.size()
		var wide := left.filter(func(k: int) -> bool: return line[k].get_combined_minimum_size().x > share)
		if wide.is_empty() or wide.size() == left.size():
			for k: int in left:
				widths[k] = share
			break
		for k: int in wide:
			widths[k] = line[k].get_combined_minimum_size().x
			room -= widths[k]
			left.erase(k)
	return widths


func _shown() -> Array[Control]:
	var shown: Array[Control] = []
	for child in get_children():
		if child is Control and child.visible and not child.top_level:
			shown.append(child)
	return shown
