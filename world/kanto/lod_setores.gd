extends RefCounted

# Simplify a proxy whose relief also represents sea depth. Only the index
# buffers are used for rendering, so materials, seams and physics stay intact.
static func levels(arrays:Array,water:bool)->Dictionary:
	var proxy=arrays.duplicate()
	if water:
		var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var uv:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
		for i in points.size():
			points[i].y=clampf(uv[i].x,-1.,18.)
		proxy[Mesh.ARRAY_VERTEX]=points
	var importer=ImporterMesh.new()
	importer.add_surface(Mesh.PRIMITIVE_TRIANGLES,proxy)
	importer.generate_lods(60.,90.,[])
	var result={}
	if importer.get_surface_arrays(0)[Mesh.ARRAY_VERTEX].size()!=arrays[Mesh.ARRAY_VERTEX].size():
		return result
	var previous=0.
	for j in mini(5,importer.get_surface_lod_count(0)):
		var err=importer.get_surface_lod_size(0,j)
		var threshold=maxf([.18,.37,.69,1.23,2.35][j],err*(.76 if water else .52))
		threshold=maxf(threshold,previous*1.35)
		if threshold>6.: break
		result[threshold]=importer.get_surface_lod_indices(0,j)
		previous=threshold
	return result
