extends RefCounted

const MLib := preload("res://mods-unpacked/OfficiallyM-MLib/mlib.gd")

var spawned: Array[String] = ["Car 1", "Car 2"]

var _made := 2


func build(ui: MLib.Ui) -> void:
	ui.header("Live updates")
	ui.paragraph("Text that is given as a function stays up to date. So do sliders and everything else with a value, even if the game is what changes it.")
	ui.info("FPS", Engine.get_frames_per_second)
	ui.info("Seconds since the game started", func() -> int: return Time.get_ticks_msec() / 1000)
	ui.progress("Loading forever", func() -> float: return fmod(Time.get_ticks_msec() / 5000.0, 1.0))
	ui.progress("Fuel", func() -> float: return 0.35).with_color(MLib.Style.WARNING)

	ui.header("Lists that change")
	ui.hint("A section is built again when what it shows has changed.")
	ui.button("Spawn", _spawn).with_icon("plus")
	ui.section(_build_list).rebuild_when(func() -> Array: return spawned)


func _build_list(ui: MLib.Ui) -> void:
	if spawned.is_empty():
		ui.paragraph("Nothing has been spawned yet.")
	for name in spawned:
		var row := ui.panel().row()
		row.icon("car")
		row.label(name)
		row.push()
		row.button("Delete", func() -> void: spawned.erase(name)).secondary().with_icon("trash")


func _spawn() -> void:
	_made += 1
	spawned.append("Car %d" % _made)
