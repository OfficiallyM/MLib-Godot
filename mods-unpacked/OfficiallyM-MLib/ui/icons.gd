extends RefCounted

# Icons, drawn from SVG in white so that they can be tinted. They are redrawn when the size of the UI changes.

const SVG := "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"#fff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">%s</svg>"

static var _shapes := {
	"arrow_left": "<path d='M19 12H5M11 6l-6 6 6 6'/>",
	"bolt": "<path d='M13 3 5 14h6l-1 7 8-11h-6z'/>",
	"box": "<path d='M12 3l8 4.5v9L12 21l-8-4.5v-9zM4 7.5l8 4.5 8-4.5M12 12v9'/>",
	"brush": "<path d='M20 4 10 14M10 14a3.5 3.5 0 0 0-5 3c0 1.5-1 2.5-2 3 4 1 8 0 8-4a3 3 0 0 0-1-2z'/>",
	"car": "<path d='M4 16v-4l2-5.5h12l2 5.5v4zM4 12h16M6 16v2.5M18 16v2.5'/>",
	"check": "<path d='M5 12.5l5 5L19 7'/>",
	"chevron_down": "<path d='M5 9l7 7 7-7'/>",
	"chevron_left": "<path d='M15 5l-7 7 7 7'/>",
	"chevron_right": "<path d='M9 5l7 7-7 7'/>",
	"chevron_up": "<path d='M5 15l7-7 7 7'/>",
	"close": "<path d='M6 6l12 12M18 6L6 18'/>",
	"copy": "<rect x='9' y='9' width='11' height='11' rx='2'/><path d='M5 15H4V6a2 2 0 0 1 2-2h9v1'/>",
	"drop": "<path d='M12 3.5s6.5 6.5 6.5 11a6.5 6.5 0 0 1-13 0C5.5 10 12 3.5 12 3.5z'/>",
	"eye": "<path d='M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z'/><circle cx='12' cy='12' r='2.8'/>",
	"gear": "<circle cx='12' cy='12' r='3.2'/><circle cx='12' cy='12' r='7'/><path d='M12 2v3M12 19v3M2 12h3M19 12h3M4.93 4.93l2.12 2.12M16.95 16.95l2.12 2.12M4.93 19.07l2.12-2.12M16.95 7.05l2.12-2.12'/>",
	"grip": "<path d='M20 9L9 20M20 14l-6 6M20 19l-1 1'/>",
	"home": "<path d='M4 11l8-7 8 7M6 9.5V20h12V9.5'/>",
	"info": "<circle cx='12' cy='12' r='9'/><path d='M12 11v5M12 7.8v.1'/>",
	"list": "<path d='M9 6h11M9 12h11M9 18h11M4.5 6v.1M4.5 12v.1M4.5 18v.1'/>",
	"minus": "<path d='M5 12h14'/>",
	"paste": "<path d='M9 5H6v15h12V5h-3'/><rect x='9' y='3' width='6' height='4' rx='1'/>",
	"player": "<circle cx='12' cy='8' r='4'/><path d='M4.5 20.5a7.5 7.5 0 0 1 15 0'/>",
	"plus": "<path d='M5 12h14M12 5v14'/>",
	"refresh": "<path d='M20 11A8 8 0 0 0 5.5 7L4 8.5M4 4v4.5h4.5M4 13a8 8 0 0 0 14.5 4l1.5-1.5M20 20v-4.5h-4.5'/>",
	"search": "<circle cx='10.5' cy='10.5' r='6.5'/><path d='M15.5 15.5L20 20'/>",
	"sliders": "<path d='M4 7h9M17 7h3M4 17h3M11 17h9'/><circle cx='15' cy='7' r='2'/><circle cx='9' cy='17' r='2'/>",
	"star": "<path fill='#fff' d='M12 3.1l2.7 5.7 6.3.8-4.6 4.3 1.2 6.2L12 17l-5.6 3.1 1.2-6.2L3 9.6l6.3-.8z'/>",
	"star_outline": "<path d='M12 3.1l2.7 5.7 6.3.8-4.6 4.3 1.2 6.2L12 17l-5.6 3.1 1.2-6.2L3 9.6l6.3-.8z'/>",
	"trash": "<path d='M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v5M14 11v5'/>",
	"undo": "<path d='M9 4L5 8l4 4M5 8h9a6 6 0 0 1 0 12h-4'/>",
	"warning": "<path d='M12 4L2.5 20h19zM12 10v4.5M12 17.3v.1'/>",
	# The handle of sliders.
	"knob": "<rect x='7' y='1' width='10' height='22' rx='1' fill='#d0d0d0' stroke='none'/>",
	"knob_bright": "<rect x='7' y='1' width='10' height='22' rx='1' fill='#ffffff' stroke='none'/>",
}

# By name, then by size.
static var _textures := {}
static var _pixel_scale := 1.0


static func add(name: String, svg: String) -> void:
	_shapes[name] = svg
	for size: int in _textures.get(name, {}):
		_draw(name, size)


static func get_icon(name: String, size := 16) -> Texture2D:
	if not _shapes.has(name):
		push_warning("MLib: there is no icon called \"%s\"" % name)
		return null
	if not _textures.has(name):
		_textures[name] = {}
	if not _textures[name].has(size):
		_textures[name][size] = ImageTexture.new()
		_draw(name, size)
	return _textures[name][size]


static func get_names() -> Array:
	return _shapes.keys().filter(func(name: String) -> bool: return not name.begins_with("knob"))


static func set_pixel_scale(scale: float) -> void:
	if is_equal_approx(scale, _pixel_scale):
		return
	_pixel_scale = scale
	for name: String in _textures:
		for size: int in _textures[name]:
			_draw(name, size)


static func _draw(name: String, size: int) -> void:
	var image := Image.new()
	if image.load_svg_from_string(SVG % _shapes[name], maxf(size * _pixel_scale, 1.0) / 24.0) != OK:
		push_warning("MLib: the icon \"%s\" is not valid SVG" % name)
		return
	var texture: ImageTexture = _textures[name][size]
	texture.set_image(image)
	texture.set_size_override(Vector2i(size, size))
