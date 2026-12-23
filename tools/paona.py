"""Run from project root. Uses the mesh writer and primitives from street.py."""
import street as g
from street import box,ball,face,tri,pole,lathe,save,beam,metal,white,black,glass,iv,wood,sin,cos,pi
from random import Random
r=Random(33)
yellow='e5a620'
# Three-wheel taxi, front along +X. Painted steel lower tub and curved fabric canopy.
def wheel(x,z):
 for radius,t,c in [(.248,.085,'17191d'),(.16,.09,'85847a'),(.108,.098,metal),(.063,.105,'d4d3be')]:
  for j in range(18):
   def p(i,d):return (x+radius*cos(i*pi/9),.25+radius*sin(i*pi/9),z+d)
   face(p(j,-t),p(j+1,-t),p(j+1,t),p(j,t),c)
   for s in (-t,t):tri(p(j,s),p(j+1,s),(x,.25,z+s),c)
 for j in range(6):
  g.tag=x
  a=j*pi/3
  for side in [-1,1]:ball(x+.106*cos(a),.25+.106*sin(a),z+.103*side,.021,.021,.009,iv,5,11)
  g.tag=0
def roof(x1,x2,y,z,rise,c):
 for j in range(16):
  def pt(i,x):return (x,y+rise*sin(i*pi/16),z*cos(i*pi/16))
  face(pt(j,x1),pt(j,x2),pt(j+1,x2),pt(j+1,x1),c)
  for x in (x1,x2):tri(pt(j,x),pt(j+1,x),(x,y,0),c)
for i in [-1,1]:
 wheel(-.81,i*.61)
 box(-.8,.53,i*.606,.74,.095,.19,'282925')
 box(-.92,.73,.59*i,.85,.35,.095,'23282b')
 box(-.96,1.22,i*.605,.79,.67,.057,'202326')
 box(-1.25,.93,i*.605,.08,1.19,.078,black)
 box(-.56,1.12,i*.61,.043,.94,.07,'b1a888')
 box(.33,1.08,i*.59,.049,1.08,.06,yellow)
 box(.018,.26,i*.58,1.01,.07,.18,'999786')
 for y in [.79,.845]:box(-.92,y,i*.642,.85,.023,.02,yellow)
 box(-1.355,.59,i*.487,.055,.187,.135,'d12c24',2)
 box(-1.355,.726,i*.487,.055,.07,.135,'ff9d22',2)
 box(1.078,.696,i*.38,.085,.17,.225,'fff0bc',2)
 box(.95,1.14,i*.63,.08,.048,.28,black)
 box(.95,1.21,i*.77,.074,.18,.115,metal)
wheel(1.,0.)
box(0,.38,0,2.55,.16,1.19,black)
box(-1.23,.67,0,.22,.66,1.23,'202628')
box(-1.29,1.24,0,.09,.69,1.21,'28292a')
box(-1.34,1.283,0,.024,.373,.93,'9b8f67')
box(-1.357,1.28,0,.02,.323,.879,'304852',9)
for y in range(4):box(-1.35,.586+y*.043,0,.022,.021,.71,'54585a')
box(-1.378,.486,0,.03,.122,.413,yellow)
for j in range(8):box(-1.4,.487,(j-3.5)*.044,.008,.055,.021,black)
box(-1.366,.326,0,.127,.09,1.28,metal)
box(-1.35,.922,0,.064,.12,1.27,yellow)
box(-.682,.63,0,.43,.157,1.1,'88472e')
box(.28,.63,0,.38,.144,.56,wood)
box(.929,.678,0,.32,.47,1.07,yellow)
box(.986,.926,0,.31,.098,1.1,black)
for j in range(-6,6):
 def wind(t,h):
  return (1.14-.21*(t/6)**2-.21*h,.936+.632*h,t*.091)
 face(wind(j,0),wind(j+1,0),wind(j+1,1),wind(j,1),glass,9)
for s in [-1,1]:
 for j in range(7):box(.94-j*.03,.979+j*.09,s*.56,.088,.11,.058,yellow)
