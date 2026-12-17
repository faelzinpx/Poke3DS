extends Node3D

var abertura=0.0

func _ready():
	install_lobby()
	for side in [-1,1]:
		display(Vector3(side*5.72,1.727,-4.782),Vector2(1.99,1.12)*.7,side*.15)
		display(Vector3(side*2.1804,1.421,-1.9234),Vector2(.89,.56)*.69,side*.24)
	for sign in get_children():
		if sign is OmniLight3D:
			sign.light_energy=2.36
			sign.light_color=Color("fff3e4")
			sign.position.y=3.55
			sign.omni_range=6.1
		if sign is Label3D:
			if sign.text=="RECEPÇÃO":
				sign.position=Vector3(0,4.47,-4.61)
				sign.pixel_size=.0069
				sign.outline_size=12
			if sign.text in ["OBSERVAÇÃO","CUIDADOS"]:
				sign.position=Vector3(sign.position.x,2.574,-4.777)
				sign.pixel_size=.0042
			if sign.text=="CENTRO POKÉMON":
				sign.pixel_size=.0058
				sign.position.y=4.29
			sign.outline_modulate=Color("132d47")
			sign.outline_size=10

	for visual in find_children("*","VisualInstance3D",true,false):
		visual.set_layer_mask_value(2,true)

var restricted_camera:Camera3D
var saved_far:float

func restore_view():
	if is_instance_valid(restricted_camera):
		restricted_camera.far=saved_far
	restricted_camera=null

func _exit_tree():
	restore_view()

func _process(delta):
	var cam=get_viewport().get_camera_3d()
	if restricted_camera!=cam: restore_view()
	if cam==null: return
	var p=to_local(cam.global_position)
	var abrir=absf(p.z-5.86)<4.2 and absf(p.x)<3.1 and p.y>-.6 and p.y<4.7
	if cam.has_meta("follow_target"):
		var actor=to_local(cam.get_meta("follow_target").global_position)
		abrir=abrir or (absf(actor.z-5.86)<3.25 and absf(actor.x)<2.6 and absf(actor.y)<2.)
	var inside=absf(p.x)<7.56 and p.z> -5.56 and p.z<5.48 and p.y>.15 and p.y<4.74
	# The opaque walls and closed sliding doors block the world. With the
	# doors open, retain the exterior if any of the portal can be seen.
	var blocked=inside
	if inside and (abrir or abertura>0.):
		blocked=false
		var portal=AABB(to_global(Vector3(-1.75,0.,5.65)),Vector3(3.5,4.35,.46))
		for plane in cam.get_frustum():
			if plane.distance_to(portal.get_center())>plane.normal.abs().dot(portal.size*.5)+.02:
				blocked=true
				break
	if blocked:
		if restricted_camera==null:
			restricted_camera=cam
			saved_far=cam.far
		cam.far=minf(saved_far,24.)
	elif not blocked and restricted_camera!=null: restore_view()
	var target=1. if abrir else 0.
	if abertura==target: return
	abertura=move_toward(abertura,target,delta*3.9)
	var offset=.81+1.65*smoothstep(0.,1.,abertura)
	$Esquerda.position.x=-offset
	$Direita.position.x=offset


func display(p:Vector3,dimensions:Vector2,offset:float):
	var panel=MeshInstance3D.new()
	var screen=QuadMesh.new()
	screen.size=dimensions
	panel.mesh=screen
	panel.position=p
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://world/kanto/monitor.gdshader")
	mat.set_shader_parameter("phase",offset)
	panel.material_override=mat
	panel.cast_shadow=0
	panel.visibility_range_end=36
	add_child(panel)



func furniture_box(x,y,z,w,h,d):
	var hit=CollisionShape3D.new()
	hit.shape=BoxShape3D.new()
	hit.shape.size=Vector3(w,h,d)
	hit.position=Vector3(x,y,z)
	$Recepcao.add_child(hit)

func install_lobby():
	var src=preload("res://world/kanto/SalaAri.glb").instantiate()
	var mesh=$Recepcao.find_children("*","MeshInstance3D",false,false)[0]
	mesh.mesh=src.find_children("*","MeshInstance3D",true,false)[0].mesh
	src.free()
	for hit in $Recepcao.find_children("*","CollisionShape3D",false,false):
		hit.free()
	furniture_box(0,.55,-2.02,5.34,.88,1.49)
	furniture_box(0,1.32,-2.04,4.97,.72,.75)
	furniture_box(0,2.42,-5.19,6.68,4.66,.83)
	for side in [-1,1]:
		furniture_box(side*5.72,.48,-3.65,1.75,.77,2.29)
		furniture_box(side*5.72,1.37,-4.99,1.79,2.52,.4)
		furniture_box(side*6.48,.4,2.15,.95,.61,2.76)
		furniture_box(side*6.86,.89,2.15,.24,.65,2.62)
	furniture_box(-4.91,.36,2.53,.7,.56,1.71)
	furniture_box(6.71,1.09,-.68,.93,1.97,1.05)
	furniture_box(-6.52,.64,-.75,.88,1.15,.88)
	# Exterior shell and a continuous floor instead of hundreds of beveled tiles.
	for hit in $Centro.find_children("*","CollisionShape3D",false,false):
		hit.free()
	furniture_box(0,-.13,0,16.2,.52,12.35)
	furniture_box(0,-.08,6.92,4.48,.34,2.14)
	furniture_box(0,2.45,-5.88,16,4.9,.32)
	furniture_box(0,4.52,5.86,3.2,.94,.4)
	furniture_box(0,4.51,6.58,6.4,.74,3.)
	furniture_box(0,5.85,0,17.2,2.1,13.3)
	furniture_box(0,7.8,0,14.,1.8,9.8)
	for s in [-1,1]:
		furniture_box(s*7.81,2.4,0,.69,4.8,11.93)
		furniture_box(s*4.8,2.4,5.86,6.44,4.8,.61)
		for x in [1.83,7.55]:furniture_box(s*x,2.4,6.,.66,4.8,.66)
		for x in [2.37,6.89]:furniture_box(s*x,.43,6.81,.8,.86,.8)
		for z in [-4.82,4.8]:furniture_box(s*6.92,.64,z,.94,1.2,.94)


