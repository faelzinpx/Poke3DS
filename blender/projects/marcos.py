import bpy, math, random
from math import sin,cos,pi
from mathutils import Vector
root="C:/Poke3DS/world/kanto/"
wood="59373a"; oak="a55e37"; linen="fff0cc"; gold="f9b84b"; jade="238881"; sea="16526a"; ink="26324a"; coral="cf4637"; slate="686985"; pearl="c7bcaf"; mint="78dae0"; berry="fc5262"
v=[];f=[];colors=[];smooth=[]
def face(ids,c,s=False):
    f.append(ids);colors.append(c);smooth.append(s)
def band(p,q,a,b,c,n=32,phase=0,s=True,cap=True):
    axis=(Vector(q)-Vector(p)).normalized()
    u=axis.cross(Vector((0,1,0)))
    if u.length<.01:u=Vector((1,0,0))
    u.normalize()
    w=axis.cross(u)
    start=len(v)
    for pos,rad in [(p,a),(q,b)]:
        for j in range(n):
            t=phase+2*pi*j/n
            v.append(Vector(pos)+(u*cos(t)+w*sin(t))*rad)
    for j in range(n):
        i=start+j;k=start+(j+1)%n
        face((i,k,k+n,i+n),c,s)
    if cap:
        face(tuple(reversed(range(start,start+n))),c)
        face(tuple(range(start+n,start+2*n)),c)
def drum(z,h,r,t,c,x=0,y=0,n=40):
    band((x,y,z),(x,y,z+h),r,t,c,n)
def rod(p,q,r,c):band(p,q,r,r,c,12)
def ball(x,y,z,a,b,d,c,n=16):
    start=len(v)
    for j in range(11):
        e=pi*(j/10-.5)*.998
        for i in range(n):
            t=i*2*pi/n
            v.append((x+a*cos(e)*cos(t),y+b*cos(e)*sin(t),z+d*sin(e)))
            if j:
                u=start+(j-1)*n+i;w=start+(j-1)*n+(i+1)%n
                face((u,w,w+n,u+n),c,True)