roof(-1.37,.94,1.51,.671,.26,yellow)
box(-.177,1.507,0,2.67,.07,1.34,yellow)
roof(.77,1.277,.332,.17,.22,yellow)
lathe(.32,.655,0,[(0,.15),(.44,.201),(.49,.09)],'af9878',10,0,.7,1.)
ball(.39,1.271,0,.12,.156,.113,'ab7154')
ball(.357,1.355,0,.123,.094,.121,'242022')
for s in (-1,1):
 box(.515,1.,s*.2,.405,.1,.112,'af9878')
 ball(.741,1.,s*.2,.07,.055,.061,'b57a51')
for j in [-1,1]:
 box(-1.36,1.253,j*.494,.023,.49,.027,'96947b')
 box(-1.38,.614,j*.49,.022,.094,.093,'ff2b17',14)
 box(-1.34,.886,j*.515,.053,.036,.17,'d2b644')
 box(-.18,.446,j*.619,1.06,.041,.056,'bbad86')
for j in range(11):box(-1.36,1.424,-.5+j*.10,.019,.015,.055,'d9a752')
save('auto')
# UV origin in reference photograph scaled to 1000 x 750.
def photo(s,z,x,y,w,h,uv,base=20):
 pts=[(x,y+h,z-w/2),(x,y+h,z+w/2),(x,y,z+w/2),(x,y,z-w/2)]
 if s>0:pts=[pts[j] for j in (1,0,3,2)]
 for j in (0,1,2,2,3,0):
  u,v=uv[j];g.rows.append((*pts[j],255,255,255,base+u/1000,v/750))
panels=[[(51,180),(181,174),(179,350),(51,349)],[(182,176),(346,249),(346,370),(182,350)],[(349,254),(452,301),(452,385),(349,371)],[(783,286),(958,159),(957,337),(783,385)],[(757,38),(975,15),(975,132),(757,149)]]
for s in [-1,1]:
 for j in range(6):
  z=3+j*6
  x=7.5*s
  count=r.choice([1,1,2,2,3])
  paint=r.choice(['d6cbaf','ab7351','9aaba8','e5d5c0'])
  box(10.68*s,1.55*(count+1),z,6.2,3.1*(count+1),5.99,paint,4)
  for k in range(count):
   y=3.15+k*3.1
   if (j+k)%3==2:
    photo(s,z,x,y,5.98,3.08,[(70,267),(278,246),(276,520),(72,518)],26)
   else:photo(s,z,x,y,5.98,3.08,panels[(j+2*k+(3 if s==1 else 0))%5])
   box(7.45*s,y,z,.58,.17,6,paint)
   for t in (-2.91,2.91):box(7.47*s,y+1.51,z+t,.31,3.14,.16,paint)
   if k==0 and j%2:
    for t in range(-8,9):box(6.96*s,y+.46,z+t*.34,.041,.88,.038,metal)
    box(6.96*s,y+.95,z,.063,.07,5.9,metal)
    box(7.32*s,y,z,1.11,.16,6,paint)
  for t in [-1.5,1.5]:
   if (j%3==1 or j%3==0 and t<0):
    box(x,1.53,z+t,.08,2.67,2.94,'302a28')
    box(7.06*s,.645,z+t,.75,.8,2.83,wood)
    box(7.05*s,1.064,z+t,.84,.08,2.9,'c7a27a')
    for k in range(3):
     box(7.28*s,1.53+k*.47,z+t,.43,.061,2.84,'b48156')
     for q in range(7):
      tint=r.choice(['d3a457','a23a35','458280','faf0c1','bc5976','7c9536'])
      if k==0 and j%3==0:
       for a in range(3):ball(6.88*s,1.22+.105*a,z+t+q*.39-1.17,.22-.037*a,.106,.203-.034*a,tint,6)
      else:box(7.21*s,1.703+k*.47,z+t+q*.39-1.17,.46,.264,.332,tint)
    if j%3==1:
     for tier in range(3):photo(s,z+t,6.963*s,1.562+tier*.47,2.77,.301,[(218,298),(778,298),(778,354),(218,354)],22)
    box(7.25*s,2.83,z+t,.242,.042,2.1,'ffe9c6',2)
    continue
   photo(s,z+t,x,.21,2.96,2.83,[(870,393),(964,367),(964,520),(870,480)])
   for a in range(17):box(7.48*s,.31+a*.156,z+t,.04,.019,2.96,'685f5a')
  for t in [-2.91,0,2.91]:box(7.42*s,1.65,z+t,.37,3.14,.16,paint)
  color=r.choice(['216c70','a8432e','30558b','917e55'])
  for j2 in range(10):
   box(6.88*s,3.04,z-2.7+j2*.6,1.42,.092,.599,color if j2%2 else iv)
   box(6.17*s,2.91,z-2.7+j2*.6,.05,.29,.599,color if j2%2 else iv)
  top=3.1*(count+1)
  pole(9*s,top,z,.84,1.4,metal)
  box(7.51*s,top+.26,z,.21,.53,6,paint)
  box(7.48*s,top+.57,z,.41,.09,6,iv)
  if j%2==0:
   box(s*7.06,4.02,z-1.91,.53,.62,1.04,'c1bbb1')
   for k in range(6):box(s*6.78,3.82+k*.071,z-1.91,.022,.035,.87,metal)
   for k in [-1,1]:box(s*7.18,3.62,z-1.91+k*.36,.8,.055,.049,metal)
   pole(7.104*s,.26,z+2.52,.054,top-.16,metal)
   for k in range(4):pole(s*9,top+.17+k*.3,z,.861,.051,black)
  box(5.85*s,.13,z,3.29,.26,6.,'cebaa3',6)
  for t in range(8):box(4.23*s,.163,z-2.625+t*.75,.26,.326,.744,iv if t%2 else black)
  box(3.86*s,.056,z,.067,.01,5.98,iv)
 for z in [1,19]:
  pole(4.54*s,.22,z,.098,7.82,'57544c')
  box(4.54*s,7.74,z,1.55,.145,.13,metal)
  box(3.96*s,7.6,z,.68,.124,.36,'fff6bd',2)
  for t in range(3):
   def wire(i):return (s*(4.5+.32*t),7.75-.76*sin(i*pi/12)-.28*t,z+i*1.5)
   for i in range(12):beam(wire(i),wire(i+1),.015,black)
  pole(4.58*s,.22,z+3,.083,2.55,wood)
  for t in range(14):ball(4.58*s+.56*sin(t*2.4),2.84+.119*t,z+3+.51*cos(t*2.4),.463,.64,.49,r.choice(['57723b','405e36','879044']),7,5)
