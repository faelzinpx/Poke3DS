extends CanvasLayer
var model
var bent=false
var panel
var cam
func _ready():
	if OS.get_cmdline_user_args().has("avatar"):open.call_deferred()

func open():
	panel=SubViewportContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.stretch=true
	var stage=SubViewport.new()
	stage.own_world_3d=true
	stage.msaa_3d=Viewport.MSAA_4X
	panel.add_child(stage)
	cam=Camera3D.new()
	stage.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=1.98
	cam.position=Vector3(-.33,.82,4)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("dce8ed")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color.WHITE
	env.ambient_light_energy=.57
	cam.environment=env
	var light=DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees=Vector3(-30,25,0)
	model=load("res://world/avatar/avatar.tscn").instantiate()
	stage.add_child(model)
	model.rotation.y=-.22
	build_menu()
	var strip=ColorRect.new()
	add_child(strip)
	strip.color=Color("eff5fa")
	strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	strip.offset_top=-52
	var label=Label.new()
	label.text="← →   Girar       Z   Zoom       T   Pose       J   Jaqueta       B   Calçados       P   Bolsos       V   Mapa"
	label.add_theme_color_override("font_color",Color("254257"))
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	label.position.y-=16
	print("Ari ",model.rig.get_bone_count()," ossos, ",model.rig.get_child_count()," modulos")

func _input(e):
	if not e is InputEventKey or not e.pressed or e.echo:return
	if e.keycode==KEY_V:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		if is_instance_valid(panel):
			for node in get_children():node.queue_free()
			panel=null
			bent=false
		else:open()
		return
	if not is_instance_valid(panel):return
	match e.keycode:
		KEY_H:cycle(8,1)
		KEY_C:cycle(1,1)
		KEY_R:cycle(0,1)
		KEY_F:cycle(2,1)
		KEY_O:cycle(4,1)
		KEY_K:cycle(5,1)
		KEY_J:model.jaqueta=not model.jaqueta
		KEY_B:model.botas=not model.botas
		KEY_P:model.bolsos=not model.bolsos
		KEY_T:
			bent=not bent
			model.pose(bent)
		KEY_Z:
			cam.size=.63 if is_equal_approx(cam.size,1.14) else (1.98 if cam.size<1 else 1.14)
			cam.position.y=1.39 if cam.size<1 else (.82 if cam.size>1.5 else 1.19)
			cam.position.x=-.167*cam.size
	model.aplicar()
	refresh()
	get_viewport().set_input_as_handled()

func _process(delta):
	if is_instance_valid(panel):
		model.rotate_y(delta*2*(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT))))

var controls=[]
var saved={"roupa":11,"cabelo":6}
const FIELDS=["roupa","cabelo","face","olhar","olhos","pele","perna","sapato","tinta"]
const TITLES=["Conjunto","Cabelo","Expressão","Formato dos olhos","Cor dos olhos","Pele","Parte de baixo","Calçados","Cor do cabelo"]
const COLORS=["Âmbar","Jade","Oceano","Violeta","Castanho","Carmim","Cinza"]
const SHAPES=["Clássico","Alongado","Redondo"]

func build_menu():
	controls.clear()
	for field in saved:model.set(field,saved[field])
	model.aplicar()
	var box=VBoxContainer.new()
	add_child(box)
	box.position=Vector2(26,18)
	box.scale=Vector2.ONE*minf(1.,(get_viewport().get_visible_rect().size.y-80.)/570.)
	box.add_theme_constant_override("separation",4)
	var title=Label.new()
	title.text="ARI    /    ATELIÊ"
	title.add_theme_font_size_override("font_size",24)
	title.add_theme_color_override("font_color",Color("213c50"))
	box.add_child(title)
	controls.resize(FIELDS.size())
	for i in [0,1,8,2,3,4,5,6,7]:
		var caption=Label.new()
		caption.text=TITLES[i].to_upper()
		caption.add_theme_color_override("font_color",Color("385268"))
		caption.add_theme_font_size_override("font_size",12)
		box.add_child(caption)
		var row=HBoxContainer.new()
		box.add_child(row)
		for step in [-1,0,1]:
			var button=Button.new()
			button.custom_minimum_size=Vector2(170 if not step else 36,32)
			button.focus_mode=Control.FOCUS_NONE
			button.text="‹" if step<0 else "›"
			var style=StyleBoxFlat.new()
			style.set_corner_radius_all(8)
			style.bg_color=Color("23435b") if step else Color("f7fafc")
			button.add_theme_stylebox_override("normal",style)
			if not step:
				button.add_theme_color_override("font_color",Color("233e54"))
				controls[i]=button
			button.pressed.connect(cycle.bind(i,step if step else 1))
			row.add_child(button)
	refresh()

func cycle(i,step):
	var field=FIELDS[i]
	var counts=[model.ROUPAS.size(),model.CABELOS.size(),5,3,7,8,model.ROUPAS.size(),model.ROUPAS.size(),model.TINTAS.size()]
	var old=model.get(field)
	if old<0:old=model.roupa
	model.set(field,posmod(old+step,counts[i]))
	if i==0:
		model.perna=-1
		model.sapato=-1
		model.jaqueta=true
		model.botas=true
	if i==7:model.botas=true
	model.aplicar()
	refresh()

func refresh():
	var names=[model.ROUPAS[model.roupa],model.CABELOS[model.cabelo],model.FACES[model.face],SHAPES[model.olhar],COLORS[model.olhos],"Tom %02d"%(model.pele+1),model.ROUPAS[model.roupa if model.perna<0 else model.perna],model.ROUPAS[model.roupa if model.sapato<0 else model.sapato] if model.botas else "Sem calçados",model.TINTAS[model.tinta]]
	for i in controls.size():
		controls[i].text=names[i]
		saved[FIELDS[i]]=model.get(FIELDS[i])
	for key in ["jaqueta","botas","bolsos"]:saved[key]=model.get(key)
	for i in [4,5,8]:
		var c=Color(model.HEX[model.tinta] if i==8 else model.PELES[model.pele] if i==5 else model.OLHOS[model.olhos])
		controls[i].get_theme_stylebox("normal").bg_color=c
		controls[i].add_theme_color_override("font_color",Color.WHITE if c.get_luminance()<.53 else Color("142638"))