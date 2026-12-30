extends RefCounted

const MLib := preload("res://mods-unpacked/OfficiallyM-MLib/mlib.gd")

# Widgets change these by themselves. They could just as well be the properties of something in the game.
var god_mode := true
var walk_speed := 3.5
var condition := 0.8
var amount := 5
var mass := 1250.0
var plate := "TLD-123"
var notes := "Several lines\nof text"
var position := Vector3(12.5, 0, -340.25)
var offset := Vector2(1, 2)
# Works with dictionaries too.
var spawn_options := {fuel = 40}


func build(ui: MLib.Ui) -> void:
	ui.header("Values")
	ui.hint("The arrow puts a value back to normal. It only shows when there is something to put back.")
	ui.toggle("God mode", self, "god_mode").resets_to(true).tip("Every value can have a tip, like this one")
	ui.slider("Walk speed", self, "walk_speed", 1, 10).step(0.5).resets_to(3.5)
	ui.slider("Condition", self, "condition", 0, 1).percent().resets_to(1.0)
	ui.slider("Fuel, from a dictionary", spawn_options, "fuel", 0, 60).suffix("L").resets_to(40)
	ui.number("Amount", self, "amount").limits(1, 20).resets_to(5)
	ui.number("Mass", self, "mass").limits(0, 5000).step(50)
	ui.text_field("Number plate", self, "plate").placeholder("Random").max_length(7)
	ui.text_box("Notes", self, "notes")
	ui.vector("Position", self, "position").resets_to(Vector3.ZERO)
	ui.vector("Offset", self, "offset")

	ui.subheader("Depending on something else")
	ui.slider("Only with god mode on", self, "walk_speed", 1, 10).enabled_when(func() -> bool: return god_mode)
	ui.number("Hidden when the amount is over 10", self, "amount").visible_when(func() -> bool: return amount <= 10)
	ui.toggle("Tells you when it changes", self, "god_mode").on_change(func(on: bool) -> void:
		MLib.notify("God mode", "On" if on else "Off"))