# Retain major volumes in the distance while dropping wires, foliage and trims.
near=g.rows[:]
save('paona')
for i in range(0,len(near),3):
 a,b,c=near[i:i+3]
 if max(abs(a[j]-b[j])+abs(b[j]-c[j]) for j in range(3))>1.38 and a[6]!=5:
  g.rows.extend([a,b,c])
save('block_far')

for j in range(3):
 def rim(i):
  u=i*.21
  return (i*3,7+4.6*j+3*sin(u+3*j)+1.1*sin(u*2.9)+.47*sin(8*u),-72-8*j)
 for i in range(-36,36):face(rim(i),rim(i+1),((i+1)*3,-4,-72-8*j),(i*3,-4,-72-8*j),['365f45','5a7e75','748e94'][j],7)
for j in range(-8,9):
 h=r.uniform(4,9)
 box(4*j,h/2,-65-abs(j),4,h,5,'a79d8b',4)
 for k in range(2):box(4*j,1.8+k*2.7,-62.43-abs(j),2.98,1.11,.1,glass,1)
save('hills')
# Heritage terminal. Map details from the museum reference onto arches in relief.
def mapped(pts,uv):
 for j in (0,1,2,2,3,0):
  u,v=uv[j];g.rows.append((*pts[j],255,255,255,24+u/640,v/480))
