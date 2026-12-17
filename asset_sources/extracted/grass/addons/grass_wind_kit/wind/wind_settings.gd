@icon("res://addons/grass_wind_kit/icons/pusher.svg")
class_name WindSettings
extends Node
## Grass & Wind Kit - put one in a level to set the wind for that level when it loads.
## Values go to the GrassWind autoload (blended over blend_seconds, 0 = instant).

@export_range(-360.0, 360.0) var direction_degrees := 33.0
@export_range(0.0, 2.0) var strength := 0.6
@export_range(0.0, 2.0) var gust_strength := 0.8
@export_range(0.0, 30.0) var gust_speed := 3.0
@export_range(0.5, 60.0) var gust_size := 9.0
@export_range(0.0, 4.0) var sway_speed := 1.0
@export_range(0.0, 10.0) var blend_seconds := 0.0


func _ready() -> void:
	apply()


func apply() -> void:
	var w := get_node_or_null("/root/GrassWind")
	if w == null:
		return
	w.gust_speed = gust_speed
	w.gust_size = gust_size
	w.sway_speed = sway_speed
	if blend_seconds > 0.0:
		w.blend_to(direction_degrees, strength, gust_strength, blend_seconds)
	else:
		w.direction_degrees = direction_degrees
		w.strength = strength
		w.gust_strength = gust_strength
