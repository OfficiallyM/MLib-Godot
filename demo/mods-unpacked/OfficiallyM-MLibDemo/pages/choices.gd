extends RefCounted

const MLib := preload("res://mods-unpacked/OfficiallyM-MLib/mlib.gd")

enum Condition { PRISTINE, DULL, ROUGH, CRUSTY, RUSTY }

const FLUIDS := ["Water", "Petrol", "Diesel", "Oil", "Alcohol", "Beer", "Blood", "Coffee", "Milk", "Honey", "Paint", "Slime"]

var condition := Condition.ROUGH
var gear := 1
var fluid := "Diesel"
var top_speed := 120.0
var paint := Color("802699")
var glass := Color(0.2, 0.4, 0.6, 0.5)


func build(ui: MLib.Ui) -> void:
	ui.header("Choices")
	ui.choice("Gear", self, "gear", ["Reverse", "Neutral", "Drive"]).resets_to(1)
	ui.dropdown("Condition, from an enum", self, "condition", Condition).resets_to(Condition.PRISTINE)
	ui.dropdown("Fluid, with a long list", self, "fluid", FLUIDS)
	ui.dropdown("Top speed, with its own values", self, "top_speed", {"Slow": 60.0, "Normal": 120.0, "Fast": 240.0})
	ui.info("What the code sees", func() -> String: return "%d, %d, %s, %s" % [gear, condition, fluid, top_speed])

	ui.header("Colours")
	ui.color("Paint", self, "paint").resets_to(Color("802699"))
	ui.color("Glass, which can be see-through", self, "glass").with_alpha()
	ui.slider("Only the red part of the paint", self, "paint:r", 0, 1).percent()
