import bpy
from mathutils import Quaternion
arm=bpy.context.scene.objects['Rig']
for n in ['Forearm.L','Shin.R']:
 arm.pose.bones[n].rotation_mode='QUATERNION'
 arm.pose.bones[n].rotation_quaternion=Quaternion((1,0,0),.72)
import bpy
from mathutils.bvhtree import BVHTree
obs=bpy.context.scene.objects
for key in ['Fit','Shoes','Calf']:obs['Corpo'].data.shape_keys.key_blocks[key].value=1
bpy.context.view_layer.update()
def tree(n):
 m=obs[n].evaluated_get(bpy.context.evaluated_depsgraph_get()).data
 return BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices[:] for p in m.polygons])
tops=['Jaqueta','Camiseta']+['Top%02d'%i for i in range(16)]
legs=['Bermuda']+['Leg%02d'%i for i in range(16)]
boots=['Botas']+['Shoe%02d'%i for i in range(16)]
cuts=['Cabelo','CabeloCurto']+['Hair%02d'%i for i in [0,3,5,9]+list(range(10,21))]
trees={n:tree(n) for n in tops+legs+boots+cuts+['Corpo','Bolso.L','Bolso.R']}
def test(left,right):
 hits=[]
 for a in left:
  for b in right:
   ma=obs[a].data;mb=obs[b].data
   contact=[(i,j) for i,j in trees[a].overlap(trees[b]) if len(ma.polygons[i].vertices)==4 and len(mb.polygons[j].vertices)==4]
   if contact:
    zs=[ma.polygons[i].center.z*100 for i,j in contact]
    hits.append((a,b,round(min(zs)),round(max(zs))))
 print(len(hits),hits[:9])
test(cuts,tops)
test(['Bolso.L','Bolso.R'],tops)
test(legs,boots)
test(legs,tops)
for n in ['Forearm.L','Shin.R']:arm.pose.bones[n].rotation_quaternion=Quaternion()
bpy.context.view_layer.update()
trees={n:tree(n) for n in tops+legs+boots+cuts+['Corpo','Bolso.L','Bolso.R']}
test(cuts,tops)
test(legs,boots)
test(legs,tops)
test(['Bolso.L','Bolso.R'],tops)
