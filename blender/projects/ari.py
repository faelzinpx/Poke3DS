import bpy,math
from math import sin,cos,pi
from mathutils import Vector

root='C:/Poke3DS/'
sc=bpy.data.scenes.new('Ari')
bpy.context.window.scene=sc

mats={}
def mat(c):
 if c not in mats:
  m=bpy.data.materials.new('Ari_'+c)
  m.diffuse_color=tuple((int(c[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
  m.roughness=.83
  mats[c]=m
 return mats[c]
skin='ffdbc1'; hair='21223a'; ink='251624'; red='c74830'; rust='762124'; gold='f7b44f'; ivory='fff0d3'; brown='433039'; boot='b76422'
bones={}
def bone(n,h,t,p=None):bones[n]=(h,t,p)
bone('Root',(0,0,0),(0,0,10))
bone('Hips',(0,0,78),(0,0,88),'Root')
bone('Spine',(0,0,88),(0,0,105),'Hips')
bone('Chest',(0,0,105),(0,0,125),'Spine')
bone('Neck',(0,0,125),(0,0,134),'Chest')
bone('Head',(0,0,134),(0,0,157),'Neck')
for s,d in [(1,'.L'),(-1,'.R')]:
 def B(n,h,t,p):bone(n+d,(s*h[0],*h[1:]),(s*t[0],*t[1:]),p if p in ('Chest','Hips') else p+d)
 B('Clavicle',(0,0,122),(14,0,121),'Chest')
 B('Arm',(14,0,121),(18.5,-.7,102),'Clavicle')
 B('Forearm',(18.5,-.7,102),(22.6,-2,82),'Arm')
 B('Hand',(22.6,-2,82),(23,-2,71),'Forearm')
 B('Thigh',(7,0,80),(9,-1,47),'Hips')
 B('Shin',(9,-1,47),(11,0,9),'Thigh')
 B('Foot',(11,0,9),(11,-10,4),'Shin')
 B('Toe',(11,-10,4),(11,-14,4),'Foot')
arm=bpy.data.armatures.new('Ari')
rig=bpy.data.objects.new('Rig',arm);sc.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode='EDIT')
for n,(h,t,p) in bones.items():
 e=arm.edit_bones.new(n);e.head=Vector(h)*.01;e.tail=Vector(t)*.01
 if p:e.parent=arm.edit_bones[p]
bpy.ops.object.mode_set(mode='OBJECT')
parts={}
def mesh(c,v,f):
 a,g=parts.setdefault(slot,([],[]));i=len(a)
 a.extend((Vector(q),zone) for q in v)
 g.extend((tuple(k+i for k in face),c) for face in f)
def rings(c,rows,N=16):
 v=[q for row in rows for q in row]
 f=[(j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i) for j in range(len(rows)-1) for i in range(N)]
 f+=[tuple(reversed(range(N))),tuple(range(len(v)-N,len(v)))]
 mesh(c,v,f)
def loft(c,rows,N=16):
 rings(c,[[(x+w*cos(i*2*pi/N),y+r*sin(i*2*pi/N),z) for i in range(N)] for x,y,z,w,r in rows],N)
def egg(c,x,y,z,w,r,h,N=12):
 loft(c,[(x,y,z-h*cos(t),w*sin(t),r*sin(t)) for t in [.035,.48,.96,1.57,2.18,2.66,3.106]],N)
def line(c,points,width,N=8):
 P=list(map(Vector,points));rows=[]
 for i,p in enumerate(P):
  t=(P[min(i+1,len(P)-1)]-P[max(0,i-1)]).normalized()
  u=t.cross(Vector((0,1,0)) if abs(t.y)<.94 else Vector((1,0,0))).normalized();v=t.cross(u)
  r=width[i] if isinstance(width,list) else width
  rows.append([p+r*(u*cos(j*2*pi/N)+v*sin(j*2*pi/N)) for j in range(N)])
 rings(c,rows,N)
def core(c,rows,N=20):loft(c,[(0,0,*r) for r in rows],N)
slot='Corpo';zone='body'
core(skin,[(78,7,5),(80,11,7),(85,12,7.5),(90,10,6),(98,9.6,6),(106,11,6.8),(115,13,7.8),(121,14,7),(124,12,5.8),(126,6,4),(128,4,4),(134,4,4)])
zone='Head'
# Profile rings and thin painted features follow the cheek surface.
profile=[(132,.5,.6,-5.6),(132.6,2.15,2.3,-4.5),(134,5,5,-2.55),(136,7.65,7.1,-.94),(138,8.55,8,-.39),(141,9.23,8.55,-.12),(144,9.56,8.92,0),(147,9.75,9.07,.05),(151,9.74,9.1,.2),(154,8.9,8.3,.3),(157,6.7,6.3,.4),(159,3.7,3.9,.5),(159.6,.75,.8,.5)]
loft(skin,[(0,y,z,w,r) for z,w,r,y in profile],48)
def front(x,z,offset):
 for (a,w,r,y),(a2,W,R,Y) in zip(profile,profile[1:]):
  if z<=a2:
   t=(z-a)/(a2-a)
   return (x,y+(Y-y)*t-(r+(R-r)*t)*max(.01,1-(x/(w+(W-w)*t))**2)**.5-offset,z)
def decal(c,x,z,w,h,d,tilt=0):
 v=[front(x,z,d)]
 for j in range(1,5):
  for i in range(28):
   t=i*pi/14
   u=cos(t)*w*j/4
   v.append(front(x+u,z+sin(t)*h*j/4+tilt*u,d))
 f=[(0,i+1,(i+1)%28+1) for i in range(28)]
 for j in range(3):
  for i in range(28):
   a=1+j*28+i;q=1+j*28+(i+1)%28
   f.append((a,a+28,q+28,q))
 mesh(c,v,f)
for s in [-1,1]:
 slot='Corpo'
 egg(skin,s*9.12,0,140,1.54,1.33,2.65)
 egg('ec9c81',s*9.74,-1,140,.77,.48,1.57)
 slot='Olhar0'
 x=s*4.12
 decal('fffaf3',x,142.94,2.86,2.58,.102,s*.04)
 slot='Iris'
 decal('432029',x,142.86,1.53,2.17,.167)
 decal('a34e17',x,142.72,1.36,1.98,.207)
 decal('f3a52e',x,142.14,1.26,1.31,.245)
 decal('ffde71',x,141.68,.96,.74,.27)
 decal('49202a',x,143.21,.78,1.42,.307)
 decal('271529',x,143.51,.61,.97,.343)
 decal('ffffff',x-.54,144.08,.43,.56,.39)
 decal('fffab2',x+.61,141.87,.2,.27,.39)
 slot='Rosto'
 line(ink,[front(s*a,z,.28) for a,z in [(1.28,143.15),(1.52,144.16),(2.14,145.05),(3.06,145.75),(4.17,145.98),(5.29,145.82),(6.13,145.29),(6.8,144.48),(7.45,144.57)]],[.024,.11,.19,.26,.31,.35,.35,.26,.018])
 line('633739',[front(s*a,z,.19) for a,z in [(5.5,140.82),(6.2,141.14),(6.64,141.57)]],[.02,.09,.015])
 slot='Expressao0'
 line('3a2632',[front(s*a,z,.135) for a,z in [(1.54,147.24),(3.13,147.76),(4.73,148.12),(6,148.11),(7.25,147.78)]],[.037,.217,.25,.16,.018])
 slot='Rosto'
 for j in range(3):line('eea48b',[front(s*(5+j*.55),139.64,.1),front(s*(5.26+j*.55),139.98,.1)],.055,5)
slot='Expressao0'
line('934c47',[front(x,z,.18) for x,z in [(-1.75,136.86),(-.87,136.65),(.18,136.61),(1,136.69),(1.72,136.93)]],[.016,.083,.093,.075,.012])
for j in range(1,5):
 slot='Expressao'+str(j)
 for s in (-1,1):
  tilt=[0,.86,-.86,.41,-.23][j]
  line('422c36',[front(s*x,147.66+(x-4)*tilt*.37+curve,.17) for x,curve in [(1.57,0),(3,.14),(5,.31),(6,.28),(7,-.11)]],[.06,.26,.31,.22,.03])
  if j==4:
   for x,z in [(4,140),(4.88,139.5),(5.7,139.92),(6,140.5)]:decal('ba7049',s*x,z,.126,.12,.17)
 if j in [2,3]:
  decal('7d353e',0,136.91,1.6 if j==2 else .61,.88,.16)
  decal('ef907e',0,136.62,.99 if j==2 else .39,.43,.24)
 else:
  line('813e37',[front(x,136.72+(.03*x*x if j==1 else .23*x),.21) for x in [-1.53,-.8,0,.8,1.53]],[.02,.089,.1,.09,.02])
slot='Rosto'
line('cc795b',[front(-.48,139.9,.09),front(-.17,139.32,.28),front(.23,139.2,.13)],[.01,.127,.017])
decal('fff5df',.08,139.89,.19,.13,.18)
for kind in [1,2]:
 for src in ['Olhar0','Iris']:
  verts,faces=parts[src]
  variant=[]
  for pt,part in verts:
   x,y,z=pt
   dz=(z-143)*(-.24 if kind==1 else .072)+(abs(x)-4.1)*(.185 if kind==1 else -.104)
   a=front(x,z,0)[1]
   variant.append((Vector(front(x,z+dz,a-y)),part))
  parts[('Olhar' if src=='Olhar0' else 'Iris')+str(kind)]=(variant,faces)
slot='Camiseta';zone='body'
core(ivory,[(84,14.15,9.05),(85,14,9.12),(95,11.7,7.65),(100,12,7.9),(106,12.2,8),(116,14.3,8.65),(122,15.1,7.9),(125,11,6.5),(126,5.1,4.7)])
slot='CabeloCurto';zone='Head'
loft('342323',[(0,1,144,9.9,8),(0,.9,149,10.7,9.7),(0,.5,153,10.1,9.4),(0,.5,157,8.2,7.6),(0,.4,159.7,5,5),(0,.4,160.6,1,1)],24)
for j in range(13):
 a=(j-6)*.218
 egg('432c29',9.25*sin(a),1-8.65*cos(a),150.6+.42*sin(j*4),1.85,1.62,2.37,10)
slot='Bermuda';zone='body'
core(brown,[(76,13.6,8.3),(81,13.64,8.45),(86,12.8,8.15),(89,12.1,7.65)])
slot='Jaqueta'
egg(rust,0,6,118,18,7,12)
loft(rust,[(0,7,121,15,6),(0,7,125,16,6),(0,7,129,14,5),(0,7,130,11,4)])
for s,d in [(1,'.L'),(-1,'.R')]:
 slot='Corpo';zone='arm'+d
 loft(skin,[(x*s,y,z,r,r) for z,x,y,r in [(81,22.6,-2,2.05),(83,22.5,-2,2.2),(89,21.5,-1.7,2.66),(96,20,-1,3.55),(100,19,-.9,3.15),(102,18.5,-.7,3.02),(104,18,-.6,3.1),(113,16,0,3.92),(119,14,0,4.5),(122,13,0,4),(124,12,0,2)]])
 # Flattened palm, staggered knuckles, relaxed flexion.
 loft(skin,[(s*x,y,z,w,h) for x,y,z,w,h in [(23.54,-2.2,75.2,2.07,1.1),(23.6,-2.1,76.4,2.69,1.4),(23.35,-2,78,2.68,1.57),(23,-2,80.7,2.16,1.38),(22.62,-2,82.25,1.97,1.67)]])
 for j in range(4):
  x=21.72+j*1.21;z=[70.5,70,70.66,71.66][j];a=(j-1.2)*.28
  line(skin,[(s*x,-2,76.64),(s*(x+a),-2.32,74.95),(s*(x+a-.15),-2.66,z+2.32),(s*(x+a-.44),-3.08,z+1.07),(s*(x+a-.77),-3.32,z+.41),(s*(x+a-.94),-3.43,z+.17),(s*(x+a-1),-3.44,z+.09)],[.715,.63,.59,.52,.47,.31,.14])
 line(skin,[(s*22.1,-2.3,80.2),(s*21,-2.75,79.1),(s*20.06,-3.12,77.8),(s*19.7,-3.56,76.66),(s*19.7,-3.78,75.52),(s*19.85,-3.86,75.08),(s*19.97,-3.87,74.97)],[1.12,1.07,.91,.72,.64,.47,.18])
 slot='Camiseta'
 loft(ivory,[(s*x,0,z,r,r) for x,z,r in [(16.45,110,4.73),(16.3,112,4.74),(14,121,4.93),(13,124,3.55)]])
 slot='Corpo'
 zone='leg'+d
 loft(skin,[(s*x,y,z,w,r) for z,x,y,w,r in [(5,11,0,2,2),(9,11,0,2.6,3),(14,11,0,2.7,3),(24,10.4,.45,3.9,4.2),(32,10,.5,4.65,5.1),(39,9.5,0,4.2,4.3),(45,9,-1,3.72,4),(47,9,-1,3.85,4.3),(49,9,-1,4,4.34),(61,8.4,0,5.1,5.3),(73,7,0,6,6.2),(81,6.5,0,5.94,6)]])
 egg(skin,11*s,-4,5,3.65,8.6,3.45)
 slot='Bermuda'
 loft(brown,[(s*x,0,z,w,r) for x,z,w,r in [(9,52,7.1,7.4),(9,56,7,7.4),(8,70,7.1,7.7),(7,79,6.95,8.05),(6.6,83,6.7,7.7)]])
 loft('5e443d',[(9*s,0,z,7.26,7.56) for z in (52,55)])
 x=s*11
 slot='Botas'
 loft(ink,[(x,-4,z,5.3,10.5) for z in (0,2.6)])
 loft(boot,[(x,y,z,w,r) for y,z,w,r in [(-4,2.4,5.2,10.45),(-4,5,5.1,10.3),(-3.6,7,4.9,9.55),(-1,10,4.3,6),(0,13,4.5,5),(0,20,4.8,5)]])
 loft(brown,[(x,0,z,4.92,5.2) for z in (18.6,20.4)])
 egg('58372c',x,-10.2,4.5,4.56,4.6,2.85)
 for j in range(4):
  y=-7.4+min(j,2)*1.15;z=10+j*2
  line(ivory,[(x-2.6,y+.66,z),(x,y-.18,z+.3),(x+2.6,y+.66,z)],.235)
 slot='Bolso'+d
 egg('513a32',s*14,-3.3,65,3.1,4.25,8)
 egg('75503a',s*14,-4.1,69,3.28,4.1,3.1)
 egg(gold,s*14,-8.12,69,.65,.3,.65)
 slot='Jaqueta';zone='arm'+d
 loft(red,[(s*x,0,z,w,w) for x,z,w in [(21,92,4.8),(21,95,5.2),(21,96,6.35),(20,98,7.1),(20,99,6.9),(19.5,100,6),(19.2,101,6.4),(18.7,103,6.7),(18,105,6.25),(16,112,5.9),(14.7,120,6),(13.8,123,5),(13,125,3)]])
 for c,x,z,r,h in [(rust,21,92,5.62,4),(gold,16,112,6.25,1.5)]:
  loft(c,[(s*x,0,z,r,r),(s*(x-.4),0,z+h,r,r)])
 zone='body'
 # Open jacket with a curved front seam
 rows=[]
 for z,w,r,g in [(88,15,10,6),(92,15.1,10.2,5.7),(98,14.6,9.8,5),(105,14.3,9.6,4.2),(114,16,10.5,4),(121,17,10,5),(125,14,8,7),(127,10,6,7)]:
  a=math.asin(g/w)
  rows.append([(s*w*sin(t),-r*cos(t),z) for t in [a+(pi-a+.03)*i/15 for i in range(16)]])
 outer=[row+[(x*.965,y*.965,z) for x,y,z in row[::-1]] for row in rows]
 rings(red,[row if s==1 else row[::-1] for row in outer],32)
 edge=[row[0] for row in rows]
 line(rust,edge,.65)
 line(gold,[(x,y-.55,z) for x,y,z in edge],.19)
 line(ivory,[(s*6,-7,126),(s*9,-8.7,124),(s*10,-9.3,119),(s*11,-9.1,112)],[.75,.63,.36,.32])
 egg(gold,s*11,-9.1,112,.54,.55,.85)
 line(red,[(s*4.7,-10,119),(s*7,-7.9,124),(s*11,-6,127),(s*15,-3,128),(s*16,1,127),(s*13,6,125)],[.27,1.7,2.35,2.75,2.65,2.4],12)
 line('f3ba82',[(s*4.45,-10,119),(s*5.95,-9.18,124),(s*9,-7.6,128.1),(s*13,-5,129.8),(s*15,-3,130)],[.08,.95,.91,.7,.07])
 line('ac7857',[(0,-7.86,122.7),(s*2.6,-7.65,123),(s*5.4,-6.73,124.5)],[.13,.16,.16])
 line('8a2521',[(s*6.45,-9.63,92),(s*7,-9.86,101),(s*10,-8.12,102),(s*13.4,-5.65,102),(s*13.92,-4.65,92),(s*10,-8,91.5),(s*6.45,-9.63,92)],.17)
 line('ff945e',[(s*6.9,-9.64,93),(s*7.3,-9.92,99)],[.09,.04])

 line('e27946',[(s*5.6,-10.04,94),(s*4.72,-10.14,105),(s*4.5,-10.98,113)],.075)
 zone='arm'+d



 egg(gold,s*23,-5.15,94,.76,.32,.77)
 zone='body'
 line(rust,[(s*6,-9.3,89),(s*9,-8.2,89),(s*12,-6.2,89),(s*14,-3.65,89),(s*14.8,0,89),(s*14,4,89)],.81)
 line(gold,[(s*7,-9.06,99),(s*10,-7.91,98),(s*13,-5.1,99)],.27)
 egg(gold,s*10,-8.1,98,.58,.44,.6)
zone='Chest';slot='Insignia'
egg(gold,9,-9.26,116,3.13,.74,3.13,20)
egg(hair,9,-9.77,116,2.78,.57,2.78,20)
for i in range(4):
 a=i*pi/2
 line(gold,[(9,-10.4,116),(9+2.7*sin(a),-10.45,116+2.7*cos(a))],[.74,.05])
egg(ivory,9,-10.9,116,.56,.26,.56)
zone='Head';slot='Cabelo'
egg(hair,0,2,149.7,11.44,10.23,11.33,24)
egg(hair,0,4,144,10.45,7.2,9.8,20)
def lock(P,w,c=hair):
 p=list(map(Vector,P));rows=[]
 for j in range(14):
  t=j/13;u=1-t
  pt=p[0]*u**3+3*p[1]*t*u*u+3*p[2]*u*t*t+p[3]*t**3
  tangent=((p[1]-p[0])*u*u+2*(p[2]-p[1])*u*t+(p[3]-p[2])*t*t).normalized()
  side=tangent.cross(Vector((0,1,0))).normalized()
  out=tangent.cross(side)
  width=w*(.39*u+sin(pi*t)**.78*(1-.41*t))+.021
  rows.append([pt+width*(side*cos(a*pi/6)+out*.58*sin(a*pi/6)) for a in range(12)])
 rings(c,rows,12)
for s in [-1,1]:
 for j,(z,x,h) in enumerate([(159,13.6,151),(155,15.6,144),(150,12.4,140),(146,11.8,136)]):
  y=-2+j*1.71
  lock([(s*4,y,z),(s*11,y-2,z-2),(s*10,y-1,h-1.4),(s*(x+.55*s),y,h+s*.76)],2.77,'2e3453' if j<2 else hair)
 lock([(s*8,2,145),(s*11,4,140),(s*9,3,136),(s*9.25,2,132.9)],1.65)
 lock([(s*6,-5,154),(s*10,-7,150),(s*10,-5,144),(s*8.35,-5,138)],1.64)
 lock([(s*7,-3,153),(s*13,-4,146),(s*9,-3,142),(s*11.8,-3,140)],1.49,'323859')
lock([(3,-4,158),(-4,-9,161),(-9,-8,152),(-12,-5,155)],2.06,'3d4367')
lock([(2,-5,157),(-6,-9,156),(-12,-6,149),(-10,-5,141)],2.32,'323858')
lock([(2,-6,157),(-3,-11,154),(-9,-9,148),(-7,-8,143)],1.92,'3c4265')
lock([(3,-6,158),(-1,-11,154),(-4,-10,149),(.24,-10.2,142.32)],2.16,'303556')
lock([(3,-6,158),(4,-10,151),(1,-10,147),(-.28,-10.6,145)],1.23,'414767')
lock([(3,-6,158),(5,-10,156),(5,-9,149),(8.1,-7,145.1)],1.65,'343958')
lock([(3,-5,158),(9,-7,156),(8,-8,147),(12,-5,148)],1.82,'414664')
lock([(2,-2,159),(2,-2,165.4),(-4,-2,167.9),(-8,-2,163)],1.05,'373d60')
lock([(2,-1,159),(3,-1,163),(5,-1,164),(6,-1,163)],.58)

lock([(-3,-7,157),(-9,-9,154),(-12,-6,147),(-14,-4,148)],.78,'424964')
lock([(2,-7,157),(-4,-11,153),(-5,-10,149),(-1,-11,144)],.51,'525677')
lock([(2,-6,157),(6,-10,152),(4,-10,150),(6,-9,148)],.63,'292b43')
lock([(6,-4,156),(11,-6,152),(10,-5,148),(14,-4,147)],1.06,'393d60')
lock([(6,-5,156),(12,-7,152),(10,-5,144),(12,-4,142)],.68,'454c6f')
lock([(-6,-5,154),(-11,-6,151),(-11,-4,142),(-9.6,-5,139)],.76,'474d6c')
slot='Presilha'
line('e35b25',[(6,-10,150),(9,-8.5,152)],.54)
for i in range(3):egg(gold,6.4+i,-10.26+i*.5,150.32+.66*i,.24,.22,.24,8)
slot='Cabelo';zone='Head'
# Secondary wisps
slot='Cabelo'
for s in (-1,1):
 lock([(s*5,-6,155),(s*8,-9,151),(s*9,-7,143),(s*7.6,-6,140)],.73,'434564')
 lock([(s*5,1,158),(s*9,1,153),(s*13,2,149),(s*13.8,2,152)],1.37,'393f60')
 lock([(s*5,4,153),(s*11,5,147),(s*10,6,142),(s*13,7,141)],1.95)
for k,col in enumerate(['303448','93412d','e3c893','4b3032','314e56','835560','483563','724333','b9c9da','b95829']):
 slot='Hair%02d'%k
 def tone(f):return ''.join('%02x'%min(255,int(int(col[a:a+2],16)*f)) for a in (0,2,4))
 def tuft(a,q,r,t,w,f=1):lock([a,q,r,t],w,tone(f))
 egg(tone(.84),0,1.4,150,10.83,9.6,10.91,20)
 egg(tone(.77),0,4,144,10.1,6.72,9.43,16)
 for s in [-1,1]:
  for j in range(3):
   l=[140,134,140,145,132,139,137,144,138,141][k]
   tuft((s*5,-3+j*3,156),(s*12,-5+j*3,152),(s*10,-6+j*4,l+2),(s*(8.4+j*.96),-5+j*5,l-j*1.55),1.8+j*.29,1.12-j*.11)
  if k in [1,4,6]:
   for j in range(4):
    h=[134,120,130][[1,4,6].index(k)]
    tuft((s*5,4,154),(s*12,7,147),(s*(9-j*2),9,h+2),(s*(12-j*3),8,h+2*cos(j*2)),3.2,.96-j*.06)
  if k in [0,5,9]:
   for j in range(4):
    tuft((s*4,-2+j*2,157-j*2),(s*10,-4+j,156-j*2),(s*11,-3+j,145-j),(s*(15+j%2),-3+j*2,149-j*3+(5 if k==9 else 0)),2.48,1.14-.06*j)
 if k in [2,6]:
  for s in ([1] if k==2 else [-1,1]):
   x=s*(6 if k==2 else 9)
   egg(gold,x,5,158,3.5,3.6,3.5)
   if k==6:egg(col,x,5,160.8,5.38,5,5)
   for j in range(6):
    tuft((x,5,158),(x+s*(6+j*.75),7,167-j*.55),(x+s*8,10,154-j),(x+s*(6+j),9,137+j*2 if k==2 else 161-j),2.09,1.24-j*.075)
 if k==8:
  for j in range(9):
   egg(tone(1-j*.026),7+j*.69+(-1)**j*.95,7-j*.65,151-2.8*j,3.8-.18*j,3.46-.14*j,3.48)
  egg(rust,13,2,126,2,2,1.2)
  tuft((13,2,126),(14,3,124),(16,3,119),(17,4,116),2)
 if k==3:
  for j in range(27):
   a=2.4*j;r=9.5*(j/27)**.5
   egg(tone(1+.14*cos(a)),r*sin(a),r*cos(a),158.5-r*.76,3.3,3.6,3.95,10)
 elif k==7:
  for j in range(9):
   x=(j-4)*1.54
   tuft((x,-6,149+abs(x)*.36),(x+1,-11,154),(x-4,-6,165-abs(x)*.82),(x-6,2,158-abs(x)),2.46,1.25-j*.05)
 elif k in [1,6]:
  for j in range(9):
   x=(j-4)*1.94
   tuft((x*.45,-4,158),(x,-9,155),(x,-10,151),(x+.67,-9.4,147.3+cos(j*2)),1.7,1+.13*sin(j))
 elif k in [2,4,8]:
  for s in [-1,1]:
   for j in range(4):
    tuft((s*1,-4,158),(s*(2+j),-11,158),(s*(3+j*2),-10,149),(s*(5+j*2),-8,146+j%2*3),1.62,1.2-j*.09)
 else:
  for j in range(7):
   x=(j-3)*2.35
   tuft((4 if k==0 else -4,-4,158),(x,-10,157),(x,-10,151),(x+(-3 if k==0 else 2),-9,145+3*cos(j*2)),1.81,1+.14*sin(j))
  for j in range(3 if k==9 else 1):
   tuft((0,0,158),(0,-2,164),(4,-3,164),(8-j*6,-1,162+j*1.65),.97+j*.14,1.1)
# Layered masculine cuts. Keep the lowest nape clear of every collar.
for k,col in enumerate(['284b41','d1daec','869fb5','232337','893625','dda255','433559','396080','874c36','222838','65657a'],10):
 slot='Hair%02d'%k
 def hue(f):return ''.join('%02x'%min(255,int(int(col[i:i+2],16)*f)) for i in (0,2,4))
 def strand(a,b,c,d,w,f=1):lock([a,b,c,d],w,hue(f))
 egg(hue(.8),0,1.35,150,10.76,9.71,10.83,22)
 egg(hue(.69),0,4,144.8,9.74,6.93,9.05,18)
 if k in [10,11,13]:
  for s in [-1,1]:
   for j in range(5):
    z=159-j*3.38
    tip=[155,152,145,141,137][j]+sin(j*4+s)
    x=[12,14.1,15.5,14,11][j]-(2.9 if k==13 else 0)
    strand((s*5,-1,z-1),(s*10,-3,z+1),(s*10,-3,tip-2),(s*x,-3+j*.47,tip+1),2.18,1.22-j*.09)
   if k==10:
    for j in range(4):
     strand((s*1,1,158),(s*4,-1,161),(s*(6+j),-2,160),(s*(6+2.24*j),-2,165-j*2.6),2.3,1.1+.19*sin(j))
   if k==11:
    for j in range(4):
     strand((0,1,157),(s*6,0,161),(s*7,-1,158),(s*(4+3*j),-2,164.5-j*2.6),2.3,1.1-.074*j)
 for s in [-1,1]:
  for j in range(4):
   y=-4+3.17*j
   curl=[13,12,11,10.4,11,14,12,14,11,11,12][k-10]
   end=141+cos(j+2*k)*2+(4 if k in [12,14,19] else 0)
   strand((s*5,y,156),(s*11,y-2,154),(s*11.8,y-1,end-1),(s*(curl-.65*j),y+1,end+2*j),2.1+.32*sin(j+2),1.08-.09*j)
  strand((s*7,-4,153),(s*9.5,-6,149),(s*10,-5,144),(s*8.35,-5,139.4),1.21,.98)
  for j in range(3):
   strand((s*(8-j*2),7,151),(s*(10-j*2),9,144),(s*(9-j*2),8,139),(s*(10-j*3),7,135+sin(k+j)),2.32,.78+j*.07)
 # Alternating crown clumps.
 for j in range(12):
  a=2*pi*j/12+.14*k
  x,y=sin(a),cos(a)
  r=10.8+sin(j*4.7)*1.35
  h=156+2.7*cos(j*2.3)
  if k in (10,11,15,17):
   strand((2*x,y,157),(9*x,7*y,161),(11*x,10*y,h-4),(r*x*1.23,r*y,h+(5 if k==15 else 0)),2.72,.96+.22*sin(j*2.25))
  else:
   strand((x,y,158),(6*x,6*y,161),(10*x,9*y,156),(11*x,9*y,151),2.31,.93+.14*sin(2*j))
 if k in [12,14,19]:
  for j in range(-5,6):
   x=j*1.64
   h=165-abs(j)*1.19+1.52*sin(j*2)
   dx=4 if k==14 else -2 if k==19 else 1
   strand((x,-7,149+abs(j)*.66),(x+dx,-10,156),(x*1.2+dx,-5,h),(x*1.44+dx,4,h+(3 if k==12 else -4)),2.04,1.12+.14*cos(j*4))
  if k==19:strand((1,-5,157),(-7,-12,156),(-8,-9,148),(-6,-9,145),1.78,1.18)
 elif k==10:
  for j in range(-5,6):
   x=j*1.92
   z=146.6+3.24*sin(5*j)
   strand((x*.46,-4,156),(x-4,-11,158),(x+3,-11,149),(x-2,-9.4,z),1.87,1.05+.27*sin(j*2))
  for j in range(9):
   a=j*2.41
   strand((0,1,157),(4*sin(a),3*cos(a),162),(8*sin(a),6*cos(a),164),(10*sin(a)+1,7*cos(a),161+2*sin(a)),1.95,1.12+.24*sin(j))
 else:
  pivot={11:-1,13:5,15:-4,16:0,17:2,18:-6,20:-2}[k]
  for j in range(-5,6):
   x=j*1.77
   bend=(x-pivot)*.5
   z=146.7+2.06*sin(4*j+k)
   if k==13:z=144.5+abs(j)*.88+1.55*cos(j*3)
   if k==16:z=146+abs(j)*.6
   if k==18:z=149+sin(j)
   strand((pivot*.76,-4,157),(pivot+bend,-10,158),(x-bend*.89,-10.85,151),(x,-9.34+abs(j)*.34,z),1.44+.44*cos(j*2.5),1.02+.2*sin(j*4))
  if k in (11,13,16,17):
   for s in (-1,1):
    strand((s*4,-5,157),(s*10,-8,155),(s*10,-6,147),(s*11,-5,143),1.47,1.27)
 if k in [15,17,20]:
  for j in range(3):
   strand((0,0,158),(2,0,162),(4-j*5,-1,166),(7-j*6,-2,164+j),1.45,1.15)

# Independent tops, bottoms and shoes
sets=[
 ('184451','233044','f6d296','583029',86,15,31),
 ('f2e7cb','192633','c54237','332535',84,52,12),
 ('254d88','253856','83e5ef','e0e7e9',111,42,16),
 ('46735c','534030','f3cc7a','673f2b',100,22,26),
 ('6a3247','272439','ffbf6e','412639',87,18,21),
 ('e1ac40','304050','fff2d2','263745',91,54,15),
 ('373448','21223b','ae93e6','252038',84,12,23),
 ('f0ede1','336f80','dd7348','974532',108,45,12),
 ('804328','443332','f8ce85','36232a',97,18,28),
 ('cce4ed','273756','4572b0','52638a',86,15,22),
 ('213850','101c32','ec7844','382739',86,14,26),
 ('9c273e','272d4e','f7e5b5','fff1dc',86,51,14),
 ('355e63','1f3240','ffc553','503634',104,18,28),
 ('624634','30273c','edc289','442839',88,15,22),
 ('f4efde','284375','b1382a','3a3047',110,49,13),
 ('333041','171c31','b79a57','382a39',83,14,29)]
for k,(cloth,pants,trim,leather,cuff,hem,top) in enumerate(sets):
 slot='Top%02d'%k;zone='body'
 tail=[80,87,84,82,79,84,88,85,85,81,81,85,79,86,84,83][k]
 core(cloth,[(tail,16.2,10.1),(tail+2,16,10),(92,12.54,8.45),(97,13.1,8.48),(99,12.51,8.21),(104,12.42,8.15),(115,14.67,9.22),(121,15.95,8.41),(125,12.4,6.94),(126.2,5.45,5.14)])
 core(trim,[(tail,16.39,10.22),(tail+1,16.39,10.22)])
 if k in (0,3,4,8):
  core(leather,[(89,14.5,9.44),(93,13.5,9.12)])
  egg(gold,0,-9.44,91,2.74,.72,2.23)
  egg(pants,0,-9.99,91,1.8,.44,1.4)
 if k in (0,4,6,9):
  core(cloth,[(123,8,6.4),(129,6.4,6.1)])
  core(trim,[(128.5,6.6,6.25),(129.44,6.74,6.4)])
 if k in (0,3,6,8):
  for a in [-1,1]:
   pts=[(11,-6.88,124),(8,-9.13,118),(4,-9.57,111),(0,-8.85,105),(-6,-8.36,97),(-10,-7,92)]
   line(leather if k in (3,8) else pants,[(x+a*.48,y,z) for x,y,z in pts],1.28)
  line(trim,[(x+.87,y-1.17,z) for x,y,z in pts],.21)
  egg(gold,6,-10.48,115,1.96,.58,1.96)
  egg(cloth,6,-10.99,115,1.23,.35,1.23)
 if k in (2,5,7,9):
  line(pants,[(0,-9.98,tail),(0,-8.89,97),(0,-8.55,105),(0,-9.6,115),(0,-8.8,122),(0,-5.9,126)],.45)
  egg(gold,0,-9.47,121,.68,.46,1.4)
 if k in (1,4,7):
  for s in (-1,1):
   line(pants,[(s*6,-4,125),(s*5,-8,121),(0,-9.66,113)],[1,1.56,.6])
   line(trim,[(s*6,-5,125),(s*5,-9.33,121),(0,-10.37,113)],.31)
  egg(trim,0,-10,114,1.7,.81,1.78)
  line(trim,[(0,-10,113),(-.51,-9.56,108),(-1.32,-9.1,104)],[.9,1.39,.15])
 if k in (3,5,9):
  egg(pants,0,6,119,16,7,12)
  for s in [-1,1]:
   line(trim,[(s*4,-9,119),(s*10,-5.7,126),(s*15,-2,127),(s*14,5,124)],[.36,2.21,2.57,2.8])
 if k in (2,5,8):
  for s in [-1,1]:
   line(pants,[(s*4,-8.65,96),(s*7,-7.69,99),(s*10,-6.21,102)],.54)
 # Individual lapels, plackets, sash and scarf.
 if k in [1,4,7]:
  for s in (-1,1):
   line(ivory if k!=4 else trim,[(s*5,-4.8,126),(s*7,-7.86,122),(s*4.4,-9.62,117)],[.58,2.36,.08])
   line(pants,[(s*8,-7.98,116),(s*8,-7.55,112),(s*10,-6.6,111),(s*12,-5.66,112),(s*12,-5.95,116)],.16)
   line(pants,[(s*8,-8,116),(s*10,-7.11,115.7),(s*12,-6.11,116)],.24)
  for z in [100,105,109]: egg(gold,0,-8.83,z,.43,.38,.43,8)
 if k in (3,5,9):
  core(trim,[(121,7.6,8.7),(123,9.66,9.2),(125,9.4,8.3),(126.1,8.4,7.3)])
  for s in (-1,1):
   line(ivory,[(s*6,-8,124),(s*5.68,-9.55,118),(s*4.86,-9.33,110)],.31)
   egg(pants,s*4.86,-9.38,110,.49,.51,.84,8)
  if k==9:
   for j in range(6):
    a=j*pi/3
    line(ivory,[(9,-8.25,114),(9+2.5*sin(a),-8.25+1.46*sin(a),114+2.5*cos(a))],.22)
 if k==8:
  core(ivory,[(123,8,6.9),(126,6,5.2),(127,5.6,5.1)])
 if k in (0,4,6):
  for s in [-1,1]:
   line(trim,[(s*6,-5.2,125),(s*3.7,-8,123),(0,-9.21,119)],.38)
  egg(gold,0,-9.47,118,1.38,.57,1.42)
  egg('39c9bc',0,-10,118,.87,.34,.95)
 if k==2:
  for s in [-1,1]:
   line(trim,[(0,-9.43,111),(s*6,-8.94,114),(s*12,-6.2,118)],[.4,.89,.2])
 if k==6:
  for z in [124,120,116,112]:
   for s in [-1,1]:egg(trim,s*3.61,-9.24 if z<122 else -7.28,z,.47,.54,.47,8)
 # Tailoring, front panel and contrasting welt seams.
 def piping(c,pts,w=.21):line(c,pts,w,6)
 def chest(x,z):
  anchors=[(tail,16.2,10.1),(tail+2,16,10),(92,12.54,8.45),(97,13.1,8.48),(99,12.51,8.21),(104,12.42,8.15),(115,14.67,9.22),(121,15.95,8.41),(125,12.4,6.94),(126.2,5.45,5.14)]
  for (a,u,v),(b,U,W) in zip(anchors,anchors[1:]):
   if z<=b:
    t=(z-a)/(b-a)
    return (x,-(v+t*(W-v))*max(0,1-(x/(u+t*(U-u)))**2)**.5-.075,z)
 for s in [-1,1]:
  piping(pants,[chest(s*x,z) for x,z in [(12,tail+1),(10,92),(9.9,97),(9.6,99),(9.55,104),(11.9,115),(13,121),(9,125)]],.18)
  piping(trim,[chest(s*x,z) for x,z in [(9,124.9),(11,122),(12.1,119)]],.28)
  for j in [0,1]:
   piping(pants,[chest(s*x,z+j*2) for x,z in [(11,95),(8,94.3),(6,94.6)]],[.24,.14,.015])
 if k>=10:
  # high collared traveller, varsity, wrap tunic, flight jacket, sailor, sentry
  if k in (10,13,15):
   core(pants,[(123,8.1,6.6),(128,7.15,6.38),(129.6,7,6.35)])
   core(trim,[(128.3,7.25,6.57),(129,7.25,6.57)])
  if k in (11,14):
   for s in (-1,1):
    piping(pants,[chest(s*x,z) for x,z in [(7,125),(6,122),(4,119),(0,114)]],1.33)
    piping(trim,[(x,y-1.32,z) for x,y,z in [chest(s*x,z) for x,z in [(7,125),(6,122),(4,119),(0,114)]]],.27)
  if k in (10,11,13,15):
   for s in (-1,1):
    piping(pants,[chest(s*1.2,z) for z in [tail,tail+2,92,97,99,104,115,121,125]],.54)
    for z in range(97,119,6):
     x,y,_=chest(s*1.25,z)
     egg(trim,x,y-.4,z,.53,.29,.53,8)
  if k in (12,14):
   core(pants,[(87,15.7,10.04),(90,14.7,9.77),(93,13.6,9.38)])
   if k==12:
    for s in [-1,1]:
     piping(pants,[chest(s*x,z) for x,z in [(6,125),(5,121),(2,115),(-1,109),(-5,99),(-9,93)]],1.08)
   else:
    for s in [-1,1]:piping(trim,[(0,-10,115),(s*1,-10,111),(s*2.7,-9.3,104)],[1.2,1.7,.09])
  if k in (10,12,13,15):
   for s in [-1,1]:
    piping(leather,[chest(s*x,z) for x,z in [(4,98),(7,99),(10,101)]],.76)
    x,y,z=chest(s*7,99)
    egg(trim,x,y-.72,z,.56,.32,.52)
  if k in (10,13,14):
   core(trim,[(121.5,9.8,9.6),(124,10,8.76),(126.7,8.7,7.6)])
   line(trim,[(-7,-6,126),(-7,-9,120),(-9,-9,112),(-7,-9,108)],[1.75,2.31,2.12,.26])
  x,y,z=chest(8,114)
  egg(trim,x,y,z,2.22,1.16,2.22)
  egg(pants,x,y-.86,z,1.78,.87,1.78)
  for a in range(4):
   piping(trim,[(x,y-1.78,z),(x+1.66*cos(a*pi/2),y-1.63,z+1.66*sin(a*pi/2))],[.55,.055])

 slot='Leg%02d'%k;zone='body'
 core(pants,[(76,13.6,8.28),(79,14,8.35),(85,13.55,8.26),(89,12.8,7.85),(91,12.22,7.7)])
 for s,d in [(1,'.L'),(-1,'.R')]:
  slot='Top%02d'%k;zone='arm'+d
  def axis(z):return s*(14+(121-z)*.222)
  width=5.8 if k in [1,4,5,9] else 4.4
  loft(cloth,[(axis(z),min(0,(z-112)*.055),z,r,r) for z,r in [(cuff,4.55),(cuff+2,5.3),(cuff+4,width+.69),(cuff+6,width),(cuff+8,width+.26)]+[(z,r) for z,r in [(97,5.53),(99,5.71),(101,5.39),(102,5.23),(104,5.31),(106,5.48),(109,5.37),(114,5.53)] if z>cuff+8]+[(120,5.58),(123,4.93),(124.97,3.4)]])
  for z,r in [(cuff,5.56),(cuff+1.7,5.8)]:
   loft(trim if z==cuff else pants,[(axis(h),min(0,(h-112)*.055),h,r,r) for h in [z,z+1.55]])
  if k in [3,8]:
   loft(leather,[(axis(z),-1.83,z,r,r) for z,r in [(83,2.86),(89,3.61),(94,3.96)]])
  slot='Leg%02d'%k;zone='leg'+d
  def legx(z):return s*(11.6-z*.052)
  rows=[(hem,6.22),(hem+2,6.61),(hem+4,6.2)]+[(z,w) for z,w in [(33,6.25),(42,5.65),(46,5.98),(48,5.63),(51,6.23),(59,6.78),(69,7.44),(79,7.11),(84,6.6)] if z>hem+4]
  loft(pants,[(legx(z),-.56,z,w,w+.54) for z,w in rows])
  loft(trim if k in [1,2,5,7] else leather,[(legx(z),-.56,z,6.72,7.39) for z in [hem,hem+1.85]])
  if k in (1,2,5,7,11,14):
   loft(ivory,[(s*10.7,.25,z,r,r+.52) for z,r in [(10,3.4),(22,4.5),(27,4.98)]])
   loft(cloth,[(s*10.7,0,z,5.11,5.64) for z in [25,26.5]])
  if k in [2,6,9,11,14,15]:
   line(trim,[(legx(z)+s*(w-.77),-3.83,z) for z,w in rows],.32)
  if k in [0,3,8,10,13,15]:
   egg(leather,s*14,-3.67,73,3.53,4.09,6.14)
   egg(trim,s*14,-7.64,74,.58,.26,.58)
  if k in (0,4,6):
   line(trim,[(legx(z)+s*w*.74,-.56-r*.71,z) for z,w,r in [(hem+2,6.63,7.22),(32,6.3,6.94),(47,5.98,6.65),(59,6.88,7.4),(69,7.45,7.99)]],.23)
  if hem<42:
   for zz in (44,50):
    line(leather,[(legx(zz)+s*a,-.56-y,zz+h) for a,y,h in [(4.7,4.32,.8),(2.4,6.32,0),(-1.5,6.66,-.5)]],[.26,.26,.04])
  if k in (3,6,10,13,15):
   loft(leather,[(legx(z),-.56,z,7.13,7.71) for z in (59,61)])
   egg(trim,s*12.85,-6.76,60,1,.65,1)
  slot='Shoe%02d'%k
  x=s*11
  top=max(top,14)
  loft(ink,[(x,-4,z,5.29,10.48) for z in [0,1.76]])
  loft(trim,[(x,-4,z,5.34,10.52) for z in [1.65,2.61]])
  w=5.31+(top-12)*.101
  loft(leather,[(x,y,z,a,r) for y,z,a,r in [(-4,2.51,5.28,10.37),(-4,5.6,5.08,10.2),(-3.2,7.62,4.76,9.28),(-1,10,4.75,6.42),(-.6,top,w,w+.69)]])
  for z in range(13,top-1,3):
   r=4.75+(w-4.75)*(z-10)/(top-10)
   for side in [-1,1]:line(trim,[(x+side*2.5,-r-.78,z),(x,-r-1.53,z+1),(x-side*2.5,-r-.96,z+2)],.174,6)
  loft(trim,[(x,-.6,z,w+.23,w+1.26) for z in [top-1.44,top+.13]])
  for j in range(3):
   z=7.62+j*1.23;y=-11.8+2.36*j
   line(ivory,[(x-2.44,y+.58,z),(x,y-1.15,z+.37),(x+2.44,y+.58,z)],.24)

def weights(zone,z):
 if zone.startswith('arm'):chain=['Hand','Forearm','Arm','Clavicle'];cuts=[(82,2),(102,4),(122,4)]
 elif zone.startswith('leg'):chain=['Foot','Shin','Thigh','Hips'];cuts=[(9,3),(47,4),(81,5)]
 elif zone=='body':chain=['Hips','Spine','Chest','Neck'];cuts=[(90,6),(105,6),(127,2)]
 else:return [(zone,1)]
 if zone!='body':chain=[n+zone[-2:] for n in chain]
 for i,(h,r) in enumerate(cuts):
  if z<=h-r:return [(chain[i],1)]
  if z<h+r:
   a=(z-h+r)/(2*r)
   return [(chain[i],1-a),(chain[i+1],a)]
 return [(chain[-1],1)]
for name,(verts,faces) in parts.items():
 m=bpy.data.meshes.new(name)
 for v,part in verts:
  if part=='Head':
   v.x*=1.135
   v.y*=1.11
   v.z=131.94+(v.z-132)*1.04
  elif part.startswith('arm') and name=='Jaqueta':
   if 95<v.z<105:v.z+=.32*(abs(v.x)-20)*math.sin(pi*(v.z-95)/10)
   v.x+=math.copysign(.61*math.sin(max(0,min(1,(v.z-92)/30))*pi),v.x)
   if v.z<108:v.z-=min(3.,(108-v.z)*.23)
  if name.startswith('Leg') and v.z<36:
   sign=1 if v.x>0 else -1
   t=max(0,min(1,(v.z-9)/26))
   dx=v.x-sign*(11.6-v.z*.052)
   dy=v.y+.56
   limit=3.62+2.14*t
   dist=math.hypot(dx,dy)
   if dist>limit:
    v.x=sign*(11-.62*t)+dx*limit/dist
    v.y=-.12+dy*limit/dist
  if name.startswith('Leg') and v.z>77:
   t=min(1,(v.z-77)/5)
   v.x*=1-.075*t
   v.y*=1-.006*t
  if name=='Botas' and v.z>10: v.x=(11 if v.x>0 else -11)+(v.x-(11 if v.x>0 else -11))*1.21;v.y*=1.26
  if name.startswith('Hair') and v.z<135:v.z=135+(v.z-135)*.22
  if name=='Jaqueta' and part=='body' and v.z<97:v.z-=(97-v.z)*.18
 m.from_pydata([v*.01 for v,_ in verts],[],[f for f,_ in faces])
 assert not m.validate()
 ob=bpy.data.objects.new(name,m);sc.collection.objects.link(ob)
 colors=list(dict.fromkeys(c for _,c in faces))
 for c in colors:m.materials.append(mat(c))
 for poly,(_,c) in zip(m.polygons,faces):
  poly.material_index=colors.index(c);poly.use_smooth=len(poly.vertices)==4
 for i,(v,z) in enumerate(verts):
  for n,a in weights(z,v.z):
   (ob.vertex_groups.get(n) or ob.vertex_groups.new(name=n)).add([i],a,'REPLACE')
 if name=='Corpo':
  ob.shape_key_add(name='Base')
  fit=ob.shape_key_add(name='Fit')
  feet=ob.shape_key_add(name='Shoes')
  calf=ob.shape_key_add(name='Calf')
  for i,(v,part) in enumerate(verts):
   x,y,z=v
   sign=1 if x>=0 else -1
   if part=='body' and z<=125:fit.data[i].co=Vector((x*.81,y*.82,z))*.01
   if part.startswith('arm') and z>=104:
    r=.68 if z>=113 else .94
    center=sign*(14+(121-z)*.222)
    fit.data[i].co=Vector((center+(x-center)*r,y*r,z))*.01
   if part.startswith('leg'):
    if z>70:fit.data[i].co=Vector((x*.86,y*.72,z))*.01
    if z<=10:feet.data[i].co=Vector((sign*11+(x-sign*11)*.72,(y+3)*.72-3,5+(z-5)*.64))*.01
    if z<=39 and z>10:calf.data[i].co=Vector((sign*10.7+(x-sign*10.7)*.78,y*.68,z))*.01
 ob.parent=rig
 ob.modifiers.new('Rig','ARMATURE').object=rig
 ob.select_set(True)
rig.select_set(True)
rig.show_in_front=False
import bpy
for ob in bpy.context.scene.objects:
 if ob.type=='MESH':
  for m in ob.data.materials:
   m.use_nodes=True
   bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
   bs.inputs['Base Color'].default_value=m.diffuse_color
   bs.inputs['Roughness'].default_value=.85
   bs.inputs['Specular IOR Level'].default_value=.16
# One vertex-color material per mesh, shared across the wardrobe.
palette=mat('ffffff')
palette.use_nodes=True
shader=next(n for n in palette.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
shader.inputs['Roughness'].default_value=.88
shader.inputs['Specular IOR Level'].default_value=.14
vc=palette.node_tree.nodes.new('ShaderNodeVertexColor')
vc.layer_name='Tinta'
palette.node_tree.links.new(vc.outputs['Color'],shader.inputs['Base Color'])
for ob in sc.objects:
 if ob.type!='MESH':continue
 m=ob.data
 attr=m.color_attributes.new(name='Tinta',type='BYTE_COLOR',domain='CORNER')
 for p in m.polygons:
  col=m.materials[p.material_index].diffuse_color
  for k in p.loop_indices:attr.data[k].color=col
 m.materials.clear()
 m.materials.append(palette)
bpy.ops.export_scene.gltf(filepath=str(root+'world/avatar/Ari.glb'),use_active_scene=True,export_animations=False,export_format='GLB')
for ob in sc.objects:
 if ob.name in ('Olhar1','Olhar2','Iris1','Iris2') or ob.name.startswith(('Hair','Top','Leg','Shoe','CabeloCurto')) or (ob.name.startswith('Expressao') and ob.name!='Expressao0'):
  ob.hide_set(True)
  ob.hide_render=True
bpy.ops.object.select_all(action='DESELECT')
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  area.spaces.active.shading.color_type='VERTEX'
  area.spaces.active.region_3d.view_distance=2.65
  area.spaces.active.region_3d.view_location=(0,0,.84)
  area.spaces.active.region_3d.view_rotation=(.7071,.7071,0,0)
bpy.ops.wm.save_as_mainfile(filepath='C:/Poke3DS/blender/projects/Ari.blend',copy=True)
print('ARI',len(parts),sum(len(a) for a,g in parts.values()),len(bones))
