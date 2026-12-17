extends Node

func _ready():
	preload("res://world/kanto/instituto.gd").new().install(get_parent().get_node("Cidade"))
	var plaza=get_parent().get_node("PracaTreinadores")
	preload("res://world/kanto/fonte.gd").install(plaza.get_node("FonteTreinadores"))
	var wood:ArrayMesh=null
	var collision:Shape3D
	for seat in plaza.get_children():
		if not seat.name.begins_with("BancoTreinador"):continue
		if not wood:
			wood=wooden_bench(seat.mesh)
			assert(wood.get_surface_count()==3)
			collision=wood.create_trimesh_shape()
		seat.mesh=wood
		seat.get_node("Corpo/Forma").shape=collision

func wooden_bench(src:Mesh)->ArrayMesh:
	# Keep the bevels on the original boards and discard all badge surfaces.
	var wood=ArrayMesh.new()
	var finishes={"16526a":"754332","f9b84b":"bc7845","a55e37":"a86039"}
	for i in src.get_surface_count():
		for key in finishes:
			if not key in src.surface_get_material(i).resource_name:continue
			var arrays=src.surface_get_arrays(i)
			var points=arrays[Mesh.ARRAY_VERTEX]
			for j in points.size():
				points[j]*=Vector3(.61,.79,.65)
			arrays[Mesh.ARRAY_VERTEX]=points
			wood.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			var material=StandardMaterial3D.new()
			material.albedo_color=Color(finishes[key])
			material.roughness=.87
			wood.surface_set_material(wood.get_surface_count()-1,material)
	return wood



