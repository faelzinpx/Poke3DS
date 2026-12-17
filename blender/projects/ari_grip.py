import bpy, math
o=next(o for o in bpy.context.scene.objects if o.name.startswith("Corpo"))
keys=o.data.shape_keys.key_blocks
curl=keys.get("Grip") or o.shape_key_add(name="Grip",from_mix=False)
for i,v in enumerate(keys[0].data):
 x,y,z=v.co
 curl.data[i].co=v.co
 if abs(x)<.188 or z>.775:continue
 if y<-.046 and z>.742 and abs(x)<.218:
  curl.data[i].co.x+=math.copysign(.012*min(1,(.775-z)/.023),x)
  continue
 if z>=.757:continue
 d=.757-z
 r=.020
 angle=d/r
 offset=y+.031+.27*d
 curl.data[i].co.y=-.031-r+(r+offset)*math.cos(angle)
 curl.data[i].co.z=.757-(r+offset)*math.sin(angle)
bpy.ops.export_scene.gltf(filepath='C:/Poke3DS/blender/projects/AriPerfil.glb',use_active_scene=True,export_animations=False,export_format='GLB')
bpy.ops.wm.save_as_mainfile(filepath="C:/Poke3DS/blender/projects/AriCorrida.blend",copy=True,compress=True)
