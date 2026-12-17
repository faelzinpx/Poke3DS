import bpy, math
from math import sin,cos,pi
bpy.context.window.scene=bpy.data.scenes.new("Fonte das Mares Final")
V=[];F=[];C=[]
def pt(a,r,z):
 V.append((r*cos(a),r*sin(a),z))
def grid(n,m,kind,col,profile=None):
 base=len(V)
 for i in range(n+1):
  for j in range(m+1):
   t=i/n;u=j/m
   if kind==0:pt(t*2*pi,*profile[j])
   elif kind==1:pt((idx+.012+t*.976)*pi/24,8.35-.26*u,.252+.018*sin(u*pi))
   elif kind==2:pt(angle+t*pi/16,7.29-u*6.1,.129)
   elif kind==3:pt(angle+.063*(2*t-1)*sin(pi*u),[6.91,5.65][idx%2]-u*[5.5,4.24][idx%2],.14)
   elif kind==4:pt(angle+.185*(2*t-1)*(.66+.34*sin(pi*u)),1.47-.52*sin(2.76*u)+(.115+.06*sin(pi*u))*sin(pi*t),1.13+1.53*u+.21*sin(pi*t)*u)
   elif kind==5:leaf(t,u)
   elif kind==6:leaf(1-t,u)
   else:pt(angle+.046*cos(2*pi*t)*(1-u),r+.36*sin(2*pi*t)*(1-u),h+.12*u)
   if i*j:
    a=base+(i-1)*(m+1)+j-1
    F.append((a,a+m+1,a+m+2,a+1));C.append((4 if j%3 else 5) if kind==2 else (3 if i in (1,18) else (0 if i in (9,10) or layer else 1)) if kind==5 else col[j-1] if isinstance(col,list) else col)
def turn(p,col,n=128):
 grid(n,len(p)-1,0,col,p)
def rim(r,z,w,h,c):
 turn([(r-w,z),(r+w,z),(r+w,z+h*.76),(r+w*.8,z+h),(r-w,z+h),(r-w,z)],c)
turn([(.001,-.16),(8.94,-.16),(8.94,.085),(8.87,.135),(8.42,.135),(8.42,.25),(7.82,.25),(7.82,.41),(7.28,.41),(7.28,.12),(.001,.12)],[2,2,0,0,2,1,1,2,2,2])
rim(8.26,.24,.048,.016,3)
rim(7.72,.33,.32,.24,0)
rim(7.7,.546,.36,.103,2)
rim(7.7,.635,.405,.132,0)
rim(7.74,.762,.024,.009,3)
rim(7.35,.32,.021,.28,4)
for i in range(48):
 idx=i
 grid(6,3,1,0 if i%3 else 3)
for i in range(32):
 a=2*pi*i/32
 idx=i;angle=a
 grid(6,6,2,4)
 grid(8,12,3,1 if i%2==0 else 5)
for r in [2.2,5.98,6.2,7.1]:rim(r,.14,.035,.018,3)
turn([(2.32,.1),(2.32,.67),(2.24,.79),(1.85,.84),(1.74,1.09),(1.36,1.15),(.91,1.84),(.84,2.3),(1.52,2.72),(2.16,2.9),(2.26,3.13),(2.23,3.21),(2.05,3.21),(1.85,2.99),(.01,2.99)],[2,0,0,1,0,2,2,1,0,0,3,0,4,5])
for r,z in [(1.85,.86),(1.42,1.12),(.98,1.84),(.95,2.25),(2.16,2.93)]:rim(r,z,.075,.073,3)
for i in range(16):
 a=pi*i/8
 angle=a
 grid(12,18,4,0 if i%2 else 1)
turn([(.01,2.92),(.78,3.03),(.71,3.46),(.43,3.65),(.23,4.03),(.19,4.37),(.01,4.37)],3)
for i in range(8):
 a=(i+.5)*pi/4
 for layer in range(2):
  def leaf(t,u):
   b=pi*t
   r=.49+.18*layer+u*u*(1.31 if layer==0 else 1.97)+.25*sin(pi*u)-.34*u**5
   pt(a+(.37 if layer==0 else .315)*cos(b)*(.021+.979*sin(pi*u)**.68),r+.24*sin(b)*sin(pi*u),3.06+u*(2.62 if layer==0 else 1.21)+.18*sin(b)*sin(pi*u))
  grid(18,28,5,1)

for i in range(8):
 a=pi*i/4
 for r,h in [(7.68,.77)]:
  angle=a
  grid(8,2,7,3)
mesh=bpy.data.meshes.new('Mares')
mesh.from_pydata(V,[],F);mesh.update()
for c in ['eee4cc','b3cad1','486683','d49a46','178c9e','53c7c0']:
 mat=bpy.data.materials.new('Pedra'+c)
 mat.use_nodes=True
 bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
 bs.inputs[0].default_value=tuple((int(c[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1,)
 bs.inputs['Roughness'].default_value=.58
 mat.diffuse_color=bs.inputs[0].default_value
 mat.use_backface_culling=False
 mesh.materials.append(mat)
for p,c in zip(mesh.polygons,C):
 p.material_index=c
 p.use_smooth=len(p.vertices)==4 and p.center.z>3.23
obj=bpy.data.objects.new('FonteMares',mesh)
bpy.context.collection.objects.link(obj)
obj.select_set(True)
bpy.context.view_layer.objects.active=obj
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  area.spaces.active.region_3d.view_distance=23
  area.spaces.active.shading.color_type='MATERIAL'
bpy.ops.export_scene.gltf(filepath='C:/Poke3DS/world/kanto/FonteMares.glb',use_active_scene=True,export_animations=False)
bpy.ops.wm.save_as_mainfile(filepath='C:/Poke3DS/blender/projects/FonteMares.blend',copy=True)
print(len(V))
