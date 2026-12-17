import bpy,math
from math import exp
src=bpy.data.scenes['Ari.012']
bpy.context.window.scene=src
bpy.ops.scene.new(type='FULL_COPY')
scene=bpy.context.scene
scene.name="Ari_Perfil"
def wave(h,c,w):return exp(-((h-c)/w)**2)
def smooth(a,b,x):
 t=max(0,min(1,(x-a)/(b-a)))
 return t*t*(3-2*t)
def form(p,arm,head):
 x,y,h=p
 s=1 if x>0 else -1
 core=1-arm-head
 leg=1-smooth(.69,.83,h)
 waist=wave(h,.975,.067)
 chest=wave(h,1.17,.105)
 seat=wave(h,.765,.079)
 calf=wave(h,.325,.083)
 thigh=wave(h,.64,.102)
 knee=wave(h,.474,.054)
 foot=1-smooth(.12,.23,h)
 axis=min(.11,.07+(.8-h)*.058)
 ax=min(.228,max(.14,.14+(1.21-h)*.22))
 dx=(x-s*axis*leg)*(.048+.103*chest+.073*seat-.037*waist+leg*(.035+.13*calf+.14*thigh-.055*knee))
 sleeve=.105+.075*wave(h,1.17,.085)+.09*wave(h,.94,.05)
 X=x+core*(dx+s*leg*.006*(1-foot))+arm*(s*.017+(x-s*ax)*sleeve)
 # Curve the back, narrow the lumbar region, move the knees ahead of the calves.
 depth=.119+.16*chest+.20*seat-.062*waist+leg*(.06+.105*calf+.145*thigh-.09*knee-.15*foot)
 Y=y*(1+core*depth+arm*sleeve)+core*(.019*seat-.008*waist+.005*chest+.006*calf-.005*knee+.004*thigh)
 Y+=arm*(.009*wave(h,1.026,.085)-.007*wave(h,.776,.077))-.014*smooth(1.215,1.34,h)
 return X,Y,h
for ob in scene.objects:
 if ob.type!='MESH':continue
 name=ob.name.split('.')[0]
 ob.hide_set(False)
 ob.hide_render=False
 m=ob.data
 groups=[g.name for g in ob.vertex_groups]
 for v in m.vertices:
  arm=sum(g.weight for g in v.groups if groups[g.group].startswith(('Arm.','Forearm.','Hand.')))
  head=sum(g.weight for g in v.groups if groups[g.group]=='Head')
  if m.shape_keys:
   for key in m.shape_keys.key_blocks:
    p=key.data[v.index]
    p.co=form(p.co,arm,head)
   v.co=m.shape_keys.key_blocks[0].data[v.index].co
  else:v.co=form(v.co,arm,head)
 m.update()
bpy.ops.export_scene.gltf(filepath='C:/Poke3DS/blender/projects/AriPerfil.glb',use_active_scene=True,export_animations=False,export_format='GLB')
for ob in scene.objects:
 if ob.type=='MESH' and not ob.name.split('.')[0] in ['Corpo','Olhar0','Iris','Rosto','Expressao0','Top10','Leg10','Shoe10','Hair10']:
  ob.hide_set(True)
  ob.hide_render=True
print(scene.name,len(scene.objects))
