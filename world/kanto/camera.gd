extends Camera3D
const VIEWS = [
	[Vector3(0,2480,2950),Vector3(0,0,-15)],
	[Vector3(21,39,774),Vector3(0,9,692)],
	[Vector3(400,620,70),Vector3(-40,190,-855)],
	[Vector3(-1000,135,580),Vector3(-1180,0,280)],
	[Vector3(1575,340,1355),Vector3(995,2,725)],
	[Vector3(-678,30,846),Vector3(-730,13,800)],
	[Vector3(555,158,570),Vector3(1090,55,-50)],
	[Vector3(-3.1,10.2,451),Vector3(-43,9.7,389)],
	[Vector3(470,9.2,719.5),Vector3(600,7,780)],
	[Vector3(534,12,769),Vector3(565,5,762)],
	[Vector3(-49,67,410),Vector3(140,28,239)],
	[Vector3(-1200,42,81),Vector3(-1460,52,-95)],
	[Vector3(16,19,296),Vector3(135,43,218)],
	[Vector3(224,57,365),Vector3(156,42,305)],
	[Vector3(144,37,369),Vector3(137,42,324)],
	[Vector3(-20,650,40),Vector3(-30,118,-935)],
	[Vector3(-188,605,-80),Vector3(-190,0,885)],
	[Vector3(285,117,-560),Vector3(-90,92,-1060)],
	[Vector3(190,85,-654),Vector3(-121,49,-775)],
	[Vector3(-50,765,-2680),Vector3(-25,24,-1570)],
	[Vector3(-32,77,-1870),Vector3(-190,37,-1560)],
	[Vector3(-5,16,463),Vector3(-35,19,440)],
	[Vector3(-.4,10,551),Vector3(0,12,531)],
	[Vector3(-44,22,1168),Vector3(-6,23,1205)],
	[Vector3(-133,14,-1742),Vector3(-155,9,-1780)],
	[Vector3(148,58,295),Vector3(152,62,262)],
	[Vector3(-23,10,472),Vector3(-29,9,466)],
	[Vector3(-1,11,561),Vector3(-15,10,557)],
	[Vector3(4.5,12.2,701),Vector3(0,12.35,680)],
	[Vector3(0,10.25,685.1),Vector3(0,9.83,677.6)],
	[Vector3(4.24,10.15,679.8),Vector3(-3.2,9.57,683.9)],
	[Vector3(0,12.16,684.5),Vector3(0,8.2,681)],
	[Vector3(1.1,10.05,679.32),Vector3(-6.43,9.19,682.04)],
	[Vector3(2.04,10.27,682.15),Vector3(5.69,9.88,676.1)],
	[Vector3(12,14.6,727),Vector3(0,11.7,706)],
	[Vector3(9,24,577),Vector3(31,8,565)],
	[Vector3(3,11,548),Vector3(0,12.2,532)],
	[Vector3(-13,19,695),Vector3(0,10,710)],
	[Vector3(10.7,14.3,720.7),Vector3(26,12.85,736)],
	[Vector3(-14,11.15,699),Vector3(-29,11,688)],
	[Vector3(27,68,777),Vector3(0,8,710)],
	[Vector3(21.5,10.31,731.5),Vector3(26,9.86,736)],
	[Vector3(14,11,698),Vector3(31,11.5,689)],
	[Vector3(534,10,769),Vector3(565,8,762)],
	[Vector3(1575,188,1355),Vector3(995,42,725)],
	[Vector3(-5,16,463),Vector3(-35,19,440)],
	[Vector3(3,16,1295),Vector3(-6,16,1205)],
	[Vector3(-98,1160,-2660),Vector3(-98,0,-1870)],
	[Vector3(0,2920,-3440),Vector3(0,0,-1900)],
	[Vector3(-698,135,-2280),Vector3(-625,37,-1940)]

]
var capture = OS.get_cmdline_user_args().has("capture")

