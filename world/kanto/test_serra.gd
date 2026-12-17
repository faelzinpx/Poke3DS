extends SceneTree

func _initialize():
	check.call_deferred()

func check():
	var scene=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(scene)
	await physics_frame
	await physics_frame
	var space=scene.get_world_3d().direct_space_state
	var routes=JSON.parse_string(FileAccess.get_file_as_string("res://world/kanto/subidas.json"))
	var hits={}
	var total=0
	for route in routes:
		for j in range(1,route.size()):
			var a=Vector3(route[j-1][0],0,route[j-1][1])
			var b=Vector3(route[j][0],0,route[j][1])
			var steps=ceili(a.distance_to(b))
			for k in steps+1:
				for side in [-1,0,1]:
					var p=a.lerp(b,float(k)/steps)+a.direction_to(b).cross(Vector3.UP)*side
					var result=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*500,p-Vector3.UP*20))
					total+=1
					if result.is_empty() or not str(result.collider.name).begins_with("Solo"):
						var key="vazio" if result.is_empty() else str(result.collider.get_path())
						hits[key]=hits.get(key,0)+1
	print("Amostras ",total," fora do terreno ",hits)
	quit()
