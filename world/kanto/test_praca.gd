extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var scene=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(scene)
	for frame in 5: await physics_frame
	var plaza=scene.get_node("PracaTreinadores")
	var fountain=plaza.get_node("FonteTreinadores")
	var animated=0
	for i in fountain.mesh.get_surface_count():
		if fountain.get_surface_override_material(i) is ShaderMaterial: animated+=1
	var state=scene.get_world_3d().direct_space_state
	var blocked=0
	for i in 64:
		var a=TAU*i/64
		var p=Vector3(0,9,710)+Vector3(sin(a),0,cos(a))*11
		var q=Vector3(0,9,710)+Vector3(sin(a+.1),0,cos(a+.1))*11
		if not state.intersect_ray(PhysicsRayQueryParameters3D.create(p,q)).is_empty(): blocked+=1
	for z in range(559,572):
		var ray=PhysicsRayQueryParameters3D.create(Vector3(21,9,z),Vector3(41,9,z))
		if not state.intersect_ray(ray).is_empty(): blocked+=1
	print("Superficies animadas ",animated," objetos ",plaza.get_child_count()," bloqueios ",blocked)
	quit(0 if animated==2 and blocked==0 and plaza.get_child_count()==13 else 1)
