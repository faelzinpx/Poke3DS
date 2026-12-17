extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var scene=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(scene)
	var clinic=scene.get_node("Cidade/CentroPokemon")
	var cam=root.get_camera_3d()
	var space=scene.get_world_3d().direct_space_state
	for z in [693.,688.,681.,684.,692.]:
		cam.position=Vector3(0,9.75,z)
		for frame in 25: await physics_frame
		var hits=0
		for x in [-1.,-.3,.3,1.]:
			for y in [8.35,9.7,10.5]:
				var ray=PhysicsRayQueryParameters3D.create(Vector3(x,y,689),Vector3(x,y,680))
				if not space.intersect_ray(ray).is_empty():hits+=1
		print("Z ",z," abertura ",clinic.abertura," bloqueios ",hits)
	var total=0
	var blocked=0
	for side in [-1.,1.]:
		for level in [.34,1.05,1.86]:
			for offset in [-.36,0.,.36]:
				var points=[Vector3(0,level,4.1),Vector3(0,level,1.09+offset),Vector3(5.52*side,level,1.09+offset),Vector3(5.52*side,level,-1.12)]
				for j in range(1,points.size()):
					var ray=PhysicsRayQueryParameters3D.create(clinic.to_global(points[j-1]),clinic.to_global(points[j]))
					var hit=space.intersect_ray(ray)
					if not hit.is_empty():
						blocked+=1
						print(hit.position,hit.collider.name)
					total+=1
	print("Corredores ",total," bloqueios ",blocked)
	quit()
