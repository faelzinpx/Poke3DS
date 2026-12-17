extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var source=load("res://world/avatar/avatar.gd").new()
	var state=GLTFState.new()
	var doc=GLTFDocument.new()
	assert(doc.append_from_file("res://world/avatar/Ari.glb",state)==OK)
	source.add_child(doc.generate_scene(state))
	root.msaa_3d=Viewport.MSAA_4X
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
	var sheet=Image.create(1800,1800,false,Image.FORMAT_RGB8)
	for i in 18:
		source.cabelo=(i+6)%17
		source.roupa=(i+11)%17
		source.pose(true)
		source.pele=i%8
		source.olhos=i%7
		source.face=i%5
		source.olhar=i%3
		source.aplicar()
		source.rotation.y=-.48
		camera.size=1.85
		camera.position.y=.84
		for j in 3:await RenderingServer.frame_post_draw
		var pic=root.get_texture().get_image()
		pic.convert(Image.FORMAT_RGB8)
		pic=pic.get_region(Rect2i(106,0,378,758))
		pic.resize(300,600)
		sheet.blit_rect(pic,Rect2i(0,0,300,600),Vector2i(i%6*300,int(i/6)*600))
		camera.size=1.08
		camera.position.y=1.211
		for j in 3:await RenderingServer.frame_post_draw
		pic=root.get_texture().get_image()
		pic.convert(Image.FORMAT_RGB8)
		pair.blit_rect(pic,Rect2i(0,0,590,758),Vector2i(590,0))
		pair.save_png("res://docs/world_design/vistas/pose%d.png"%i)
	sheet.save_png("res://docs/world_design/vistas/flex.png")
	quit()