def box(x,y,z,a,b,d,c,t=0):
    i=len(v)
    for l in [-1,1]:
        for m,o in [(-1,-1),(1,-1),(1,1),(-1,1)]:
            v.append((x+(a*m*cos(t)-b*o*sin(t))/2,y+(a*m*sin(t)+b*o*cos(t))/2,z+d*l/2))
    for ids in [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
        face(tuple(i+j for j in ids),c)
def ring(p,r,w,c,t=0,n=48):
    start=len(v)
    for j in range(n):
        a=2*pi*j/n
        for k in range(8):
            b=pi*k/4;d=r+w*cos(b)
            y=w*sin(b);z=d*sin(a)
            v.append((p[0]+d*cos(a),p[1]+y*cos(t)-z*sin(t),p[2]+z*cos(t)+y*sin(t)))
            i=start+j*8+k;h=start+j*8+(k+1)%8
            face((i,h,start+(h-start+8)%(8*n),start+(i-start+8)%(8*n)),c,True)
def paw(y,z,r):
    ball(0,y,z-r*.1,.38*r,.075*r,.29*r,linen)
    for i in [-1,0,1]:ball(i*.34*r,y,z+r*(.45-abs(i)*.13),.14*r,.078*r,.18*r,linen)
def save(name,bevel=.035):
    m=bpy.data.meshes.new(name)
    m.from_pydata(v,[],f);m.update()
    palette=[]
    for c in colors:
        if c in palette:continue
        palette.append(c)
        mat=bpy.data.materials.new(name+c)
        mat.use_nodes=True
        bs=next(node for node in mat.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
        rgb=tuple((int(c[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1,)
        bs.inputs[0].default_value=rgb
        if c in [mint,"ffc559","ba91ff"]:
            bs.inputs["Emission Color"].default_value=rgb
            bs.inputs["Emission Strength"].default_value=1.45
        m.materials.append(mat)
    for i,p in enumerate(m.polygons):
        p.material_index=palette.index(colors[i]);p.use_smooth=smooth[i]
    ob=bpy.data.objects.new(name,m)
    bpy.context.collection.objects.link(ob)
    bpy.ops.object.select_all(action="DESELECT");ob.select_set(True)
    bpy.context.view_layer.objects.active=ob
    if bevel:
        mod=ob.modifiers.new("Bordas","BEVEL");mod.width=bevel;mod.segments=3
        mod.harden_normals=True
    bpy.ops.export_scene.gltf(filepath=root+name+".glb",use_selection=True,export_apply=True)
    bpy.data.objects.remove(ob,do_unlink=True)
    v.clear();f.clear();colors.clear();smooth.clear()

def tower(lighthouse):
    H=19 if lighthouse else 10
    for z,h,r,t,c in [(-2,2.35,4.3,4.15,slate),(.35,.33,4,3.95,pearl),(.68,H-.68,3.65,2.4,linen),(1.55,.24,3.65,3.62,wood),(H-.38,.48,2.68,2.76,wood),(H,.24,3.21,3.22,gold)]:drum(z,h,r,t,c)
    for j in range(16):
        a=j*pi/8;x=sin(a);y=-cos(a)
        if not lighthouse:rod((3.55*x,3.55*y,1.7),(2.42*x,2.42*y,H),.088,wood)
        rod((2.84*x,2.84*y,H+.15),(2.84*x,2.84*y,H+1.24),.061,wood)
        rod((2.52*x,2.52*y,H-1.32),(3.09*x,3.09*y,H),.12,wood)
    for z in [H+.57,H+1.23]:ring((0,0,z),2.84,.066,oak,pi/2)
    for j in range(8):
        a=j*pi/4
        for z in ([6,13] if lighthouse else [4.5]):
            r=3.65-1.25*(z-.68)/(H-.68)
            box(r*sin(a),-r*cos(a),z,1.05,.26,1.64,wood,a)
            box((r+.13)*sin(a),-(r+.13)*cos(a),z,.81,.17,1.4,sea,a)
            box((r+.23)*sin(a),-(r+.23)*cos(a),z,.09,.09,1.4,gold,a)
            box((r+.23)*sin(a),-(r+.23)*cos(a),z,.85,.09,.1,gold,a)
    for i in range(3):box(0,-4.65+i*.45,.11+i*.2,2.9,.63,.26,pearl)
    box(0,-3.56,1.9,2.32,.38,2.65,wood)
    for i in range(8):box((i-3.5)*.244,-3.77,1.89,.228,.13,2.36,oak)
    for z in [1,2.57]:box(0,-3.85,z,2,.1,.12,wood)
    for x in [-.2,.2]:ball(x,-3.96,1.83,.092,.092,.092,gold)
    if lighthouse:
        for z in [3.8,9,14.65]:
            r=3.72-1.25*(z-.68)/(H-.68)
            drum(z,1.55,r,r-.10,coral)
            drum(z-.14,.14,r+.06,r+.06,gold)
        drum(H+.15,3,1.84,1.84,"ffc559")
        for j in range(12):
            a=j*pi/6
            rod((1.9*sin(a),1.9*cos(a),H),(1.9*sin(a),1.9*cos(a),H+3.2),.101,ink)
        ring((0,0,H+1.8),1.93,.06,ink,pi/2)
        H+=3.1
    else:drum(H,1,2.4,2.38,wood);H+=.8
    for j in range(7):
        t=j/7
        drum(H+.54*j,.65,3.47*(1-t)**1.45+.15,3.47*(1-t-1/7+1e-6)**1.45+.08,[coral,"ad3335","ed6641"][j%3] if lighthouse else [sea,jade,"246782"][j%3])
    drum(H+3.6,1,.17,.08,gold);ball(0,0,H+4.3,.3,.3,.3,gold)
tower(False)
save("Moinho")
tower(True)
save("Farol")
for j in range(4):
    a=pi*j/2+.58
    def pt(r,w,b):return (r*cos(a)-w*sin(a),b,r*sin(a)+w*cos(a))
    rod(pt(0,0,0),pt(7.9,0,0),.133,wood)
    for k in range(11):
        r=1.62+k*.55
        u=len(v)
        for R,T in [(r,0),(r+.55,0),(r+.55,1),(r,1)]:
            v.append(pt(R,T*(.68+R*.128),T*.28))
        face((u,u+1,u+2,u+3),coral if k in [1,9] else linen)
        for pos in v[u:u+4]:v.append((pos[0],pos[1]+.014,pos[2]))
        face((u+7,u+6,u+5,u+4),coral if k in [1,9] else linen)
        rod(pt(r,0,-.04),pt(r,.76+r*.128,.26),.045,oak)
    rod(pt(1.6,.88,.28),pt(7.69,1.67,.28),.057,oak)
band((0,-.49,0),(0,1.43,0),.59,.57,wood)
ring((0,-.5,0),.53,.08,gold)
paw(-.54,0,.87)
save("Velas",0)

for i in range(4):drum(-1 if i==0 else i*.23,.25 if i else 1.24,5.9-.42*i,5.9-.42*i,[slate,pearl,slate,linen][i])
for i in range(12):
    a=i*pi/6;x=4.2*sin(a);y=4.2*cos(a)
    box(x,y,.95,.32,1.1,.09,gold,-a)
    if i in [0,2,4,8,10]:
        h=3.7+2*cos(a)
        drum(.87,h,.54,.32,pearl,x,y,12)
        for z in [1.3,h+.48,h+.8]:drum(z,.17,.55,.55,gold,x,y)
        drum(h+.95,1.1,.38,.01,mint,x,y,6)
drum(.91,1,.98,.57,sea)
drum(1.8,.36,1.08,.99,gold)
for r,t,c in [(2.88,0,gold),(2.52,1,sea),(2.11,-.59,gold)]:
    ring((0,0,4.69),r,.126,c,t)
    for j in range(8):
        a=j*pi/4
        ball(r*cos(a),-r*sin(a)*sin(t),4.69+r*sin(a)*cos(t),.19,.19,.19,mint if j%2 else gold)
ball(0,0,4.69,.9,.9,.9,mint,32)
ring((0,0,4.69),1.21,.045,gold,1.1)
save("Astrolabio")
for x in [-3.4,3.4]:
    drum(-1,1.6,.76,.68,slate,x)
    drum(.52,5,.41,.32,coral,x)
    for z in [.63,1.1,4.48,5.25]:drum(z,.19,.51,.49,gold,x)
    rod((x,0,3.65),(x*.62,0,5.12),.17,oak)
    for side in [-1,1]:
        y=side*.71
        rod((x,0,4.58),(x,y,4.58),.06,wood)
        ball(x,y,4,.34,.34,.48,"ffc559")
        for z in [3.56,4.38]:drum(z,.12,.26,.26,wood,x,y)
box(0,0,5,9,.57,.41,wood)
for j in range(-10,11):
    x=j*.5;z=5.68+.024*x*x
    for k in range(4):
        box(x,0,z+k*.16,.53,2.1-.48*k,.2,[jade,sea,jade,gold][k])
    if j%2==0:
        rod((x,-1,z),(x,-1,z-.12),.11,gold)
band((0,-1.22,5.34),(0,-.78,5.34),.99,.99,coral)
ring((0,-1.24,5.34),.93,.071,gold)
paw(-1.26,5.3,1.42)
save("PortalPegadas")
for i in range(6):
    a=i*pi/3
    drum(-.4,1.1,.5,.4,wood,1.33*cos(a),1.33*sin(a),10)
    ball(1.33*cos(a),1.33*sin(a),.7,.36,.36,.19,oak)
for i in range(6):ring((0,0,.18+.097*i),1.48-.046*i,.14,oak if i%2 else wood,pi/2)
for j in range(3):
    a=j*pi*2/3;x=.61*cos(a);y=.61*sin(a)
    ball(x,y,1,.52,.515,.697,linen,24)
    for i in range(6):
        t=i*pi/3;z=.19*cos(i*3)
        ball(x+.47*cos(t),y+.47*sin(t),1+z,.11,.11,.14,[jade,coral,gold][j])
    ball(x,y,1.66,.176,.176,.055,[jade,coral,gold][j])
save("Ninho",0)
for j in range(7):
    a=j*2.4;x=cos(a)*1.32;y=sin(a)*1.32
    ball(x,y,.07,.95,.86,.64,[ink,slate,sea][j%3])
    d=Vector((x*.31,y*.31,1)).normalized()
    p=Vector((x*.69,y*.69,.36))
    q=p+d*(1.1+1.2*sin(a)**2)
    band(p,q,.43,.35,["7246ad","248bb5"][j%2],6,0,False)
    band(q,q+d*.69,.35,.008,["ba91ff",mint][j%2],6,0,False)
save("Geodo",.025)
drum(-.68,3.78,.18,.15,wood)
box(.4,0,3,1.55,.23,.21,oak)
box(.65,0,2.12,.96,.097,1.5,sea)
box(.65,-.02,1.4,.99,.129,.12,gold)
for x in [.3,1]:rod((x,0,3),(x,0,2.74),.058,gold)
ball(.65,-.11,2.05,.236,.04,.163,linen)
for x in [-1,0,1]:ball(.65+.21*x,-.11,2.29-.065*abs(x),.085,.04,.104,linen)
ball(0,0,3.28,.184,.184,.226,gold)
save("Estandarte")

for version in range(2):
    name=["Pomar","Florada"][version]
    parts=[]
    rng=random.Random(814+version)
    for j in range(3):
        bpy.ops.import_scene.gltf(filepath="C:/Poke3DS/assets/vegetacao/nature/glTF/CommonTree_"+str([2,4,1][j])+".gltf")
        obj=bpy.context.selected_objects[0]
        parts.append(obj)
        a=2*pi*j/3
        for pt in obj.data.vertices:
            x,y,z=pt.co
            # Bend only the trunk. Above the first leaves the offset is constant.
            t=max(0,min(1,z/[2.8,5.6,2.25][j]))
            offset=[.66,1.55,.81][j]*(1+.18*version)*t*t*(3-2*t)
            w=x+offset
            pt.co=(w*cos(a)-y*sin(a),w*sin(a)+y*cos(a),z*([1,.79,.86][j]+version*.14))
        obj.data.update()
        if version==0:
            candidates=[p.center.copy() for p in obj.data.polygons if p.material_index==1 and p.center.z>2.8]
            rng.shuffle(candidates)
            anchors=[]
            for point in candidates:
                if any((point-q).length<.72 for q in anchors):continue
                anchors.append(point)
                x,y,z=point
                for i in range(3):
                    ball(x+.12*cos(i*2.1),y+.12*sin(i*2.1),z-.14-i*.08,.164,.164,.192,[berry,coral,"ff9436"][i])
                rod((x,y,z+.14),(x,y,z-.22),.036,wood)
                if len(anchors)==11:break
    bpy.ops.object.select_all(action="DESELECT")
    for obj in parts:obj.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.join()
    bpy.context.object.name=name
    bpy.ops.export_scene.gltf(filepath=root+name+".glb",use_selection=True)
    bpy.data.objects.remove(bpy.context.object,do_unlink=True)
    if version==0:
        print("fruit vertices",len(v))
        save("Frutos",0)

# Field station open towards -Y
for x in [-2.7,2.7]:
    for y in [-1.92,1.92]:
        drum(-.36,3.64,.108,.101,oak,x,y)
        drum(2.86,.26,.128,.128,gold,x,y)
        ball(x,y,3.29,.149,.149,.21,gold)
        rod((x,y,2.95),(x*1.33,y*1.42,.12),.029,linen)
        drum(-.17,.56,.075,.057,wood,x*1.33,y*1.42)
for y in [-1.92,1.92]:
    for s in [-1,1]:rod((2.7*s,y,3.14),(0,y,4.39),.089,wood)
rod((0,-2.45,4.36),(0,2.45,4.36),.09,wood)
def cloth(pts,c):
    i=len(v)
    for a,b,d in pts:v.append((a,b,d))
    face((i,i+1,i+2,i+3),c)
    for a,b,d in pts:v.append((a,b+.005,d-.008))
    face((i+7,i+6,i+5,i+4),c)
for s in [-1,1]:
    for j in range(10):
        x=.31*j
        def eave(t,y):return (s*t,y,4.45-t*.42-.18*sin(t))
        cloth([eave(x,-2.31),eave(x+.31,-2.31),eave(x+.31,2.31),eave(x,2.31)],jade if j<9 else gold)
        def hem(t,z):return (s*t,-2.31,eave(t,0)[2]+z)
        cloth([hem(x,0),hem(x+.31,0),hem(x+.31,-.25),hem(x,-.25)],linen if j%2 else coral)
    cloth([(2.71*s,-1.91,3.05),(1.64*s,-1.91,3.54),(2.44*s,-1.91,.1),(2.72*s,-1.91,.1)],coral)
    ball(s*2.15,-2,2.52,.21,.21,.33,"ffc559")
    rod((s*2.15,-2,3.5),(s*2.15,-2,2.8),.035,wood)
    for z in [2.22,2.8]:drum(z,.093,.19,.19,wood,s*2.15,-2)
box(0,1.91,1.49,5.31,.1,3.22,sea)
band((0,-2.43,3.81),(0,-2.26,3.81),.58,.58,sea)
ring((0,-2.45,3.81),.56,.042,gold)
paw(-2.47,3.78,.77)
box(0,0,.024,4.9,3.66,.075,coral)
box(0,0,.068,4.53,3.32,.026,linen)
box(0,0,.084,4.39,3.17,.024,sea)
for x in [-1.41,1.41]:
    for y in [-.18,.59]:box(x,y,.57,.19,.19,1.03,wood)
for j in range(5):box(0,-.27+j*.26,1.12,3.45,.25,.16,oak)
box(0,.1,1.22,1.6,.86,.048,linen,.12)
for j in range(3):box(-1.18,.22,1.28+j*.16,.65,.77,.15,[jade,coral,ink][j],.16*j)
for x in [1.04,1.45]:
    ball(x,.1,1.43,.18,.18,.22,mint)
    drum(1.57,.19,.084,.084,linen,x,.1)
    drum(1.71,.09,.093,.093,oak,x,.1)
for x in [-1,1]:
    drum(.08,.57,.35,.3,wood,x,-1.06)
    drum(.63,.13,.46,.46,oak,x,-1.06)
save("PostoCampo",.021)
for x in [-.53,.53]:
    drum(-.07,.34,.34,.46,coral if x<0 else jade,x)
    ring((x,0,.27),.44,.044,linen,pi/2)
    drum(.27,.022,.39,.39,"4c2833" if x<0 else mint,x)
    if x<0:
        for j in range(13):
            a=j*2.4
            ball(x+.24*sin(a),.24*cos(a),.34+.055*sin(5*a),.109,.109,.09,[berry,gold,oak][j%3])
save("Comedouro",.009)
for i in range(14):
    box(0,-4.6-i*.37,.79-i*.184,2.92+i*.05,.43,.23,pearl if i%3 else slate)
    for s in [-1,1]:box(s*(1.56+i*.025),-4.6-i*.37,.85-i*.184,.24,.42,.41,gold if i%4==0 else slate)
save("Degraus",.025)