func _ready():
	if OS.get_cmdline_user_args().has("deserto"): visit(47)
	if OS.get_cmdline_user_args().has("perfil"):
		capture=true
		call_deferred("profile_views")
		return
	if OS.get_cmdline_user_args().has("pomar"): visit(26)
	if OS.get_cmdline_user_args().has("mar"): visit(43)
	if OS.get_cmdline_user_args().has("ilhas"): visit(44)
	if OS.get_cmdline_user_args().has("bairro"): visit(38)
	if OS.get_cmdline_user_args().has("rota"): visit(34)
	if OS.get_cmdline_user_args().has("recepcao"): visit(29)
	if OS.get_cmdline_user_args().has("centro"): visit(28)
	if OS.get_cmdline_user_args().has("marcos"): visit(21)
	if OS.get_cmdline_user_args().has("dunas"): visit(19)
	if OS.get_cmdline_user_args().has("caldeira"): visit(15)
	if OS.get_cmdline_user_args().has("paredao"): visit(13)
	if OS.get_cmdline_user_args().has("serra"): visit(10)
	if OS.get_cmdline_user_args().has("trilha"):
		visit(7)
		for frame in 15: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/world_design/vistas/7.png")
		print("Trilha carregada")
	if capture:
		for i in range(47 if OS.get_cmdline_user_args().has("deserto") else 43 if OS.get_cmdline_user_args().has("mar") else 38 if OS.get_cmdline_user_args().has("bairro") else 34 if OS.get_cmdline_user_args().has("rota") else 28 if OS.get_cmdline_user_args().has("centro") else 21 if OS.get_cmdline_user_args().has("marcos") else 0,VIEWS.size()):
			visit(i)
			for frame in (35 if i>=28 else 6): await RenderingServer.frame_post_draw
			var start=Time.get_ticks_usec()
			for frame in 20: await RenderingServer.frame_post_draw
			var fps=20000000.0/(Time.get_ticks_usec()-start)
			get_viewport().get_texture().get_image().save_png("res://docs/world_design/vistas/%d.png"%i)
			print("VIEW ",i," fps ",fps," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		get_tree().quit()

func visit(i):
	fov=68 if i in [29,30,31,32,33] else 47
	look_at_from_position(VIEWS[i][0],VIEWS[i][1])

func _unhandled_input(event):
	if capture: return
	if event is InputEventKey and event.pressed and event.alt_pressed and event.keycode in [KEY_F1,KEY_F2,KEY_F3,KEY_F4,KEY_F5,KEY_F6,KEY_F7]:
		visit(43+event.keycode-KEY_F1)
		return
	if event is InputEventKey and event.pressed and event.alt_pressed and event.keycode==KEY_0:
		visit(41)
		return
	if event is InputEventKey and event.pressed and event.alt_pressed and event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9]:
		visit(32+event.keycode-KEY_1)
		return
	if event is InputEventKey and event.pressed and event.keycode==KEY_F12: visit(31)
	if event is InputEventKey and event.pressed and event.shift_pressed and event.keycode in [KEY_8,KEY_9,KEY_0]:
		visit(30 if event.keycode==KEY_0 else 28+event.keycode-KEY_8)
		return
	if event is InputEventKey and event.pressed and event.shift_pressed and event.keycode>=KEY_1 and event.keycode<=KEY_7:
		visit(21+event.keycode-KEY_1)
		return
	if event is InputEventKey and event.pressed and event.keycode>=KEY_1 and event.keycode<=KEY_9:
		visit(event.keycode-KEY_1)
	if event is InputEventKey and event.pressed and event.keycode in [KEY_F1,KEY_F2,KEY_F3,KEY_F4,KEY_F5,KEY_F6,KEY_F7,KEY_F8,KEY_F9,KEY_F10,KEY_F11]:
		visit(10+event.keycode-KEY_F1)
	if event is InputEventKey and event.pressed and event.keycode==KEY_0:
		visit(9)
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		rotation.y-=event.relative.x*.004
		rotation.x=clamp(rotation.x-event.relative.y*.004,-1.54,1.54)

func _process(delta):
	if capture: return
	var inside=absf(position.x)<8.2 and absf(position.z-680)<6.8 and position.y<13.1 and position.y>8
	fov=move_toward(fov,68. if inside else 47.,delta*55.)
	var motion=Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),0,float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
	var lift=float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q))
	position+=(basis*motion+Vector3.UP*lift).normalized()*delta*(195 if Input.is_key_pressed(KEY_SHIFT) else (3.8 if position.distance_to(Vector3(0,10,680))<17 else 13))


func profile_views():
	var args=OS.get_cmdline_user_args()
	var env=get_parent().get_node("Atmosfera").environment
	var sea=get_parent().get_node("Mar")
	var sky=env.sky
	var modes=["normal","sem_ceu","sem_agua","nenhum"] if args.has("isolar") else ["normal"]
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	for mode in modes:
		env.sky=null if mode in ["sem_ceu","nenhum"] else sky
		env.background_mode=Environment.BG_COLOR if env.sky==null else Environment.BG_SKY
		sea.visible=mode not in ["sem_agua","nenhum"]
		var views=[44,0,43] if mode=="normal" else [44,0]
		if args.has("geral"): views=range(VIEWS.size())
		if args.has("foco"): views=[26,25,13,22,34,7,29,43,44]
		if args.has("pomar"): views=[26]
		if args.has("extras"): views=[44,43,0,34,7,29,15,9]
		if args.has("nevoa"): views=[44,43,26,13,34,25,0,48]
		if args.has("repetir"): views=views+views+views
		for i in views:
			visit(i)
			for j in (23 if args.has("geral") else 40): await RenderingServer.frame_post_draw
			var start=Time.get_ticks_usec()
			var samples=36 if args.has("geral") else 60
			for j in samples: await RenderingServer.frame_post_draw
			print(snappedf(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()),.1)," gpu ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," ",mode," ",i," FPS ",snappedf(samples*1000000./(Time.get_ticks_usec()-start),.1)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			if mode=="normal":
				get_viewport().get_texture().get_image().save_png("res://docs/world_design/vistas/%d.png"%((1000 if args.has("serras") else 700 if args.has("original") else 800 if args.has("nevoa") else 900 if args.has("pomar") else 500 if args.has("base") else 600 if args.has("geral") or args.has("foco") else 100 if args.has("antes") else 400 if args.has("controle") else 300)+i))
	if args.has("movimento"): await profile_motion()
	get_tree().quit()

func profile_motion():
	for i in ([26] if OS.get_cmdline_user_args().has("pomar") else [43,44]):
		visit(i)
		for j in 50: await RenderingServer.frame_post_draw
		var times=PackedFloat64Array()
		var start=Time.get_ticks_usec()
		var previous=start
		for j in 240:
			var t=j/239.
			if i==26:
				look_at_from_position(Vector3(-16,10,476).lerp(Vector3(-34,10,469),t),VIEWS[i][1])
			elif i==43:
				look_at_from_position(VIEWS[i][0].lerp(Vector3(571,9,786),t),VIEWS[i][1].lerp(Vector3(607,7,799),t))
			else:
				look_at_from_position(VIEWS[i][0].lerp(Vector3(1260,108,1150),t),VIEWS[i][1].lerp(Vector3(785,21,803),t))
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			times.append((now-previous)/1000.)
			previous=now
		times.sort()
		print("Travessia ",i," FPS ",snappedf(240000000./(previous-start),.1)," p95 ms ",times[227]," max ms ",times[-1])
