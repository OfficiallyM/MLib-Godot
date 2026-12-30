extends Node

const MLib := preload("res://mods-unpacked/OfficiallyM-MLib/mlib.gd")

const ChoicesPage := preload("res://mods-unpacked/OfficiallyM-MLibDemo/pages/choices.gd")
const LayoutPage := preload("res://mods-unpacked/OfficiallyM-MLibDemo/pages/layout.gd")
const LivePage := preload("res://mods-unpacked/OfficiallyM-MLibDemo/pages/live.gd")
const TextPage := preload("res://mods-unpacked/OfficiallyM-MLibDemo/pages/text.gd")
const ValuesPage := preload("res://mods-unpacked/OfficiallyM-MLibDemo/pages/values.gd")

var show_hud := false
var window: MLib.MWindow
var small_window: MLib.MWindow
# The pages that are objects have to be kept somewhere, or they'd be gone after _ready().
var pages: Array[RefCounted] = [TextPage.new(), ValuesPage.new(), ChoicesPage.new(), LayoutPage.new(), LivePage.new()]


func _ready() -> void:
	window = MLib.window("MLib demo") \
		.sized(1000, 680) \
		.opened_by(&"mlib_demo", "MLib demo", KEY_F10) \
		.footer("v1.0.0", "Made with ❤️ by M-")
	window.page("Text and icons", pages[0].build)
	window.page("Buttons", _build_buttons)
	window.page("Values", pages[1].build)
	window.page("Choices and colours", pages[2].build)
	window.page("Layout", pages[3].build)
	window.page("Live updates", pages[4].build)
	window.page("Grid", _build_grid).without_scroll()
	window.page("Windows", _build_windows).at_bottom()

	small_window = MLib.window("A small window").sized(480, 320).slides_from(SIDE_RIGHT)
	small_window.content(_build_small_window)

	MLib.hud(Control.PRESET_TOP_LEFT, _build_hud).visible_when(func() -> bool: return show_hud)


func _build_buttons(ui: MLib.Ui) -> void:
	ui.header("Buttons")
	var row := ui.row()
	row.button("Primary", _say.bind("Primary"))
	row.button("Secondary", _say.bind("Secondary")).secondary()
	row.button("Ghost", _say.bind("Ghost")).ghost()
	row.button("Danger", _say.bind("Danger")).danger()

	ui.subheader("With icons")
	row = ui.row()
	row.button("Spawn", _say.bind("Spawn")).with_icon("plus")
	row.button("Undo", _say.bind("Undo")).secondary().with_icon("undo")
	row.icon_button("star_outline", "An icon button always has a tip", _say.bind("Star"))
	row.icon_button("gear", "Settings", _say.bind("Gear")).secondary()

	ui.subheader("Special ones")
	row = ui.row()
	row.button("Delete everything", _say.bind("Deleted")).danger().with_icon("trash").confirm()
	row.button("Greyed out", _say.bind("Never happens")).enabled_when(func() -> bool: return false)
	row.button("With a tip", _say.bind("Tip")).secondary().tip("This explains what the button does")

	ui.subheader("Filling the width")
	ui.button("This one is wide()", _say.bind("Wide")).secondary().wide()
	row = ui.columns([1, 1, 2])
	row.button("1", _say.bind("One")).secondary()
	row.button("1", _say.bind("One")).secondary()
	row.button("2", _say.bind("Two")).secondary()


func _build_grid(ui: MLib.Ui) -> void:
	var items := []
	var icons := MLib.Icons.get_names()
	for i in 400:
		var icon: String = icons[i % icons.size()]
		items.append({
			text = "%s %d" % [icon.capitalize(), i + 1],
			icon = MLib.Icons.get_icon(icon, 48),
			words = "even" if i % 2 else "odd",
			value = i + 1,
		})
	ui.grid(items, func(number: int) -> void: _say("Item %d" % number)).placeholder("Search 400 items, like \"car odd\"")


func _build_windows(ui: MLib.Ui) -> void:
	ui.header("Messages")
	var row := ui.row()
	row.button("Info", func() -> void: MLib.notify("Did you know?", "Messages go away by themselves.")).secondary()
	row.button("Success", func() -> void: MLib.notify_success("Vehicle spawned")).secondary()
	row.button("Warning", func() -> void: MLib.notify_warning("Low fuel", "There are 2 litres left.")).secondary()
	row.button("Error", func() -> void: MLib.notify_error("Could not spawn that", "Longer messages use more lines, and stay on the screen for longer.")).secondary()

	ui.header("Questions")
	ui.button("Ask something", func() -> void:
		MLib.ask("Delete all vehicles?", "This can't be undone.", "Delete", _say.bind("You said yes"))).secondary()

	ui.header("More windows")
	ui.button("Open a small window", func() -> void: small_window.toggle()).secondary()
	ui.toggle("Show a HUD panel", self, "show_hud")


func _build_small_window(ui: MLib.Ui) -> void:
	ui.paragraph("This one has no pages, so there is no sidebar. It slides in from the right.")
	ui.toggle("Show a HUD panel", self, "show_hud")
	ui.hint("The same switch is in the other window, and they always match.")


func _build_hud(ui: MLib.Ui) -> void:
	ui.label("HUD panel")
	ui.info("FPS", Engine.get_frames_per_second)
	ui.hint("Can't be clicked")


func _say(what: String) -> void:
	MLib.notify("Clicked", what)
