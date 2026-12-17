extends RefCounted
var lab:MeshInstance3D
var body:StaticBody3D

func install(city):
	lab=city.get_node("LaboratorioCampo_2")
	var source=preload("res://world/kanto/Instituto.glb").instantiate()
	lab.mesh=source.find_children("*","MeshInstance3D",true,false)[0].mesh
	source.free()
	lab.position+=lab.basis.z*1.38
	move_garden(city.get_parent())
	body=lab.get_node("Fachada")
	body.get_node("Volume").free()
	box(0,-.095,0,18,.26,12)
	box(0,4.2,-5.88,18,8.4,.24)
	box(0,5.88,5.88,3.6,3.26,.24)
	box(0,8.42,0,18,.36,12)
	box(0,3.56,6.42,6.65,.47,3.)
	box(-2.15,4.12,0,13.7,.23,12)
	box(8.15,4.12,0,1.7,.23,12)
	box(6,4.12,-4.45,2.6,.23,3.1)
	box(6,4.12,4.85,2.6,.23,2.3)
	var angle=atan2(4.2,6.6)
	var stairs=box(6,2.135-.09*cos(angle),.4-.09*sin(angle),2.6,.18,Vector2(4.2,6.6).length())
	stairs.rotation.x=angle
	box(6,1.97,-2.77,2.55,3.88,.2)
	for s in [-1,1]:
		box(8.86*s,4.22,0,.38,8.5,12)
		box(5.4*s,4.22,5.88,7.2,8.5,.48)
		box(2.22*s,1.72,7.25,.36,3.5,.36)
		box(6+s*1.26,4.73,.4,.115,1.,6.66)
		box(6+s*1.26,2.69,.4,.115,1.06,7.89).rotation.x=angle
		box(3.25*s,.65,6.72,.68,1.28,.68)
		box(3.35*s,.65,5.08,.68,1.28,.68)
	box(6,4.73,3.7,2.6,1.,.1)
	for floor_y in [.035,4.235]:
		box(-5.92,floor_y+1.3,-5.12,4.65,2.6,.69)
		box(0,floor_y+.45,-4.41,6.59,.9,1.26)
		for x in [-2.21,2.21]:box(x,floor_y+1.32,-4.48,1.18,.87,.19)
		for z in [3.94,-.28]:
			box(-6.12,floor_y+.45,z,3.36,.9,1.36)
			box(-6.82,floor_y+1.32,z-.16,1.16,.88,.16)
			box(-6.75,floor_y+.25,z+1.08,.56,.5,.56)
		for i in 3:
			var panel=MeshInstance3D.new()
			var quad=QuadMesh.new()
			quad.size=Vector2(2.22,1.45)
			panel.mesh=quad
			panel.position=Vector3((i-1)*2.46,floor_y+2.09,-5.42)
			var mat=ShaderMaterial.new()
			mat.shader=preload("res://world/kanto/monitor.gdshader")
			mat.set_shader_parameter("phase",i*.21)
			panel.material_override=mat
			panel.cast_shadow=0
			panel.visibility_range_end=30
			lab.add_child(panel)
		for x in [-4,4]:
			var light=OmniLight3D.new()
			light.position=Vector3(x,floor_y+3.27,0)
			light.light_color=Color("ffefd9")
			light.light_energy=1.55
			light.omni_range=6.15
			light.distance_fade_enabled=true
			light.distance_fade_begin=26.
			lab.add_child(light)
	box(0,.49,-.6,4.55,.91,1.65)
	box(0,1.18,-.6,3.48,.5,.64)
	box(0,4.72,0,3.59,.97,2.33)
	for x in [-2.65,2.65]:
		for z in [-.72,.72]:box(x,4.49,z,.6,.51,.6)
	label("LABORATÓRIO",Vector3(0,4.19,8.036),.0061)
	label("PESQUISA   ↑",Vector3(6.12,2.78,-5.46),.005)
	label("02    •    ARQUIVO",Vector3(6.12,6.94,-5.46),.0048)
	label("ATLAS DE CAMPO",Vector3(0,7.48,-5.49),.006)

func label(title,pos,size):
	var sign=Label3D.new()
	sign.text=title
	sign.font_size=48
	sign.pixel_size=size
	sign.position=pos
	sign.outline_modulate=Color("123954")
	sign.outline_size=9
	sign.visibility_range_end=62.
	lab.add_child(sign)

func box(x,y,z,w,h,d):
	var hit=CollisionShape3D.new()
	hit.position=Vector3(x,y,z)
	hit.shape=BoxShape3D.new()
	hit.shape.size=Vector3(w,h,d)
	body.add_child(hit)
	return hit


func move_garden(world):
	for node in world.find_children("*","MultiMeshInstance3D",true,false):
		if "Bush" not in node.name and "Tree" not in node.name:continue
		var mm=node.multimesh
		var local=lab.global_transform.affine_inverse()*node.global_transform
		for i in mm.instance_count:
			var transform=mm.get_instance_transform(i)
			var pt=local*transform.origin
			if absf(pt.x)>9.12 or absf(pt.z)>8.:continue
			if "Bush" in node.name:
				pt.z=7.12
			else:
				pt.z=-9.38
			transform.origin=local.affine_inverse()*pt
			mm.set_instance_transform(i,transform)