terra='ad5135'
cream='fff2d3'
box(0,3,-2,28,5.9,3,terra,4)
box(0,.31,.22,29,.61,6.4,'a47253')
for j in range(5):box(0,.055+j*.123,4.65-j*.32,5.7,.119,.44,'b8afa0')
for j in range(-3,4):
 x=j*3.8
 box(x,2.34,-.433,1.68,3.55,.16,'2f2822')
 for k in range(8):box(x-.71+k*.2,2.35,-.31,.182,3.47,.14,'5d3b29')
 for k in (1.,3.47):box(x,k,-.204,1.61,.079,.05,'201f1b')
 for k in range(16):
  def arch(i,r,z):
   a=pi*i/16
   return (x+cos(a)*r,3.48+sin(a)*r*.9,z)
  for ri,ro,z,col in [(1.37,1.58,2.43,terra),(1.58,1.65,2.46,cream),(1.65,1.86,2.4,terra)]:
   face(arch(k,ri,z),arch(k+1,ri,z),arch(k+1,ro,z),arch(k,ro,z),col)
  face(arch(k,1.37,2.44),arch(k+1,1.37,2.44),arch(k+1,1.37,1.78),arch(k,1.37,1.78),'68331e')
  a=arch(k,1.85,2.33);b=arch(k+1,1.85,2.33)
  face(a,b,(b[0],5.33,2.33),(a[0],5.33,2.33),terra,4)
 if j:
  for k in range(10):ball(x+.36*k-1.66,.61,3.98,.44,r.uniform(.35,.66),.55,r.choice(['526429','788438','3f5629']),7,5)
for j in range(8):
 x=(j-3.5)*3.8
 box(x,2.93,2.07,1.067,4.85,.63,terra)
 mapped([(x-.54,3.48,2.405),(x+.54,3.48,2.405),(x+.54,.58,2.405),(x-.54,.58,2.405)],[(124,88),(198,94),(196,346),(114,340)])
 for y,w,h in [(.65,1.33,.22),(1.32,1.21,.09),(3.44,1.26,.14),(3.59,1.4,.12),(5.36,1.34,.13)]:
  box(x,y,2.03,w,h,.94,cream)
 if j in (0,3,4,7):
  box(x,5.69,2.09,.93,.54,.8,terra)
  lathe(x,5.96,2.09,[(0,.41),(.16,.36),(.25,.22),(.44,.29),(.96,0)],cream,16)
box(0,5.45,.3,28.55,.18,5.07,'264440')
box(0,5.3,2.44,28.36,.099,.3,cream)
for x in [-14.6,14.6]:
 for z in [-1,3,7]:g.tree(x,z,1.45)
box(0,.017,5,54,.022,13,'bfb39b',6)
for side in (-1,1):
 box(side*12,.103,7.19,15.4,.16,7.63,'b9b59e',6)
 for j in range(8):
  x=side*(5.3+j*1.52)
  pole(x,.16,6.04,.088,.62,'333537',0,10)
  pole(x,.618,6.04,.093,.079,'f8dc9c',0,10)
  if j%2:ball(x,.41,5.3,.96,.39,.48,'50652c',9,5)
 for j in range(10):
  box(side*4.21,.161,3.83+j*.74,.26,.31,.718,iv if j%2 else black)
 for j in range(2):
  x=side*(7+j*4.4)
  box(x,.58,8.55,2.25,.131,.51,wood)
  for t in [-.86,.86]:box(x+t,.38,8.55,.107,.45,.39,metal)
box(0,5.695,2.81,5.98,.6,.199,'174e42')
save('museum')
# One road surface and a single batch of markings.
box(0,-.184,-53,410,.32,290,'65724b')
box(0,.005,-53,9.3,.08,144,'565d60',15)
for j in range(24):box(0,.054,9-j*5,.091,.009,2.31,'e2dbbc')
for z in [-8,-37,-72,-95]:
 for j in range(14):box(-3.64+j*.56,.055,z,.31,.01,1.65,'dad4bf')
save('lane')
# Mid-distance walkers retain animated limbs.
for i in range(3):
 for s in [-1,1]:
  g.tag=s
  box(0,.469,.09*s,.13,.84,.13,'453742')
  g.tag=2*s
  box(0,1.091,.221*s,.094,.531,.105,'ae795c')
 g.tag=0
 lathe(0,.82,0,[(0,.168),(.52,.23),(.6,.105)],['a9473d','478179','e0b34e'][i],7,0,.74,1)
 ball(0,1.58,0,.115,.16,.12,'bc824b',6)
 ball(-.025,1.676,0,.127,.09,.126,'252020',6)
 save('distant'+str(i))
