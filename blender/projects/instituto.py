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
def drum(z,h,r,t,c,x=0,y=0,n=24):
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
# Adapted from the red and white sphere in the uploaded Kanto plaza.
def esfera(x,y,z,r,depth=1.,floor=False):
    def pt(u,b,h):
        if floor:return (x+r*u,y+r*h,z-depth*r*b)
        return (x+r*u,y+depth*r*b,z+r*h)
    start=len(v)
    n=48
    for j in range(25):
        a=(j-12)*pi/24
        for i in range(n):
            t=2*pi*i/n
            v.append(pt(cos(a)*cos(t),cos(a)*sin(t),sin(a)))
            if j:
                k=start+(j-1)*n+i
                l=start+(j-1)*n+(i+1)%n
                face((k,l,l+n,k+n),"172235" if j in [12,13] else ("fa263b" if j>13 else "fffdf7"),True)
    for a,b,w,c in [(.91,1.03,.345,"172235"),(1.015,1.073,.23,"fffdf7"),(1.06,1.094,.15,"d1e6ed")]:
        band(pt(0,-a,0),pt(0,-b,0),r*w,r*w,c,40)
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
        mod=ob.modifiers.new("Bordas","BEVEL");mod.width=bevel;mod.segments=2
        mod.harden_normals=True
    bpy.ops.export_scene.gltf(filepath=root+name+".glb",use_selection=True,use_active_scene=True,export_apply=True)
    
    v.clear();f.clear();colors.clear();smooth.clear()
red="e83942";wine="952440";ice="e5f6f5";glass="3895b0";blue="175271";light="fff3bd"
def rounded(x,y,z,w,d,h,r,c):
    start=len(v)
    for dz in [0,h]:
        for j in range(4):
            for k in range(9):
                a=pi*(j+k/8)/2
                v.append((x+(w/2-r)*(1 if j in [0,3] else -1)+r*cos(a),y+(d/2-r)*(1 if j<2 else -1)+r*sin(a),z+dz))
    for i in range(36):
        a=start+i;b=start+(i+1)%36
        face((a,b,b+36,a+36),c,True)
    face(tuple(reversed(range(start,start+36))),c)
    face(tuple(range(start+36,start+72)),c)
def plant(x,y):
    drum(.08,.61,.29,.42,linen,x,y)
    drum(.64,.13,.46,.46,sea,x,y)
    for j in range(12):
        a=j*2.4
        p=Vector((x,y,.7))
        b=p+Vector((cos(a)*.32,sin(a)*.32,.46+.24*sin(j)))
        band(p,b,.032,.148,jade,10)
        band(b,b+(b-p)*.81,.148,.005,["499656","92be45","3faa83"][j%3],10)


