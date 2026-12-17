@tool
extends EditorPlugin
## Grass & Wind Kit - editor plugin.
## On enable: adds the global shader parameters (Project Settings > Shader Globals) and the "GrassWind" autoload.
## With the full kit it also adds the paint brush for GrassScatter nodes (3D toolbar button "Paint").

const WIND := "res://addons/grass_wind_kit/wind/grass_wind.gd"
const BRUSH := "res://addons/grass_wind_kit/scatter/scatter_brush.gd"

var _brush: Object


func _enable_plugin() -> void:
	add_shader_globals()
	add_autoload_singleton("GrassWind", WIND)


func _disable_plugin() -> void:
	remove_autoload_singleton("GrassWind")


func _enter_tree() -> void:
	add_shader_globals()
	if FileAccess.file_exists(BRUSH):
		_brush = load(BRUSH).new(self)


func _exit_tree() -> void:
	if _brush:
		_brush.free_ui()
		_brush = null


## Adds any missing gw_* global shader parameters to the project settings and saves them.
static func add_shader_globals() -> void:
	var params: Dictionary = load(WIND).PARAMS
	var changed := false
	for n in params:
		var key: String = "shader_globals/" + str(n)
		if not ProjectSettings.has_setting(key):
			ProjectSettings.set_setting(key, {"type": "vec4", "value": params[n]})
			changed = true
			if Engine.is_editor_hint():
				RenderingServer.global_shader_parameter_add(n, RenderingServer.GLOBAL_VAR_TYPE_VEC4, params[n])
	if changed:
		ProjectSettings.save()


func _handles(object: Object) -> bool:
	return _brush != null and _brush.handles(object)


func _edit(object: Object) -> void:
	if _brush:
		_brush.edit(object)


func _make_visible(visible: bool) -> void:
	if _brush:
		_brush.set_visible(visible)


func _forward_3d_gui_input(camera: Camera3D, event: InputEvent) -> int:
	if _brush:
		return _brush.gui_input(camera, event)
	return AFTER_GUI_INPUT_PASS


func _forward_3d_draw_over_viewport(overlay: Control) -> void:
	if _brush:
		_brush.draw_over(overlay)
