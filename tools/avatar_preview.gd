extends SceneTree
func _initialize():run.call_deferred()
func run():
	var layer=CanvasLayer.new()
	layer.set_script(load("res://world/avatar/preview.gd"))
	root.add_child(layer)
	layer.open()
	var rig=layer.model.rig
	for idx in 9:
		var options=[17,17,5,3,7,8,17,17,12][idx]
		for step in options:
			layer.cycle(idx,1)
			assert(rig==layer.model.rig and rig.get_bone_count()==22)
			for node in rig.get_children():
				if node.visible:assert(node.skin!=null and node.mesh!=null)
	layer.model.perna=-1
	layer.model.sapato=-1
	layer.model.aplicar()
	print("Controles conferidos")
	for i in 2:
		for f in 8:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/world_design/vistas/ari%d.png"%i)
		for k in [KEY_C,KEY_R,KEY_T,KEY_H,KEY_H,KEY_H,KEY_Z]:
			var e=InputEventKey.new()
			e.pressed=true
			e.keycode=k
			layer._input(e)
	quit()
