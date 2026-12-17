extends RefCounted

static func build(city,world):
	var clinic=Node3D.new()
	city.add_child(clinic)
	clinic.name="CentroPokemon"
	clinic.owner=world
	clinic.position=Vector3(0,8,112)
	clinic.set_script(load("res://world/kanto/centro.gd"))
	for piece in ["Centro","Recepcao","Esquerda","Direita"]:
		var door=piece in ["Esquerda","Direita"]
		var src=load("res://world/kanto/"+("FolhaPorta" if door else piece)+".glb").instantiate()
		var part=AnimatableBody3D.new() if door else StaticBody3D.new()
		clinic.add_child(part)
		part.name=piece
		part.owner=world
		if door:
			part.sync_to_physics=false
			part.position=Vector3(-.81 if piece=="Esquerda" else .81,0,5.86)
		var visual=MeshInstance3D.new()
		visual.mesh=src.find_children("*","MeshInstance3D",true,false)[0].mesh
		src.free()
		part.add_child(visual)
		visual.owner=world
		var hit=CollisionShape3D.new()
		part.add_child(hit)
		hit.owner=world
		if door:
			hit.shape=BoxShape3D.new()
			hit.shape.size=Vector3(1.61,4,.21)
			hit.position.y=2.08
		else:
			hit.shape=visual.mesh.create_trimesh_shape()
	for x in [-4.4,0,4.4]:
		for z in [-2.49,2.49]:
			var light=OmniLight3D.new()
			clinic.add_child(light)
			light.owner=world
			light.position=Vector3(x,3.94,z)
			light.omni_range=6.45
			light.light_energy=3.15
			light.light_color=Color("fff1d2")
			light.distance_fade_enabled=true
			light.distance_fade_begin=40
	for info in [["CENTRO POKÉMON",Vector3(0,4.32,8.12),.006],["RECEPÇÃO",Vector3(0,1.49,-5.1),.006],["OBSERVAÇÃO",Vector3(-5.73,3.63,-5.3),.004],["CUIDADOS",Vector3(5.73,3.63,-5.3),.004]]:
		var sign=Label3D.new()
		clinic.add_child(sign)
		sign.owner=world
		sign.text=info[0]
		sign.position=info[1]
		sign.pixel_size=info[2]
		sign.font_size=48
		sign.outline_size=6
		sign.outline_modulate=Color("19344a")
		sign.visibility_range_end=72
