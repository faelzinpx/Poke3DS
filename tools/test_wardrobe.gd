extends SceneTree
func _initialize():run.call_deferred()
func run():
	var a=load("res://world/avatar/avatar.tscn").instantiate()
	root.add_child(a)
	var sk=a.rig
	var total=0
	var maximum=0
	var minima=9999999
	var pieces={}
	for p in sk.get_children():
		assert(p.mesh and p.skin)
		pieces[p.name]=p.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
	for h in a.CABELOS.size():
		a.cabelo=h
		a.tinta=h%12
		a.face=h%5
		a.pose(h%2==1)
		for t in a.ROUPAS.size():
			a.roupa=t
			for l in a.ROUPAS.size():
				a.perna=l
				for b in a.ROUPAS.size():
					a.sapato=b
					a.aplicar()
					assert(a.rig==sk and sk.get_bone_count()==22)
					for key in ["Cabelo" if h==0 else "CabeloCurto" if h==1 else "Hair%02d"%(a.CUT_IDS[h]-2),"Jaqueta" if t==0 else "Top%02d"%(t-1),"Bermuda" if l==0 else "Leg%02d"%(l-1),"Botas" if b==0 else "Shoe%02d"%(b-1)]:
						assert(sk.get_node(key).visible)
					var tris=0
					for p in sk.get_children():
						if p.visible:tris+=pieces[p.name]
					maximum=maxi(maximum,tris)
					minima=mini(minima,tris)
					total+=1
		await process_frame
	print("Combinations ",total," triangles ",minima," to ",maximum)
	quit()
