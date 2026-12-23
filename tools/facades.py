"""Photo-projected landmark geometry. Control points use reference pixel coordinates.
Only meshes are generated. Original photographic files remain unchanged.
See NOTICE.txt for the individual licence of each photo and its mapped mesh.
"""
from math import cos,sin,pi
import numpy as np, struct
rows=[]
def start(index,width,height,unit,origin,base):
 global site,W,H,S,X,Y
 site,W,H,S,X,Y=index,width,height,unit,origin,base
def point(u,v,d):return ((u-X)*S,.25+(Y-v)*S,d)
def face(pts,uv,shade=1.,tex=1.):
 for j in range(1,len(pts)-1):
  for i in [0,j,j+1]:
   rows.append((*pts[i],shade,tex,1.,1.,uv[i][0]/W,uv[i][1]/H))
def panel(poly,d,depth=0,shade=1.):
 a=[point(u,v,d) for u,v in poly]
 face(a,poly,shade)
 if depth:
  for i,q in enumerate(poly):
   r=poly[i-1]
   face([a[i-1],a[i],point(*q,d-depth),point(*r,d-depth)],[r,q,q,r],shade*.66)
def rect(x,y,u,v,d,t=0,shade=1.):
 panel([(x,y),(u,y),(u,v),(x,v)],d,t,shade)
def solid(x,y,z,w,h,d,c):
 a=[(x+i*w*.5,y+j*h,z+k*d*.5) for j in (0,1) for i,k in [(-1,-1),(-1,1),(1,1),(1,-1)]]
 for q in [(4,5,6,7),(1,2,6,5),(2,3,7,6),(3,0,4,7),(0,1,5,4)]:
  face([a[i] for i in q],[(c[0]+u,c[1]+v) for u,v in [(0,0),(1,0),(1,1),(0,1)]],.88)
def round_part(cx,profile,z,ell=1):
 for (a,ra),(b,rb) in zip(profile,profile[1:]):
  for i in range(36):
   pts=[];uv=[]
   for v,r,j in [(a,ra,i),(a,ra,i+1),(b,rb,i+1),(b,rb,i)]:
    t=2*pi*j/36
    u=cx+cos(t)*r
    pts.append(point(u,v,z+sin(t)*r*S*ell))
    uv.append((u,v))
   face(pts,uv)
