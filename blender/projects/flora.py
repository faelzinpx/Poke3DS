import bpy, math
from mathutils import Vector
def grow(name, stems):
    if '--trees' in __import__('sys').argv and not name.startswith('Tree_'):return
    parts=[]
    for species, angle, width, height, lean, sweep in stems:
        bpy.ops.import_scene.gltf(filepath='C:/Poke3DS/assets/vegetacao/nature/glTF/'+species+'.gltf')
        obj=bpy.context.selected_objects[0]
        parts.append(obj)
        crown=max(v.co.z for v in obj.data.vertices)
        cutoff=min(obj.data.vertices[i].co.z for p in obj.data.polygons if p.material_index==1 for i in p.vertices) if name.startswith("Tree_") else 1
        for v in obj.data.vertices:
            x,y,z=v.co
            t=max(0,z/crown)
            if name.startswith('Tree_'):
                q=min(1,max(0,z/max(.25,cutoff)))
                bend=q*q*(3-2*q)
                twist=angle+sweep*.25
                u=x*width+lean*min(4.2,cutoff)*.87*bend
                w=y*width
                v.co=(u*math.cos(twist)-w*math.sin(twist),u*math.sin(twist)+w*math.cos(twist),z*height)
                continue
            spread=width*(.83+.33*t)
            twist=angle+sweep*t
            u=x*spread+lean*crown*t**1.35
            w=y*spread+.046*crown*math.sin(t*4)
            v.co=Vector((u*math.cos(twist)-w*math.sin(twist),u*math.sin(twist)+w*math.cos(twist),z*height+.08*x*t))
    bpy.ops.object.select_all(action='DESELECT')
    for o in parts:o.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    if len(parts)>1:bpy.ops.object.join()
    model=bpy.context.object
    model.name=name
    bpy.ops.export_scene.gltf(filepath='C:/Poke3DS/world/kanto/'+name+'.glb',use_selection=True,export_format='GLB')
    print(name,model.dimensions)
    bpy.data.objects.remove(model,do_unlink=True)
grow('Tree_Vale',[('CommonTree_2',.4,1.04,1.07,.17,.45),('CommonTree_4',3.4,.77,.65,.24,-.35)])
grow('Tree_Brisa',[('CommonTree_3',.2,1.26,.86,-.18,-.45),('CommonTree_1',3.5,.62,.79,-.24,.55)])
grow('Tree_Serra',[('Pine_2',0,.88,1.17,.04,.36),('Pine_1',2,.59,.53,.42,-.32)])
grow('Folha_Leque',[('Fern_1',.3,1.08,.78,.24,.32),('Fern_1',2.6,.68,1.26,.15,-.6)])
grow('Folha_Roseta',[('Plant_1',.3,1.22,.67,0,.5),('Plant_7',2,.62,.83,0,-.36)])
grow('Flor_Aurora',[('Flower_3_Single',i*2.4,.78,.72+.16*i,.53,.22) for i in range(5)])
grow('Flor_Sol',[('Flower_4_Single',i*2.1,.76,.88+.14*i,.45,.38) for i in range(3)])
