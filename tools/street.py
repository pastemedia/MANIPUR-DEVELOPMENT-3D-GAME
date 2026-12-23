"""Generate compact, batched meshes for Godot, in metres. +Z is street-facing."""
import random as R,struct,math as M,numpy as np
from functools import lru_cache
from math import sin,cos,pi
R.seed(716)
rows=[]
tag=0
@lru_cache(None)
def rgb(h):return tuple(bytes.fromhex(h))
def tri(a,b,c,h,k=0):
 col=rgb(h)
 for p in (a,b,c):rows.append((*p,*col,k,tag))
def face(a,b,c,d,h,k=0):
 tri(a,b,c,h,k);tri(c,d,a,h,k)
def box(x,y,z,w,h,d,c,k=0,angle=0):
 a=cos(angle);b=sin(angle)
 corners=[(x+u*a-v*b,y+t,z+u*b+v*a) for t in (-h/2,h/2) for u,v in [(-w/2,-d/2),(-w/2,d/2),(w/2,d/2),(w/2,-d/2)]]
 for ids in [(0,1,2,3),(7,6,5,4),(1,5,6,2),(3,7,4,0),(0,4,5,1),(2,6,7,3)]:
  face(*(corners[i] for i in ids),c,k)
def lathe(x,y,z,profile,c,n=16,k=0,sx=1,sz=1,axis=False):
 rings=[]
 for t,r in profile:
  pts=[]
  for j in range(n):
   a=j*2*pi/n
   u,v=r*cos(a)*sx,r*sin(a)*sz
   pts.append((x+t,y+u,z+v) if axis else (x+u,y+t,z+v))
  if rings:
   for j in range(n):face(rings[-1][j-1],pts[j-1],pts[j],rings[-1][j],c,k)
  rings.append(pts)
def ball(x,y,z,w,h,d,c,n=9,k=0):
 lathe(x,y,z,[(h*sin(a),cos(a)) for a in [-pi/2,-.75,0,.78,pi/2]],c,n,k,w,d)
def pole(x,y,z,r,h,c,k=0,n=8):
 lathe(x,y,z,[(0,r),(h,r),(h,0)],c,n,k)
def beam(a,b,r,c):
 # Slender suspension cables and braces between two points.
 x,y,z=a;u,v,w=b
 face((x,y-r,z),(x,y+r,z),(u,v+r,w),(u,v-r,w),c)
