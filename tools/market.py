"""Ima Keithel. UV coordinates relative to 640 by 480 reference photographs."""
import street as g
from street import box,ball,pole,lathe,save,face,tri,sin,cos,pi
from random import Random
r=Random(34)
def mapped(pts,rect,index=0):
 u,v,w,h=rect
 tex=[(u,v),(u+w,v),(u+w,v+h),(u,v+h)]
 for j in (0,1,2,2,3,0):
  a,b=tex[j]
  g.rows.append((*pts[j],255,255,255,10+index+a/640,b/480))
def panel(x,y,z,w,h,rect,index=0):
 mapped([(x-w/2,y+h,z),(x+w/2,y+h,z),(x+w/2,y,z),(x-w/2,y,z)],rect,index)
def table(x,y,z,w,d,rect,index=1):
 mapped([(x-w/2,y,z-d/2),(x+w/2,y,z-d/2),(x+w/2,y,z+d/2),(x-w/2,y,z+d/2)],rect,index)
cream='eee4ce'; teak='a76139'; brass='d6a24f'; iron='353536'
# Market hall, deep arcade, turned columns, timber counters, hanging lights.
panel(0,0,-4.6,24,6.6,(2,10,630,230))
panel(0,0,-1.42,14.8,2.65,(18,128,590,128))
box(0,2.66,-1.5,17,.11,.45,teak,1)
box(0,-.08,0,26,.15,20,'a4a59b',2)
box(0,4.47,0,26,.25,20,cream)
for z in [-3.5,-.65]:
 box(0,4.07,z,20,.42,.62,cream)
 for x in [-6,-3.6,-1.2,1.2,3.6,6]:
  lathe(x,0,z,[(0,.31),(.2,.31),(.26,.25),(.33,.21),(3.55,.21),(3.83,.34),(4,.34)],cream,28)
  for y in [.26,3.48,3.54]:pole(x,y,z,.229,.039,brass,0,28)
  pole(x,0,z,.228,.23,'674d3d',0,24)
for x in [-4.8,-2.4,0,2.4,4.8]:
 for z in [-2.6,.08]:
  pole(x,2.84,z,.012,1.55,iron)
  lathe(x,2.77,z,[(0,.27),(.03,.27),(.18,.115),(.27,.08),(.27,0)],'84442c',20)
  ball(x,2.756,z,.112,.095,.112,'fff0b9',12,3)
  pole(x,2.76,z,.272,.031,brass,0,24)
 for a in [-1,1]:
  for b in [-1,1]:box(x+a*.92,.44,.44+b*.45,.108,.88,.106,teak,1)
 box(x,.42,.45,1.88,.64,.91,'623d28',1)
 box(x,.8,.45,2.19,.115,1.26,teak,1)
 box(x,.732,1.035,2.16,.026,.021,brass)
 for k in range(11):box(x-1+k*.2,.411,.916,.027,.586,.038,'c59465',1)
 box(x,.42,-.65,2.31,.78,.24,'684132',1)
 if abs(x)>3:panel(x,.78,.9,2.12,.51,(200,186,159,39))
 box(x,2.09,-.53,1.94,.33,.095,'154e47')
 for y in [1.94,2.24]:box(x,y,-.47,1.92,.012,.02,brass)
save('hall')
# Folded stacks. Project individually selected reference details onto the fronts.
for j in range(6):
 x=(j-2.5)*.342
 h=r.uniform(.32,.62)
 for k in range(2):
  z=.17+.55*k
  thick=h if k==0 else h*.74
  box(x,.86+thick*.5,z,.33,thick,.53,'d59068')
  panel(x,.86,z+.267,.33,thick,(148+57*j,191,48,32))
  table(x,.863+thick,z,.329,.528,(145+j*60,193,44,20),0)
  for side in [-1,1]:
   u=x+.166*side
   mapped([(u,.86+thick,z-.264),(u,.86+thick,z+.264),(u,.86,z+.264),(u,.86,z-.264)],(200+45*j,189,51,35))
  for i in range(1,6):box(x,.86+i*thick/6,z,.335,.006,.54,'523338')
save('goods0')
def basket(x,z):
 lathe(x,.86,z,[(0,.224),(.12,.297),(.134,.3),(.134,.277),(.03,.209),(.03,0)],'ae7438',20)
 for j in range(4):pole(x,.887+j*.032,z,.249+j*.017,.012,'d49e5c',0,20)
for i in range(3):
 for k in range(2):
  x=(i-1)*.675; z=.14+k*.615
  basket(x,z)
  table(x,.988,z,.395,.395,[(153,181,46,27),(146,214,38,30),(104,407,33,40)][i])
  for t in range(24):
   a=t*2.4;rad=.047*t**.5
   c=['ba301c','7c9d2d','efa328','72943a','ce4327','3e7536'][i+3*k]
   xx=x+rad*cos(a);zz=z+rad*sin(a)
   y=1.166-.68*rad+r.random()*.025
   ball(xx,y,zz,.069,.064,.069,c,9,4)
   pole(xx,y+.058,zz,.011,.018,'375a2b',0,5)
save('goods1')
for i in range(3):
 x=(i-1)*.674
 box(x,.879,.455,.648,.052,1.176,'336781')
 table(x,.908,.45,.62,1.12,(391,384,65,83))
 for a in [-1,1]:box(x+a*.32,.929,.455,.025,.075,1.19,'a2adab')
 for k in range(6):
  z=.013+k*.181
  ball(x,.964,z,.213,.06,.082,'c4c6aa',12,5)
  ball(x,.997,z-.022,.189,.03,.047,'566a72',10,5)
  ball(x+.147,1.016,z+.019,.014,.012,.014,'1b2526',6)
  tri((x-.17,.963,z),(x-.279,.966,z-.078),(x-.279,.966,z+.078),'899399')
save('goods2')
