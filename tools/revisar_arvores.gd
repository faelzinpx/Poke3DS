extends SceneTree
func _initialize():
	call_deferred("review")
func review():
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=13
	cam.position=Vector3(0,8,30)
	cam.look_at(Vector3(0,5,0))
	var light=DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees=Vector3(-50,-30,0)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("badeef")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color.WHITE
	env.ambient_light_energy=.55
	root.world_3d.environment=env
	var trees=[]
	for kind in ["Florada","Pomar","Tree_Vale","Tree_Brisa","Tree_Serra"]:
		var pivot=Node3D.new()
		root.add_child(pivot)
		pivot.position.x=(trees.size()-2)*9
		trees.append(pivot)
		var scene=load("res://world/kanto/"+kind+".glb").instantiate()
		pivot.add_child(scene)
		var mesh=scene.find_children("*","MeshInstance3D",true,false)[0]
		if kind=="Pomar":
			pivot.add_child(load("res://world/kanto/Frutos.glb").instantiate())
			var trimmed=load("res://world/kanto/PomarCopa.glb").instantiate()
			var crown=trimmed.find_children("*","MeshInstance3D",true,false)[0].mesh
			for i in crown.get_surface_count(): crown.surface_set_material(i,mesh.mesh.surface_get_material(i))
			mesh.mesh=crown
			trimmed.free()
		if kind=="Florada":
			for i in mesh.mesh.get_surface_count():
				var mat=mesh.mesh.surface_get_material(i)
				if "Leaves" in mat.resource_name:
					var petal=ShaderMaterial.new()
					petal.shader=load("res://world/kanto/florada.gdshader")
					petal.set_shader_parameter("foliage",mat.albedo_texture)
					mesh.mesh.surface_set_material(i,petal)
	var sheet=Image.create(1200,960,false,Image.FORMAT_RGB8)
	for i in 3:
		for tree in trees: tree.rotation.y=i*TAU/3
		if i==2:cam.look_at_from_position(Vector3(0,24,23),Vector3(0,5,0))
		for frame in 6:await RenderingServer.frame_post_draw
		var pic=root.get_texture().get_image()
		pic.convert(Image.FORMAT_RGB8)
		pic.resize(1200,320)
		sheet.blit_rect(pic,Rect2i(0,0,1200,320),Vector2i(0,i*320))
	sheet.save_png("res://docs/world_design/vistas/arvores.png")
	quit()