def save(name):
 a=np.array(rows,np.float32)
 pos=a[:,:3].reshape((-1,3,3))
 normal=np.cross(pos[:,1]-pos[:,0],pos[:,2]-pos[:,0])
 # Box winding points inwards. Use face normals corrected by the shader for two-sided triangles.
 normal/=np.maximum(.000001,np.linalg.norm(normal,axis=1,keepdims=True))
 with open('art/street/'+name+'.meshbin','wb') as f:
  f.write(struct.pack('<I',len(a)))
  for v in [a[:,:3],(-normal).repeat(3,axis=0),np.column_stack((a[:,3:6]/255,np.ones(len(a)))),a[:,6:]]:f.write(v.astype('<f4').tobytes())
 print(name,len(a)//3)
 rows.clear()
iv='eee1bf'; white='f7f4e7'; stone='c6b291'; red='a64632'; brick='bd6544'; gold='e4ae45'; metal='344449'; glass='365668'; black='1a2428'; wood='6d4029'
def tree(x,z,s=1):
 pole(x,0,z,.19*s,4*s,'6b5140')
 for j in range(9):
  a=j*2.38
  t=R.uniform(.6,1.45)*s
  ball(x+cos(a)*t,(4.7+j*.25)*s,z+sin(a)*t,1.66*s,1.76*s,1.65*s,R.choice(['2a5436','387343','47723d','638338','638746','49723a']),7,5)
def window(x,y,z,w,h):
 box(x,y,z,w+.21,h+.22,.18,white)
 box(x,y,z+.105,w,h,.09,glass,1)
 box(x,y,z+.169,.075,h,.067,metal)
 box(x,y+h*.24,z+.17,w,.055,.045,metal)
 box(x,y-h*.5-.11,z,w+.37,.12,.65,stone)
def shop(x,z,stories,c,accent,width=7.7):
 h=stories*3.24
 box(x,h/2,z-3.8,width,h,7.6,c,4)
 for j in range(1,stories):
  if j==stories-1 and abs(x)<58:
   y=j*3.24
   pts=[(x-width*.49,y+3.22,z+.015),(x+width*.49,y+3.22,z+.015),(x+width*.49,y+.12,z+.015),(x-width*.49,y+.12,z+.015)]
   uv=[(.051,.24),(.181,.232),(.179,.467),(.051,.465)] if x<0 else [(.182,.235),(.346,.332),(.346,.493),(.182,.467)]
   for t in (0,1,2,2,3,0):rows.append((*pts[t],255,255,255,20+uv[t][0],uv[t][1]))
   box(x,y,z,width+.14,.22,2,iv)
   continue
  y=j*3.24
  for dx in [-.265,.0,.265]:window(x+width*dx,y+1.54,z,1.35,1.89)
  box(x,y,z,width+.14,.22,2,iv)
  if j==1:
   for dx in range(-12,13):box(x+dx*width/25,y+.55,z+.88,.048,1.02,.048,metal)
   box(x,y+1.06,z+.88,width,.075,.08,metal)
 for i in range(-2,3):
  box(x+i*width/5,1.41,z,width/5-.09,2.61,.13,glass,1)
 for dx in [-.47,.47]:box(x+dx*width,1.46,z+.13,.32,2.91,.48,stone)
 box(x,2.84,z+.3,width,.58,.66,accent)
 for j in range(16):
  box(x+(j-7.5)*width/16,2.43,z+1.03,width/16,.097,1.95,accent if j%2 else iv)
  box(x+(j-7.5)*width/16,2.25,z+1.92,width/16,.34,.1,accent if j%2 else iv)
 box(x,h,z-3.8,width+.48,.31,8.28,accent)
 box(x,h+.4,z,width,.52,.22,c)
 pole(x+2,h,z-3,.76,1.54,metal)
 box(x-1.9,h+.72,z-4,2.4,1.54,2.8,c)
# Boulevard, pavements, road markings, trees and lamp standards
box(0,-.18,0,360,.3,280,'717d50')
box(0,.005,15.5,180,.08,10,'464950',3)
for side in (-1,1):
 z=15.5+side*5
 box(0,.12,z+side*2,168,.24,4,'bfb4a1',6)
 box(0,.051,z-side*.39,170,.012,.09,iv)
 for x in range(-68,68,2):box(x,.17,z,1.94,.24,.23,'b79b4c' if x%4 else '3c4444')
 for x in range(-60,61,15):
  X=x+6.5;Z=z+side*.55
  pole(X,.2,Z,.10,6,'35464f')
  pole(X,.2,Z,.2,.78,black)
  box(X,6.16,Z-.6*side,.13,.14,1.4,metal)
  box(X,6.12,Z-1.37*side,.46,.16,.96,metal)
  box(X,6.02,Z-1.37*side,.39,.07,.81,'fff9cd',2)
  if side<0:tree(X+4.6+(3.8 if X>0 else -5.6),Z-2.42,.91)
for x in range(-72,72,6):
 if x not in [-6,0]:box(x,.053,15.5,3.4,.012,.1,'ffe7a9')
for j in range(10):box(-3,.055,11.46+j*.9,3.2,.014,.44,white)
box(0,.09,2,130,.24,9,'c9bda7',6)
for side in [-1,1]:
 for j in range(7):
  x=side*(20+j*7.97)
  shop(x,3+R.uniform(-.8,.3),R.randint(2,4),R.choice(['cc986d','afbaae','d8c9ae','cc7760','d1d8bb']),R.choice(['39756f','ab4e32','bf8c3a','445976']))
 for j in range(7):tree(side*(14+j*7),-12,R.uniform(1.55,2.2))
 for j in range(6):
  x=side*(15+j*7)
  box(x,1,5.27,1.94,.4,.6,wood)
  for t in [-.74,.74]:box(x+t,.57,5.27,.08,.65,.41,black)
for j in range(18):tree((j-9)*5,-24,R.uniform(.96,1.6))
for j in range(3):
 last=None
 for i in range(-95,96):
  t=i*.19
  y=22+10*j+6*sin(t+2*j)+2*sin(3*t)+1.6*sin(7*t)
  point=(i*3,y,-100-48*j)
  if last:face(last,point,(point[0],-1,point[2]),(last[0],-1,last[2]),['426554','557776','81959a'][j],7)
  last=point
for s in [-1,1]:
 for k in range(4):
  x=s*(17+k*15)
  pole(x,0,6.1,.14,9.4,wood)
  box(x,9,6.1,.19,.16,1.8,metal)
  for line in [-.64,.0,.64]:
   for j in range(12):
    def wire(t):
     return (x+s*15*t,9.11-.72*sin(pi*t),6.1+line)
    beam(wire(j/12),wire((j+1)/12),.018,black)
 for j in range(3):
  x=s*(13+5*j)
  pole(x,.2,7.66,.064,3.08,metal)
  box(x,2.55,7.66,.83,.83,.11,'1f6775')
  box(x,2.55,7.73,.68,.68,.045,iv)
  box(x,2.55,7.77,.5,.5,.044,'1f6775')
  for t in [-.135,0,.135]:box(x+t,2.56,7.8,.067,.27,.038,white)
 # Flower borders around the plaza
 for j in range(30):
  x=s*R.uniform(6,13.8);z=R.uniform(5.56,6.11)
  ball(x,.51,z,.36,.34,.36,R.choice(['4f7030','396236','6b8c34']),6,5)
  ball(x,.82,z,.119,.1,.126,R.choice(['f4b732','b83434','ff8c46']),5)
save('avenue')
# Road traffic travels on X. Wheels and limbs have independent vertex animation tags.
for i,col in enumerate(['f1ab2a','f7f7ec','a62e29','237e91','d5dadd']):
 bus=i==3
 w=7.5 if bus else 4.2
 d=2.35 if bus else 1.83
 h=2.85 if bus else 1.52
 roundness=.29
 def shell(profile,c,k=0):
  old=None
  for y,l,b,dx in profile:
   pts=[(dx+x,y,z) for x,z in [(-l,-b+.17),(-l+.21,-b),(l-.21,-b),(l,-b+.17),(l,b-.17),(l-.21,b),(-l+.21,b),(-l,b-.17)]]
   if old:
    for j in range(8):face(old[j-1],old[j],pts[j],pts[j-1],c,k)
   old=pts
  for j in range(1,7):tri(pts[0],pts[j],pts[j+1],c,k)
 shell([(.23,w*.46,d*.43,0),(.38,w*.5,d*.5,0),(.79,w*.5,d*.5,0),(.94,w*.49,d*.485,0)],col)
 l=w*.49 if bus else 1.52
 u=l if bus else 1.02
 shell([(.94,l,d*.48,-.16),(h-.08,u,d*.408,-.2)],'29485d',9)
 shell([(h-.08,u,d*.412,-.2),(h,u-.07,d*.402,-.2)],white if bus else col)
 for side in [-1,1]:
  box(0,.34,side*d*.49,w*.86,.095,.09,black)
  for j in range(-2,3) if bus else [0]:
   box(j*1.25-.23,(h+.94)/2,side*d*.45,.094,h-.92,.12,metal)
  box(.78,1.1,side*d*.525,.22,.127,.19,col)
  box(-.48,.83,side*d*.5,.23,.061,.032,metal)
  box(w*.5,.68,side*d*.31,.059,.186,.41,'fff2ce',2)
  box(-w*.5,.68,side*d*.31,.059,.183,.36,'eb3528',2)
  for ax in [-1,1]:
   xx=ax*w*.315
   radius=.46 if bus else .333
   for r,depth,paint in [(radius,.21,black),(.67*radius,.233,'99a1a1'),(.46*radius,.25,metal)]:
    # Axle on Z.
    for j in range(16):
     def wheel(q,b):
      return (xx+r*cos(q*pi/8),radius+r*sin(q*pi/8),side*(d*.46+b))
     face(wheel(j,-.11),wheel(j+1,-.11),wheel(j+1,depth-.11),wheel(j,depth-.11),paint)
     tri(wheel(j,depth-.11),wheel(j+1,depth-.11),(xx,radius,side*(d*.46+depth-.11)),paint)
 box(w*.5,.62,0,.042,.25,.66,black)
 for j in range(3):box(w*.5+.023,.56+j*.065,0,.02,.023,.57,'aeb4ad')
 for side in (-1,1):
  for ax in [-1,1]:
   xx=ax*w*.315
   radius=.46 if bus else .333
   for spoke in range(6):
    a=spoke*pi/3
    tag=xx
    ball(xx+cos(a)*.127,radius+sin(a)*.127,side*(d*.46+.145),.039,.039,.014,iv,6,13 if bus else 12)
    tag=0
 box(w*.5+.03,.42,0,.04,.16,.46,'e6c771')
 if bus:
  box(-1.8,1.39,.0,.04,.04,.04,black)
  for side in [-1,1]:
   box(0,1.27,side*1.08,7.32,.66,.19,col)
   box(0,1.18,side*1.184,7.21,.094,.012,white)
   box(-2.0,1.72,side*1.2,.92,2.14,.057,black)
   box(-2.0,2.07,side*1.24,.74,1.12,.013,glass,9)
 if not i:box(0,h+.09,0,.52,.17,.25,'ffdd77',2)
 for side in [-1,1]:
  box(-.05,.55,side*d*.501,.015,.64,.02,metal)
  box(.79,.83,side*d*.501,.19,.045,.024,'afaca6')
  box(w*.5+.019,.348,.581*side,.039,.084,.184,white,2)
  for p in range(3):box(-w*.5-.012,.634+p*.047,side*d*.31,.038,.017,.295,'ffab71',2)
  if not bus:
   box(-.2,h+.011,side*.53,1.73,.036,.04,metal)
   for t in range(5):box(1.43-.097*t,.99+.088*t,.75*side,.073,.101,.063,col)
 box(-w*.5-.038,.488,0,.039,.139,.42,'dcddcb')
 save('car'+str(i))
for i,shirt in enumerate(['ba533a','527e94','e2b239','478981','da8271','e8dfc9']):
 skin=R.choice(['bb7e51','976345','d29b72'])
 if i%2:
  tag=3
  cloth=["942e54","276c69","752a36"][i//2]
  lathe(0,.114,0,[(0,.22),(.32,.197),(.72,.174),(.85,.162)],cloth,15,0,1.,1.)
  for j in range(7):pole(0,.142+j*.028,0,.221-j*.0016,.013,["e0a94e","e9d2b4","342b4a"][j%3],0,15)
  tag=0
  for j in range(6):ball(-.05+.025*j,1.179+j*.038,.087-j*.04,.189,.056,.159,["eeb591","f9e9cb","be4773"][i//2])
 pants=R.choice(['304959','463d4d','383031'])
 lathe(0,.85,0,[(0,.157),(.16,.152),(.48,.21),(.57,.13),(.59,0)],shirt,9,0,.72,1)
 pole(0,1.4,0,.07,.12,skin)
 ball(0,1.601,0,.119,.154,.112,skin)
 ball(-.023,1.676,0,.123,.107,.124,'302621')
 ball(.112,1.59,0,.032,.029,.025,skin,6)
 for side in [-1,1]:
  ball(.105,1.621,.051*side,.011,.01,.014,"28211f",6)
  ball(-.002,1.59,.113*side,.019,.034,.018,skin,6)
 ball(.115,1.55,0,.008,.009,.031,"794135",6)
 if i%2:ball(-.128,1.625,0,.074,.091,.08,'241d1c')
 for s in [-1,1]:
  tag=s
  lathe(0,.085,.089*s,[(0,.058),(.37,.073),(.74,.098),(.84,.082)],pants,7)
  ball(.045,.077,.089*s,.128,.065,.076,black,7)
  tag=2*s
  ball(0,1.245,s*.216,.071,.148,.069,shirt)
  lathe(.009,.814,s*.23,[(0,.039),(.21,.049),(.39,.055)],skin,7)
  ball(.037,.792,s*.23,.045,.071,.043,skin,6)
  tag=0
 if i%2==0:
  box(-.118,1.08,.184,.156,.33,.17,wood)
  box(-.05,1.279,.194,.056,.35,.05,wood)
  tag=-2
  box(.03,.663,-.273,.332,.264,.12,['793c31','214d48','b6753c'][i//2])
  for u in [-1,1]:box(.034+u*.084,.805,-.27,.022,.144,.018,wood)
  tag=0
 for side in [-1,1]:
  ball(.088,1.648,side*.06,.023,.008,.025,'271912',6)
  if i%2:ball(-.004,1.558,side*.12,.014,.024,.011,gold,6)
 ball(-.073,1.62,0,.077,.125,.111,'251f1d',8)
 save('walk'+str(i))
