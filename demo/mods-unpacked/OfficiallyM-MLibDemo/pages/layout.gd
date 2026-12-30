extends RefCounted

const MLib := preload("res://mods-unpacked/OfficiallyM-MLib/mlib.gd")

var speed := 50


func build(ui: MLib.Ui) -> void:
	ui.header("Rows and columns")
	var row := ui.row()
	row.label("A row")
	row.badge("puts things")
	row.button("next to each other", Callable()).secondary()
	row.push()
	row.label("and push() moves the rest to the right")
	var columns := ui.columns([1, 2])
	columns.button("A third", Callable()).secondary()
	columns.button("Two thirds", Callable()).secondary()

	ui.header("Panels")
	columns = ui.columns([1, 1])
	var left: MLib.Ui = columns.panel("On the left")
	left.hint("In a narrow place, names go above their controls.")
	left.slider("Speed", self, "speed", 0, 100)
	var right: MLib.Ui = columns.panel("On the right")
	right.hint("Both sliders change the same value.")
	right.slider("Speed", self, "speed", 0, 100)

	ui.header("Folds")
	var fold := ui.fold("Click to open this one")
	fold.paragraph("This is good for settings that most players don't need.")
	fold.slider("Speed", self, "speed", 0, 100)
	ui.fold("This one starts open", true).paragraph("Because it was told to.")

	ui.header("Tabs")
	ui.tabs({
		"Engine": func(tab: MLib.Ui) -> void:
			tab.paragraph("Tabs are only built when they are opened."),
		"Gearbox": func(tab: MLib.Ui) -> void:
			tab.slider("Speed", self, "speed", 0, 100),
		"Wheels": func(tab: MLib.Ui) -> void:
			tab.paragraph("Each tab can have anything in it."),
	})
