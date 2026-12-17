extends Node
## Grass & Wind Kit - global wind (autoload "GrassWind").
## Drives the global shader parameters used by every shader of the kit:
## wind direction, strength, gusts that travel across the field, and the pushers (player, NPCs).
##   GrassWind.direction_degrees = 45.0
##   GrassWind.strength = 1.2
##   GrassWind.blend_to(90.0, 0.4, 0.3, 2.0)   # direction, strength, gust strength, seconds

const PARAMS := {
	"gw_wind": Vector4(0.83, 0.55, 0.6, 0.8),
	"gw_wind_time": Vector4(0.0, 0.0, 9.0, 0.0),
	"gw_push_0": Vector4.ZERO, "gw_push_1": Vector4.ZERO, "gw_push_2": Vector4.ZERO, "gw_push_3": Vector4.ZERO,
	"gw_push2d_0": Vector4.ZERO, "gw_push2d_1": Vector4.ZERO,
}
const MAX_PUSHERS_3D := 4
const MAX_PUSHERS_2D := 2

## Wind direction on the XZ plane in degrees (0 = towards +X, 90 = towards +Z).
@export_range(-360.0, 360.0) var direction_degrees := 33.0
## 0 = calm, 1 = breezy, 2 = storm.
@export_range(0.0, 2.0) var strength := 0.6
## How much the travelling gusts add on top of the steady lean.
@export_range(0.0, 2.0) var gust_strength := 0.8
## Gust travel speed in metres per second.
@export_range(0.0, 30.0) var gust_speed := 3.0
## Size of one gust in metres.
@export_range(0.5, 60.0) var gust_size := 9.0
## Speed of the idle sway.
@export_range(0.0, 4.0) var sway_speed := 1.0
## Write the parameters every frame (turn off to freeze the wind).
@export var running := true

var _clock := 0.0
var _scroll := 0.0
var _pushers_3d: Array[Node3D] = []
var _pushers_2d: Array[Node2D] = []
var _tween: Tween


func _enter_tree() -> void:
	ensure_parameters()


## Adds the kit's global shader parameters if the project does not have them yet
## (the plugin adds them to Project Settings; this keeps exported games working without it).
static func ensure_parameters() -> void:
	for n in PARAMS:
		if not ProjectSettings.has_setting("shader_globals/" + str(n)):
			RenderingServer.global_shader_parameter_add(n, RenderingServer.GLOBAL_VAR_TYPE_VEC4, PARAMS[n])


func _process(delta: float) -> void:
	if not running:
		return
	_clock += delta * sway_speed
	_scroll += delta * gust_speed
	push_to_shaders()


## Writes the current values to the shaders (called every frame while running).
func push_to_shaders() -> void:
	var d := get_direction()
	RenderingServer.global_shader_parameter_set("gw_wind", Vector4(d.x, d.y, strength, gust_strength))
	RenderingServer.global_shader_parameter_set("gw_wind_time", Vector4(_clock, _scroll, gust_size, 1.0))
	var i := 0
	for p in _pushers_3d.duplicate():
		if not is_instance_valid(p):
			_pushers_3d.erase(p)
			continue
		if i >= MAX_PUSHERS_3D or not p.is_visible_in_tree():
			continue
		var r: float = p.get("radius") if p.get("radius") != null else 0.8
		var pos: Vector3 = p.global_position
		RenderingServer.global_shader_parameter_set("gw_push_%d" % i, Vector4(pos.x, pos.y, pos.z, r))
		i += 1
	for k in range(i, MAX_PUSHERS_3D):
		RenderingServer.global_shader_parameter_set("gw_push_%d" % k, Vector4.ZERO)
	i = 0
	for p in _pushers_2d.duplicate():
		if not is_instance_valid(p):
			_pushers_2d.erase(p)
			continue
		if i >= MAX_PUSHERS_2D or not p.is_visible_in_tree():
			continue
		var r2: float = p.get("radius") if p.get("radius") != null else 40.0
		var s2: float = p.get("strength") if p.get("strength") != null else 1.0
		var pos2: Vector2 = p.global_position
		RenderingServer.global_shader_parameter_set("gw_push2d_%d" % i, Vector4(pos2.x, pos2.y, r2, s2))
		i += 1
	for k in range(i, MAX_PUSHERS_2D):
		RenderingServer.global_shader_parameter_set("gw_push2d_%d" % k, Vector4.ZERO)


## Unit wind direction on the XZ plane (x, z).
func get_direction() -> Vector2:
	var a := deg_to_rad(direction_degrees)
	return Vector2(cos(a), sin(a))


## Smoothly change the wind over `seconds`.
func blend_to(new_direction_degrees: float, new_strength: float, new_gust_strength: float = -1.0, seconds: float = 2.0) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(self, "direction_degrees", new_direction_degrees, seconds)
	_tween.tween_property(self, "strength", new_strength, seconds)
	if new_gust_strength >= 0.0:
		_tween.tween_property(self, "gust_strength", new_gust_strength, seconds)


## Wind gust value 0..1 at a world position (same formula as the shaders), for gameplay or particles.
func gust_at(world_xz: Vector2) -> float:
	var d := get_direction()
	var p := (world_xz - d * _scroll) / maxf(gust_size, 0.5)
	var g := _noise(p) * 0.65 + _noise(p * 2.31 + Vector2(7.1, 3.7)) * 0.35
	return smoothstep(0.32, 0.82, g)


func register_pusher_3d(n: Node3D) -> void:
	if not _pushers_3d.has(n):
		_pushers_3d.append(n)


func unregister_pusher_3d(n: Node3D) -> void:
	_pushers_3d.erase(n)


func register_pusher_2d(n: Node2D) -> void:
	if not _pushers_2d.has(n):
		_pushers_2d.append(n)


func unregister_pusher_2d(n: Node2D) -> void:
	_pushers_2d.erase(n)


func pusher_count() -> int:
	return _pushers_3d.size() + _pushers_2d.size()


# _hash: GDScript port of gw_hash, adapted from "Hash without Sine" by David Hoskins (MIT, 2014), see LICENSE.txt.
static func _hash(p: Vector2) -> float:
	var q := Vector2(fposmod(p.x * 0.1031, 1.0), fposmod(p.y * 0.1030, 1.0))
	var dd := q.dot(Vector2(q.y, q.x) + Vector2(33.33, 33.33))
	q += Vector2(dd, dd)
	return fposmod((q.x + q.y) * q.x, 1.0)


static func _noise(p: Vector2) -> float:
	var i := p.floor()
	var f := p - i
	var u := f * f * (Vector2(3, 3) - 2.0 * f)
	var a := _hash(i)
	var b := _hash(i + Vector2(1, 0))
	var c := _hash(i + Vector2(0, 1))
	var e := _hash(i + Vector2(1, 1))
	return lerpf(lerpf(a, b, u.x), lerpf(c, e, u.x), u.y)
