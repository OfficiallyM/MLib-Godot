extends Node

const Hub := preload("res://mods-unpacked/OfficiallyM-MLib/ui/hub.gd")


func _init() -> void:
	# Made this early so that other mods can use the library from their own _init() or _ready().
	Hub.create()


func _ready() -> void:
	# Last under the root, so that it gets Escape before the game's menu does. The root is still busy adding nodes now.
	get_tree().root.add_child.call_deferred(Hub.instance)