def roof(x,y,z,w,d,h,c,front=False):
    def pt(u,b,k):return (x-b,y+u,z+k) if front else (x+u,y+b,z+k)
    def slab(corners,col):
        j=len(v);v.extend([pt(*p) for p in corners])
        for ids in [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
            face(tuple(j+t for t in ids),col)
    for s in [-1,1]:
        a,b=sorted([0,s*d/2])
        slab([(u,t,k+h*(1-abs(t)*2/d)) for k in [-.23,.03] for u,t in [(-w/2,a),(w/2,a),(w/2,b),(-w/2,b)]],c)
        for i in range(1,10):
            t=s*d*i/18
            rod(pt(-w/2,t,h*(1-i/9)),pt(w/2,t,h*(1-i/9)),.063,c)
        for u in [-w/2,w/2]:
            rod(pt(u,0,h),pt(u,s*d/2,0),.106,linen)
        if s==1:continue
        j=len(v)
        for u in [-w/2+.48,w/2-.48]:
            v.extend([pt(u,t,k) for t,k in [(-d/2+.28,-.3),(d/2-.28,-.3),(0,h-.12)]])
        face((j+2,j+1,j),linen);face((j+3,j+4,j+5),linen)

    rod(pt(-w/2,0,h),pt(w/2,0,h),.16,c)
def window(x,y,z,w=1.62,h=1.54,flowers=False):
    box(x,y,z,w+.28,.19,h+.25,linen)
    box(x,y-.11,z,w,.09,h,sea)
    box(x,y-.17,z,w-.14,.056,h-.15,"59a4c5")
    box(x,y-.21,z,.084,.07,h,ice)
    box(x,y-.21,z+.22,w,.07,.075,ice)
    box(x,y-.18,z-h/2-.09,w+.39,.38,.15,pearl)
    if flowers:
        box(x,y-.34,z-h/2-.22,w+.1,.44,.28,oak)
        for j in range(7):
            a=x+(j-3)*w/7
            ball(a,y-.39,z-h/2,.18,.19,.16,"479650",8)
            ball(a,y-.47,z-h/2+.12+.048*sin(j*4),.105,.106,.099,[berry,linen,gold][j%3],8)

bpy.context.window.scene=bpy.data.scenes.new("Instituto da Praca Final")
random.seed(27)
base=.035
def slab(x,y,w,d,z,c):
 box(x,y,z-.115,w,d,.23,c)
slab(0,0,18,12,base,ice)
slab(-2.15,0,13.7,12,4.235,"e5bf8c")
slab(8.15,0,1.7,12,4.235,"e5bf8c")
slab(6,4.45,2.6,3.1,4.235,"e5bf8c")
slab(6,-4.85,2.6,2.3,4.235,"e5bf8c")
box(0,5.88,4.25,18,.24,8.5,linen)
box(0,-5.88,5.88,3.6,.24,5.22,ice)
for s in [-1,1]:
 box(s*8.86,0,4.25,.28,12,8.5,ice)
 box(s*5.4,-5.88,4.25,7.2,.24,8.5,ice)
 for z in [.4,4.16,8.36]:
  box(s*5.42,-6,z,7.32,.24,.39,sea)
  box(s*8.98,0,z,.22,12,.39,sea)
  box(s*5.42,-6.14,z+.2,7.35,.08,.061,gold)
 for x in [2.14,5.46,8.79]:
  box(s*x,-6,4.23,.24,.33,8.46,sea)
 for z in [2.16,6.32]:
  for x in [3.81,7.11]:window(x*s,-6.025,z,2.49,2.14,z>5)
  for y in [-3.88,0,3.88]:
   box(s*8.86,y,z,.38,2.87,2.11,sea)
   box(s*8.86,y,z,.43,2.63,1.9,glass)
   box(s*8.86,y,z,.47,.08,1.91,ice)
   box(s*8.86,y,z+.41,.47,2.66,.08,ice)
  for x in [3.8,7.08]:
   box(x*s,-5.735,z,2.43,.09,2.08,sea)
   box(x*s,-5.67,z,2.24,.05,1.89,"80cfe6")
   box(x*s,-5.617,z,.07,.06,1.9,linen)
   box(x*s,-5.617,z+.35,2.26,.06,.08,linen)
  if s<0:continue
  for x in [-5,0,5]:
   for y in [-3,2.6]:
    if x==5 and z<4:continue
    drum(z+1.65,.15,.61,.64,blue,x,y)
    drum(z+1.616,.057,.55,.55,"ffc559",x,y)
  box(0,5.7,z-1.66,17.46,.15,.68,"bd805c")
  box(0,5.62,z-1.32,17.46,.12,.069,wood)
 roof(s*5.75,0,8.73,13.,7.26,1.85,"dc5342",True)
 for x in [2.22]:
  drum(.035,3.53,.155,.155,sea,x*s,-7.25)
  for z in [.08,3.26]:drum(z,.21,.236,.236,gold,x*s,-7.25)
 plant(s*3.19,-6.72)
rounded(0,-6.42,3.32,6.69,3.01,.34,.65,sea)
rounded(0,-6.42,3.66,6.72,3.04,.107,.66,mint)
rounded(0,-6.42,3.77,6.45,2.96,.16,.66,red)
window(0,-6.01,6.37,3.41,2.74)
rounded(0,0,8.41,18.61,12.54,.26,.32,blue)
rounded(0,0,8.67,5.33,12.49,.29,.35,linen)
drum(8.94,.42,2.62,2.62,sea)
ball(0,0,9.33,2.46,2.46,2.16,glass,36)
for k in range(12):
 a=k*pi/6
 for j in range(7):
  def dome(t):return (2.46*cos(t)*cos(a),2.46*cos(t)*sin(a),9.33+2.18*sin(t))
  rod(dome(j*pi/14),dome((j+1)*pi/14),.045,ice)
drum(11.48,.18,.28,.22,gold)
drum(11.66,.99,.055,.035,sea)
ball(0,0,12.66,.13,.13,.13,"ffc559")
box(0,0,8.32,17.6,11.7,.15,linen)
box(0,-7.91,4.17,5.36,.21,1.04,sea)
box(0,-8.03,3.71,5.17,.06,.047,gold)
# stair
for i in range(24):
 y=-3.7+(i+.5)*.275
 h=(i+1)*.175
 box(6,y,base+h/2,2.6,.275,h,blue)
 box(6,y,base+h-.036,2.62,.292,.072,oak)
 box(6,y-.14,base+h-.03,2.62,.028,.04,"f3be77")
for x in [4.74,7.26]:
 for i in range(9):
  rod((x,-3.7+i*.825,.04+i*.525),(x,-3.7+i*.825,1.02+i*.525),.047,sea)
 rod((x,-3.7,1.02),(x,2.9,5.22),.073,oak)
 for i in range(10):
  rod((x,-3.7+i*.73,4.23),(x,-3.7+i*.73,5.21),.042,sea)
 rod((x,-3.7,5.21),(x,2.9,5.21),.066,oak)
rod((4.74,-3.7,5.21),(7.26,-3.7,5.21),.066,oak)
for i in range(4):rod((5.1+i*.61,-3.7,4.23),(5.1+i*.61,-3.7,5.21),.042,sea)

def bench(x,y,z,w,d):
 rounded(x,y,z,w-.16,d-.14,.84,.12,sea)
 rounded(x,y,z+.78,w,d,.115,.126,ice)
 rounded(x,y,z+.718,w-.11,d-.078,.052,.11,mint)
 for i in [-1,1]:
  box(x+w*.23*i,y-d*.5+.05,z+.44,w*.411,.054,.49,blue)
  box(x+w*.23*i,y-d*.5+.015,z+.57,.25,.059,.052,pearl)
def console(x,y,z):
 drum(z,.04,.226,.22,ink,x,y)
 box(x,y,z+.22,.09,.09,.39,sea)
 box(x,y,z+.52,1.16,.094,.68,ink)
 box(x,y-.06,z+.52,1.067,.034,.59,"124567")
 for j in range(11):box(x-.43+j*.083,y-.084,z+.48,.049,.017,.08+.29*sin(j*.62)**2,mint)
 box(x,y-.39,z+.027,.77,.27,.052,slate)
 for i in range(3):box(x,y-.49+i*.068,z+.057,.64,.035,.01,pearl)
def shelf(x,z):
 box(x,5.27,z+1.29,2.18,.4,2.56,wood)
 for t in [-1,1]:box(x+1.04*t,5.08,z+1.29,.1,.57,2.58,oak)
 for j in range(5):
  h=z+.18+j*.536
  box(x,5.08,h,2.16,.62,.078,oak)
  if j==4:continue
  for k in range(13):
   a=x-.9+k*.15
   b=random.uniform(.29,.46)
   box(a,4.99,h+.04+b/2,.135,.315,b,random.choice([jade,red,linen,gold,blue,"648d99"]))
   box(a,4.826,h+.145,.117,.017,.029,linen)
def tray(x,y,z):
 for k in range(5):
  a=x+(k-2)*.16
  drum(z,.37,.059,.059,[jade,berry,mint,glass,gold][k],a,y,12)
  drum(z+.37,.051,.067,.067,ice,a,y,12)
 box(x,y,z+.125,.9,.19,.063,sea)
for z in [base,4.235]:
 for x in [-7.13,-4.72]:shelf(x,z)
 for x in [-2.46,0,2.46]:
  box(x,5.57,z+2.09,2.39,.19,1.61,ink)
  box(x,5.46,z+2.09,2.26,.055,1.48,blue)
 bench(0,4.41,z,6.59,1.26)
 for x in [-2.21,2.21]:console(x,4.48,z+.895)
 tray(0,4.45,z+.895)
 for y in [-3.94,.28]:
  bench(-6.12,y,z,3.36,1.36)
  console(-6.82,y+.16,z+.895)
  tray(-5.32,y+.1,z+.895)
  drum(z,.39,.19,.11,slate,-6.75,y-1.08)
  drum(z+.39,.115,.32,.32,jade,-6.75,y-1.08)
 for x in [-3.35,3.35]:plant(x,-5.08) if z<1 else None
bench(0,.6,base,4.55,1.65)
for i in [-1,0,1]:
 x=i*1.31
 drum(.93,.079,.42,.41,ink,x,.6)
 drum(1.009,.048,.36,.36,[jade,red,glass][i+1],x,.6)
 esfera(x,.6,1.246,.194)
 box(x,-.139,.958,.53,.119,.046,gold)
for x in [-1.31,0,1.31]:box(x,-.26,.48,.92,.1,.4,blue)
# Upstairs archive and topographic worktable
for x in [-1.35,1.35]:
 for y in [-.84,.84]:drum(4.235,.85,.095,.095,wood,x,y)
rounded(0,0,5.05,3.59,2.33,.128,.19,oak)
box(0,0,5.187,3.29,2.04,.026,glass)
for i in range(17):
 x=random.uniform(-1.3,1.3);y=random.uniform(-.64,.64)
 ball(x,y,5.21,.34,.32,random.uniform(.05,.21),[jade,"90b869","c7c979"][i%3],10)
for i in range(4):
 x=-1.14+.74*i;y=.34*cos(i*2.)
 rod((x,y,5.2),(x,y,5.56),.018,ink)
 ball(x,y,5.56,.067,.067,.067,red)
for x in [-2.65,2.65]:
 for y in [-.72,.72]:
  drum(4.235,.41,.19,.098,sea,x,y)
  drum(4.645,.1,.325,.325,jade,x,y)

# Inlaid floors, archive gallery and directional signage
for j in range(1,12):
 box(0,j-6,.036,17.4,.016,.003,"acd1dc")
for j in range(-8,9):
 box(j,0,.037,.016,11.54,.003,"acd1dc")
for x in [-2.75,2.75]:
 box(x,0,.04,.105,11.52,.006,jade)
 box(x+.107,0,.04,.029,11.51,.005,gold)
for y in [-2.95,2.44]:
 box(0,y,.04,5.56,.08,.007,jade)
for j in range(36):
 y=-5.65+j*.32
 box(-2.05,y,4.236,13.48,.015,.003,"bf8c62")
 for x in [-7.2,-3.6,0,3.6]:
  box(x+(j%3)*.49,y+.16,4.236,.012,.298,.004,"bf8c62")
rounded(0,0,4.239,6.51,4.46,.014,.5,sea)
rounded(0,0,4.254,6.26,4.25,.01,.46,gold)
rounded(0,0,4.265,6.18,4.17,.013,.43,"317977")
for z in [0,4.2]:
 for x in [-8.52,8.52]:
  for y in [-5.58,-2.14,2.14,5.53]:
   box(x,y,z+1.97,.22,.18,3.88,oak)
 for x in [-8.54,-3.51,3.51,8.52]:box(x,5.61,z+1.99,.18,.22,3.93,oak)
 box(0,5.69,z+3.59,17.42,.21,.16,oak)
 box(6.12,5.63,z+2.32,3.81,.14,1.76,sea)
 box(6.12,5.548,z+2.32,3.58,.045,1.54,blue)
 for k in range(7):
  box(4.79+.45*k,5.5,z+2.04,.31,.03,.08+.34*sin(k*1.68)**2,mint if k%2 else gold)
for x in [-6.04,-4.85]:
 if x<-4:
  j=1
  drum(5.13,.13,.227,.227,[coral,sea,gold][j],x ,.77)
  ball(x,.77,5.39,.148,.14,.145,jade)
box(0,-5.72,6.35,3.37,.12,2.61,sea)
box(0,-5.635,6.35,3.08,.06,2.36,"90d7ed")
for i in [-1,0,1]:box(i*.81,-5.58,6.35,.068,.07,2.39,ice)
box(0,-5.58,6.56,3.09,.06,.087,ice)
for x in [-2.48,2.48]:
 box(x,-5.42,4.62,.68,.66,.76,oak)
 drum(4.98,.23,.27,.32,ice,x,-5.42)
 for i in range(9):
  a=i*2.4
  band((x,-5.42,5.2),(x+.41*sin(a),-5.42+.36*cos(a),5.65+.18*cos(a*2)),.148,.006,[jade,"8dbc41","459258"][i%3],9)
for x in [-1.81,1.81]:
 box(x,-5.89,1.68,.19,.39,3.36,blue)
 box(x,-6.11,1.7,.061,.066,3.15,mint)
save("Instituto",.016)
bpy.ops.wm.save_as_mainfile(filepath="C:/Poke3DS/blender/projects/Instituto.blend",copy=True)