def save():
 a=np.array(rows,dtype='<f4')
 p=a[:,:3].reshape(-1,3,3)
 n=np.cross(p[:,2]-p[:,0],p[:,1]-p[:,0])
 n/=np.maximum(.00001,np.linalg.norm(n,axis=1,keepdims=True))
 with open('art/street/site%d.meshbin'%site,'wb') as f:
  f.write(struct.pack('<I',len(a)))
  for attr in [a[:,:3],n.repeat(3,axis=0),a[:,3:7],a[:,7:9]]:f.write(attr.astype('<f4').tobytes())
 print(site,len(a)//3)
 rows.clear()
# Gate. Keep the central opening clear, with a curved timber arch and real columns.
start(0,433,500,.042,211,467)
for x,b in [(32,145),(278,386)]:
 rect(x,218,b,415,.2,6)
 rect(x+2,275,b,311,.85,1.2)
for x in [49,103,150,279,326,382]:
 round_part(x,[(419,8),(394,6),(318,4),(296,6),(234,5),(228,7)],1.1)
for x in [107,324]:
 panel([(x-70,222),(x,165),(x+68,222),(x,233)],1.53,3)
 panel([(x-31,207),(x,161),(x+26,209),(x,218)],1.74,.33)
panel([(120,131),(132,106),(213,71),(299,107),(300,133),(211,104)],.55,5)
panel([(108,164),(210,111),(315,164),(308,175),(211,122),(119,176)],1.9,4)
for j in range(32):
 a=pi*j/32;b=pi*(j+1)/32
 def arch(t):return (212+64*cos(t),237-56*sin(t))
 u,v=arch(a);q,r=arch(b)
 panel([(u,121+abs(u-211)*.55),(q,121+abs(q-211)*.55),(q,r),(u,v)],1.66)
 face([point(u,v,1.66),point(q,r,1.66),point(q,r,-4),point(u,v,-4)],[(u,v),(q,r),(q,r),(u,v)],.57)
rect(72,310,339,330,2.36,.1)
for u in [75,332,119,290]:rect(u,329,u+4,466,2.28,.11)
for u in range(125,287,5):rect(u,405,u+1.6,467,2.12,.03)
for v in [407,440,461]:rect(121,v,289,v+2,2.14,.04)
rect(211,43,218,82,.2,.17)
save()
# Temple. Separate the inner doors, pillars, projected cornices and gold domes.
start(1,600,499,.071,294,348)
rect(124,213,462,344,-2.4,8)
for x in [123,230,345,448]:
 rect(x,210,x+17,344,2.08,4.7)
 rect(x-4,326,x+20,345,2.32,.3)
 rect(x-4,252,x+20,263,2.2,.35)
rect(125,208,465,258,1.93,5)
rect(116,206,470,213,2.33,6)
rect(128,193,463,206,2.16,2)
rect(170,171,416,193,-.54,5)
rect(161,175,424,180,.25,6)
for x in [244,344]:
 round_part(x,[(168,46),(161,43),(151,36),(143,27),(136,15),(132,5)],-3.5)
 round_part(x,[(133,1.6),(117,1),(111,2),(106,.4)],-3.5)
for x in [137,240,353,453]:
 round_part(x,[(194,11),(188,9),(181,3),(175,1)],1.19,.84)
for i in range(3):solid(0,.24-i*.078,2.36+.4*i,9.5+i*.56,.11,.44,(232,358))
save()
# Nupi Keithel: rectify receding lines on the two wings, with a raised central gable.
start(2,600,450,.046,300,434)
for a,b,l,r in [(0,273,169,204),(273,390,204,216),(390,600,216,238)]:
 def wall(t,bottom,depth,bright):
  xa=(a-300)*.046;xb=(b-300)*.046
  y=11.4*(1-t)+.23; y2=11.4*(1-bottom)+.23
  pts=[(xa,y,depth),(xb,y,depth),(xb,y2,depth),(xa,y2,depth)]
  uv=[(u,v+p*(438-v)) for u,v,p in [(a,l,t),(b,r,t),(b,r,bottom),(a,l,bottom)]]
  face(pts,uv,bright)
 wall(0,1,1.2,1.2)
 wall(.035,.204,1.48,1.12)
 wall(.568,.62,1.55,1.16)
for x in [24,171,267,289,373,385,443,496,555,596]:
 solid((x-300)*.046,.25,1.56,.44,9.45,.57,(171,281))
panel([(271,165),(354,133),(391,165),(391,198),(271,198)],1.68,2)
panel([(260,161),(350,126),(425,185),(419,194),(350,137),(264,171)],1.91,2.5)

panel([(53,143),(245,176),(247,212),(48,212)],-1.16,3)
panel([(48,96),(258,139),(244,152),(50,107)],-.69,2)
panel([(61,108),(242,148),(244,180),(55,145)],-1,3)
panel([(89,69),(204,96),(196,126),(77,100)],-1.6,2)
panel([(430,219),(512,191),(598,220),(590,234),(449,226)],-.9,2)
panel([(264,170),(351,139),(410,180),(391,202),(265,202)],1.75,.16)
solid(0,.11,-3.4,27.6,10.9,8,(193,216))
save()
# Cemetery terraces, tree border and rows of sloped memorials
start(3,600,449,.056,300,251)
face([(-17,.14,-20),(17,.14,-20),(17,.14,5),(-17,.14,5)],[(15,251),(580,251),(600,445),(0,445)])
for x in range(0,600,10):
 def top(u):return min(153,79+abs(u-173)*.56,119+abs(u-350)*.37,85+abs(u-570)*.5)
 panel([(x,top(x)),(x+10,top(x+10)),(x+10,251),(x,251)],-19+sin(x*.025)*.25)
for j in range(7):
 for i in range(-7,8):
  x=i*2.04;z=3.9-3.1*j
  if not i:continue
  solid(x,.17,z,1.03,.18,.57,(277,426))
  face([(x-.45,.55,z-.25),(x+.45,.55,z-.25),(x+.45,.36,z+.25),(x-.45,.36,z+.25)],[(230,408),(291,405),(299,432),(232,438)])
save()
# Moirang: tiled screen walls, stepped plinth and Netaji memorial figure
start(4,600,450,.036,290,450)
rect(0,78,600,450,-5,5)
for a,b in [(99,272),(368,530)]:
 rect(a,22,b,450,-3,3)
 rect(a-3,16,b+5,27,-2.85,.22)
for x in [-12,12]:
 solid(x,.23,-7.3,4.8,12.9,6,(180,90))
solid(0,.2,-5,3.68,12.94,.19,(330,202))
panel([(198,449),(239,315),(333,315),(369,449)],2.3,2.4)
rect(249,297,327,315,2,1.65)
rect(260,288,315,298,1.87,1.48)
round_part(289,[(288,15),(263,17),(225,22),(213,30),(173,31),(151,22),(144,9),(134,11),(122,8),(114,2)],1.12,.64)
save()
# Terminal hall roof planes, recessed glazing and control block
start(5,600,450,.049,300,314)
rect(42,161,267,297,-6,4)
for x in (97,204):
 panel([(x-53,155),(x,132),(x+52,155),(x+52,162),(x-53,162)],-5.5,2)
rect(401,86,598,227,-4,4)
panel([(401,84),(495,51),(590,82),(590,94),(401,94)],-3.87,3)
rect(0,206,600,300,-1.5,7)
for x in [36,146,282,382,470,559]:
 half=55 if x<350 else 44
 panel([(max(x-half,0),229),(x,195),(min(x+half,599),229),(min(x+half,599),240),(max(x-half,0),240)],1.71,2)
rect(209,226,599,241,1.89,3.37)
for x in [63,185,209,322,361,519]:
 rect(x,238,x+8,313,1.77,.38)
save()
