extends RefCounted

static func build(gen,city):
	var types=[-1,0,-1,-1,4,-1,2,1,5,-1,-1,-1,3,0,2,-1,5,4,1,3]
	for i in 20:
		var lab=i==2
		if not lab and types[i]<0: continue
		var angle=(2.5 if lab else float(i))*TAU/20
		var dir=Vector3(sin(angle),0,cos(angle))
		var side=Vector3(cos(angle),0,-sin(angle))
		var pos=Vector3(0,8,142)+dir*(37. if lab else 37.+.81*sin(i*2.7))
		var kind="LaboratorioCampo" if lab else "Moradia"+str(types[i])
		var src=load("res://world/kanto/"+kind+".glb").instantiate()
		var node=gen.attach(MeshInstance3D.new(),city,kind+"_"+str(i))
		node.mesh=src.find_children("*","MeshInstance3D",true,false)[0].mesh
		src.free()
		node.position=pos
		node.rotation.y=angle+PI
		var body=gen.attach(StaticBody3D.new(),node,"Fachada")
		var hit=gen.attach(CollisionShape3D.new(),body,"Volume")
		if lab:
			hit.shape=node.mesh.create_trimesh_shape()
		else:
			hit.shape=BoxShape3D.new()
			hit.shape.size=Vector3(node.mesh.get_aabb().size.x-.95,6,6.64)
			hit.position.y=3
		for s in [-1,1]:
			var edge=side*s*(8.2 if lab else 4.44)
			gen.scatter("Cidade","Bush_Common_Flowers",pos-dir*3.97+edge,.72)
			if s==1 or lab:
				gen.scatter("Cidade","CommonTree_2",pos+dir*6+edge,.91)
