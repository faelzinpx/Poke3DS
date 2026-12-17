extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var source=load("res://world/avatar/avatar.tscn").instantiate()
	var camera=Camera3D.new()
	root.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=1.08
	camera.position=Vector3(0,1.211,5)
	var sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees=Vector3(-32,25,0)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("d9e5ed")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color.WHITE
	env.ambient_light_energy=.65
	root.world_3d.environment=env
	root.add_child(source)
	var sk=source.find_children("*","Skeleton3D",true,false)[0]
	sk.get_node("CabeloCurto").hide()
	var n=OS.get_cmdline_user_args()[0]
	var ref=Image.load_from_file(OS.get_environment("TEMP")+"/codex-clipboard-e5b4c283-7d1a-4d78-9551-f34282c273f2.png")
	if ref==null:return
	ref.convert(Image.FORMAT_RGB8)
	ref.resize(590,758)
	var pair=Image.create(1180,758,false,Image.FORMAT_RGB8)
	pair.blit_rect(ref,Rect2i(0,0,590,758),Vector2i.ZERO)
	for angle in [0.,-.6]:
		source.rotation.y=angle
		for f in 8:await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.resize(590,758)
		pair.blit_rect(img,Rect2i(0,0,590,758),Vector2i(590,0))
		pair.save_png("res://docs/world_design/vistas/dupla"+n+("b" if angle else "")+".png")
	quit()
