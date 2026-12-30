extends RefCounted

const MLib := preload("res://mods-unpacked/OfficiallyM-MLib/mlib.gd")


func build(ui: MLib.Ui) -> void:
	ui.header("Header")
	ui.subheader("Subheader")
	ui.label("Label")
	ui.paragraph("A paragraph continues on the next line when it gets too long for the window. Make the window narrower to see that happen, by dragging its bottom right corner.")
	ui.hint("A hint is small and grey, to explain a setting without getting in the way.")
	ui.info("Info has a name", "and a value")
	ui.divider()

	ui.subheader("Badges")
	var row := ui.row()
	row.badge("Default")
	row.badge("Good", MLib.Style.GOOD)
	row.badge("Warning", MLib.Style.WARNING)
	row.badge("Bad", MLib.Style.BAD)
	row.badge("Info", MLib.Style.INFO)

	ui.subheader("Icons")
	ui.hint("Mods can add their own with MLib.add_icon().")
	var icons := HFlowContainer.new()
	ui.add(icons)
	for name: String in MLib.Icons.get_names():
		var picture := TextureRect.new()
		picture.texture = MLib.Icons.get_icon(name, 24)
		picture.set_meta(&"mlib_tip", name)
		icons.add_child(picture)
