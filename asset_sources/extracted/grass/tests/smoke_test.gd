extends SceneTree
## Grass & Wind Kit - smoke test. Loads every shader, material preset, mesh, texture and scene in the project,
## instantiates the scenes and lets them run, and checks the wind, pusher and scatter APIs.
## godot --path <project> -s res://tests/smoke_test.gd          (add --headless to skip GPU shader compilation)
## Exit code 0 and "SMOKE TEST PASSED" = pass.

var fails: Array[String] = []
var checks := 0


func ok(cond: bool, what: String) -> void:
	checks += 1
	if not cond:
		fails.append(what)
		printerr("FAIL: ", what)


func _initialize() -> void:
	_run()


func _files(dir: String, ext: String) -> PackedStringArray:
	var out := PackedStringArray()
	if not DirAccess.dir_exists_absolute(dir):
		return out
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ext):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_files(dir.path_join(d), ext))
	return out


## Global shader parameters can only be read back in the editor, so the test checks the autoload's state instead.
func _global(_n: String):
	return null


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	await process_frame
	var base := "res://addons/grass_wind_kit"
	print("renderer: ", RenderingServer.get_current_rendering_method())
	var wind := root.get_node_or_null("GrassWind")
	ok(wind != null, "GrassWind autoload present")
	for g in ["gw_wind", "gw_wind_time", "gw_push_0", "gw_push_3", "gw_push2d_0"]:
		ok(ProjectSettings.has_setting("shader_globals/" + g), "shader global " + g)
	var shaders := _files(base + "/shaders", ".gdshader")
	for p in shaders:
		var sh: Shader = load(p)
		ok(sh != null and sh.code.length() > 100, "shader loads " + p)
	var presets := _files(base + "/presets", ".tres")
	var holder := Node3D.new()
	root.add_child(holder)
	var cam := Camera3D.new()
	holder.add_child(cam)
	cam.position = Vector3(0, 1.5, 4)
	var mesh_files := _files(base + "/meshes", ".res")
	var meshes := {}
	for p in mesh_files:
		var r = load(p)
		ok(r != null, "mesh loads " + p)
		meshes[p.get_file().get_basename()] = r
	# draw every preset on a fitting mesh so the GPU compiles it
	var x := -6.0
	for p in presets:
		var m: Material = load(p)
		ok(m != null, "preset loads " + p)
		if m is ShaderMaterial and (m as ShaderMaterial).shader.get_mode() == Shader.MODE_SPATIAL:
			var mi := MeshInstance3D.new()
			var f := p.get_file()
			var mk := "grass_clump_medium"
			if f.begins_with("flower"):
				mk = "flower_daisy"
			elif f.begins_with("bush"):
				mk = "bush_round"
			elif f.begins_with("ground"):
				mk = "terrain_hills"
			mi.mesh = meshes.get(mk)
			mi.material_override = m
			mi.position = Vector3(x, 0, -2)
			x += 0.6
			holder.add_child(mi)
	for p in _files(base + "/textures", ".png"):
		ok(load(p) is Texture2D, "texture loads " + p)
	await _frames(5)
	holder.queue_free()
	# wind API
	if wind:
		wind.direction_degrees = 90.0
		wind.strength = 1.3
		await _frames(2)
		var d: Vector2 = wind.get_direction()
		ok(absf(d.y - 1.0) < 0.01 and absf(wind.strength - 1.3) < 0.01, "wind direction/strength " + str(d))
		var g: float = wind.gust_at(Vector2(3, 4))
		ok(g >= 0.0 and g <= 1.0, "gust_at in 0..1")
		wind.blend_to(10.0, 0.5, 0.6, 0.1)
		await _frames(12)
	# every scene: instantiate, run, check
	var scenes := _files("res://addons/grass_wind_kit/scenes", ".tscn")
	scenes.append_array(_files("res://demo", ".tscn"))
	for p in scenes:
		var ps: PackedScene = load(p)
		ok(ps != null, "scene loads " + p)
		if ps == null:
			continue
		var inst := ps.instantiate()
		root.add_child(inst)
		await _frames(6)
		var total := 0
		for mm in inst.find_children("*", "MultiMeshInstance3D", true, false):
			total += (mm as MultiMeshInstance3D).multimesh.instance_count if (mm as MultiMeshInstance3D).multimesh else 0
		var sprites := inst.find_children("*", "Sprite2D", true, false).size()
		print("  scene ", p.get_file(), ": ", total, " instances, ", sprites, " sprites")
		if p.contains("biome") or p.contains("patch") or p.contains("minimal"):
			ok(total > 500, "scene has grass instances " + p)
		if p.contains("meadow_2d"):
			ok(sprites > 20, "2D scene has sprites")
			inst.set_palette("autumn")
			inst.set_palette("snow")
			var p2 = _global("gw_push2d_0")
			ok(wind.pusher_count() >= 1 and (p2 == null or p2.z > 0.0), "2D pusher registered " + str(p2))
		if p.contains("biome") or p.contains("minimal"):
			var p3 = _global("gw_push_0")
			ok(wind.pusher_count() >= 1 and (p3 == null or p3.w > 0.0), "3D pusher registered " + str(p3))
		inst.queue_free()
		await _frames(2)
	# scatter API: flat area, target surface, clip, paint, erase, pick
	var gs_path := base + "/scatter/grass_scatter.gd"
	var GS: Script = load(gs_path) if ResourceLoader.exists(gs_path) else null
	if GS:
		var host := Node3D.new()
		root.add_child(host)
		var ground := MeshInstance3D.new()
		ground.name = "Ground"
		ground.mesh = meshes.get("terrain_hills")
		host.add_child(ground)
		var s: MultiMeshInstance3D = GS.new()
		s.source_mesh = meshes.get("grass_clump_short")
		s.density = 2.0
		s.area_size = Vector2(10, 10)
		host.add_child(s)
		await _frames(2)
		ok(s.instance_count() > 120 and s.instance_count() <= 200, "flat scatter count %d" % s.instance_count())
		s.target = NodePath("../Ground")
		s.invalidate_surface()
		s.scatter()
		var on_terrain: int = s.instance_count()
		ok(on_terrain > 1500, "scatter on terrain %d" % on_terrain)
		s.clip_to_area = true
		s.scatter()
		ok(s.instance_count() < on_terrain / 4 and s.instance_count() > 100, "clip_to_area %d" % s.instance_count())
		var hit: Dictionary = s.surface_at(1.0, 2.0)
		ok(not hit.is_empty() and absf(hit.position.y) < 5.0, "surface_at " + str(hit))
		var pk: Dictionary = s.pick(Vector3(0, 20, 0), Vector3(0.1, -1, 0.05))
		ok(not pk.is_empty(), "pick ray hits terrain " + str(pk))
		var before: int = s.instance_count()
		var added: int = s.paint(Vector3(3, 0, 3), 1.5, 30)
		ok(added > 20 and s.instance_count() == before + added, "paint added %d" % added)
		var removed: int = s.erase(Vector3(3, 0, 3), 1.6)
		ok(removed >= added, "erase removed %d" % removed)
		ok(s.mode == 1, "paint switches to BAKED")
		s.clear()
		ok(s.instance_count() == 0, "clear")
		host.queue_free()
		await _frames(2)
	# showcase actions
	var showcase_path := "res://demo/showcase.tscn"
	if ResourceLoader.exists(showcase_path):
		var sc: Node = load(showcase_path).instantiate()
		root.add_child(sc)
		await _frames(5)
		for i in 5:
			sc.load_biome(i)
			await _frames(4)
		sc._spawn_critters(true)
		await _frames(4)
		ok(sc.critters.size() == 3, "critters spawned")
		sc._on_density(0.5)
		sc.load_2d()
		await _frames(4)
		sc._palette_2d(2)
		sc.load_gallery()
		await _frames(3)
		sc._on_variant(4)
		await _frames(3)
		sc.load_biome(1)
		await _frames(4)
		sc.queue_free()
		await _frames(2)
	if fails.is_empty():
		print("SMOKE TEST PASSED: %d checks, %d shaders, %d presets, %d meshes, %d scenes" % [checks, shaders.size(), presets.size(), mesh_files.size(), scenes.size()])
		quit(0)
	else:
		print("SMOKE TEST FAILED: %d of %d checks" % [fails.size(), checks])
		quit(1)
