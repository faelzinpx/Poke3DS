@icon("res://addons/grass_wind_kit/icons/pusher.svg")
class_name WindPusher3D
extends Node3D
## Grass & Wind Kit - add as a child of your player / NPC / vehicle: grass, flowers and bushes bend away from it.
## Up to 4 pushers are active at the same time (the first 4 that are visible).

## Push radius in metres.
@export_range(0.1, 10.0) var radius := 0.9


func _enter_tree() -> void:
	var w := get_node_or_null("/root/GrassWind")
	if w:
		w.register_pusher_3d(self)


func _exit_tree() -> void:
	var w := get_node_or_null("/root/GrassWind")
	if w:
		w.unregister_pusher_3d(self)
