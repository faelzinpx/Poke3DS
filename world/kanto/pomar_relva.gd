extends RefCounted

# Two templates, each rotated in quarter turns, preserve the original
# integer lattice. A nearest octant is within 22.5 degrees of the view.
var nodes=[]
var full=[]
var compact=[]
var diagonal=[]
var last_sector=-2

func setup(world):
	for key in ["Pradaria","PradariaDistante"]:
		var node=world.get_node(key)
		nodes.append(node)
		full.append(node.multimesh)
		compact.append(make_patch(node.multimesh,Vector2.DOWN))
		diagonal.append(make_patch(node.multimesh,Vector2.ONE.normalized()))

func make_patch(original,forward):
	var side=roundi(sqrt(original.instance_count))
	var period=280. if side==136 else 100.
	var radius=135. if side==136 else 49.
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.mesh=original.mesh
	var ids=PackedVector2Array()
	var half_side=floori(side*.5)
	for z in range(-half_side,side-half_side):
		for x in range(-half_side,side-half_side):
			var p=Vector2(x,z)*period/side
			var d=p.length()
			if d>radius+5.: continue
			# Allow for grid rounding, wind, random offset and the wrap seam.
			var wraps=maxf(absf(p.y),absf(p.x))>=period*.5-2.
			if not wraps and p.dot(forward)<.06*d-10.: continue
			ids.append(Vector2(x,z))
	mesh.instance_count=ids.size()
	for j in ids.size():
		mesh.set_instance_transform(j,Transform3D(Basis.IDENTITY,Vector3(ids[j].x,0,ids[j].y)))
	return mesh

func update(camera):
	var p=camera.global_position
	var sector=-1
	var look=-camera.global_basis.z
	if Vector2(p.x,p.z).distance_to(Vector2(-25.,464.))<95. and absf(look.y)<.38 and camera.fov<49. and camera.get_viewport().get_visible_rect().size.aspect()<1.80 and camera.keep_aspect==Camera3D.KEEP_HEIGHT:
		sector=posmod(roundi(atan2(look.x,look.z)*4./PI),8)
	if sector==last_sector: return
	last_sector=sector
	var axis=Vector2.ZERO if sector<0 else [Vector2.DOWN,Vector2.RIGHT,Vector2.UP,Vector2.LEFT][sector>>1]
	for j in nodes.size():
		nodes[j].multimesh=full[j] if sector<0 else (diagonal[j] if sector%2==1 else compact[j])
		nodes[j].material_override.set_shader_parameter("grid_axis",axis)
