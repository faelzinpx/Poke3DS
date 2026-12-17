extends SceneTree

func _initialize():
	make.call_deferred()

func make():
	var viewport=SubViewport.new()
	viewport.size=Vector2i(256,256)
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var sky=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c5deff")
	env.ambient_light_energy=.53
	sky.environment=env
	viewport.add_child(sky)
	var sun=DirectionalLight3D.new()
	viewport.add_child(sun)
	sun.rotation_degrees=Vector3(-54,-36,0)
	sun.light_energy=1.1
	var camera=Camera3D.new()
	viewport.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	var species_list=["CommonTree_1","CommonTree_2","CommonTree_3","CommonTree_4","CommonTree_5","Pine_2","TwistedTree_2","DeadTree_3","Tree_Vale","Tree_Brisa","Tree_Serra"]
	if OS.get_cmdline_user_args().has("trees"):
		species_list=["Tree_Vale","Tree_Brisa","Tree_Serra"]
	if OS.get_cmdline_user_args().has("compare"):
		species_list=["CommonTree_2","Tree_Vale","CommonTree_3","Tree_Brisa","Pine_2","Tree_Serra","Fern_1","Folha_Leque","Plant_1","Folha_Roseta","Flower_3_Group","Flor_Aurora","Flower_4_Group","Flor_Sol"]
		viewport.transparent_bg=false
		env.background_color=Color("bfd7de")
	for species in species_list:
		var file="res://world/kanto/"+species+".glb"
		var custom=ResourceLoader.exists(file)
		if not custom: file="res://assets/vegetacao/nature/glTF/"+species+".gltf"
		if not ResourceLoader.exists(file): continue
		var tree=load(file).instantiate()
		viewport.add_child(tree)
		var mesh=tree.find_children("*","MeshInstance3D",true,false)[0]
		var bounds=mesh.global_transform*mesh.get_aabb()
		camera.size=bounds.get_longest_axis_size()*1.13
		if viewport.transparent_bg:
			var atlas=Image.create(768,256,false,Image.FORMAT_RGBA8)
			var angles=[Vector3.BACK,Vector3.RIGHT,Vector3.UP+Vector3.BACK*.001]
			for j in 3:
				camera.look_at_from_position(bounds.get_center()+angles[j]*36,bounds.get_center())
				for frame in 3: await RenderingServer.frame_post_draw
				atlas.blit_rect(viewport.get_texture().get_image(),Rect2i(0,0,256,256),Vector2i(j*256,0))
			atlas.fix_alpha_edges()
			atlas.save_png("res://world/kanto/"+species+"_views.png")
			tree.free()
			continue
		camera.look_at_from_position(bounds.get_center()+Vector3(0,8,36),bounds.get_center())
		for k in 4: await RenderingServer.frame_post_draw
		var folder="res://docs/world_design/vistas/" if not viewport.transparent_bg else "res://world/kanto/"
		viewport.get_texture().get_image().save_png(folder+species+".png")
		tree.free()
	quit()



