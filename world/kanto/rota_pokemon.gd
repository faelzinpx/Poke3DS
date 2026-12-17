extends RefCounted

static func place(gen, parent, kind, pos, yaw=0.0):
	var src=load("res://world/kanto/"+kind+".glb").instantiate()
	var node=gen.attach(MeshInstance3D.new(),parent,kind)
	node.mesh=src.find_children("*","MeshInstance3D",true,false)[0].mesh
	src.free()
	node.position=pos
	node.rotation.y=yaw
	var body=gen.attach(StaticBody3D.new(),node,"Corpo")
	var shape=gen.attach(CollisionShape3D.new(),body,"Forma")
	if kind=="FonteTreinadores":
		var water=ShaderMaterial.new()
		water.shader=load("res://world/kanto/agua_fonte.gdshader")
		for i in node.mesh.get_surface_count():
			var mat=node.mesh.surface_get_material(i)
			if "21bdce" in mat.resource_name or "58deed" in mat.resource_name:
				node.set_surface_override_material(i,water)
		shape.shape=CylinderShape3D.new()
		shape.shape.radius=8.15
		shape.shape.height=1.2
		shape.position.y=.55
	else:
		shape.shape=node.mesh.create_trimesh_shape()

static func build(gen):
	var root=gen.attach(Node3D.new(),gen.world,"PracaTreinadores")
	var origin=Vector3(0,8,710)
	place(gen,root,"FonteTreinadores",origin)
	for i in 8:
		var a=(i+.5)*PI/4
		place(gen,root,"BancoTreinador",origin+Vector3(sin(a),0,cos(a))*17,a+PI)
	var center=gen.on_ground(Vector2(31,565))
	print("Quadra ",center)
	place(gen,root,"QuadraTreino",center,PI/2)
	for x in [-10,0,10]:
		for z in [-5,5]:
			var p=center+Vector3(x,0,z)
			gen.reserve(p,5.,false)
			gen.pads.append([Vector2(p.x,p.z),6.6])
	for x in [-6,0,6]:
		place(gen,root,"BancoTreinador",center+Vector3(x,0,-10.4))
