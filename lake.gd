extends Node3D
# Batched, flat shaded geometry. The second pass mirrors the models below water.
var st=SurfaceTool.new()
var rng=RandomNumberGenerator.new()
var boats=[]
var clock=0.
func quad(a,b,c,d,tint):
 st.set_color(tint)
 for p in [a,b,c,a,c,d]:st.add_vertex(p)
func block(x,y,z,w,h,l,color,roll=0.,pitch=0.):
 var corners=[]
 var basis=Basis(Vector3.BACK,roll)*Basis(Vector3.RIGHT,pitch)
 for j in 8:
  corners.append(Vector3(x,y,z)+basis*Vector3(w*(.5 if j&1 else -.5),h*(.5 if j&2 else -.5),l*(.5 if j&4 else -.5)))
 var k=0
 for side in [[0,1,3,2],[4,6,7,5],[0,2,6,4],[1,5,7,3],[0,4,5,1],[2,3,7,6]]:
  quad(corners[side[0]],corners[side[1]],corners[side[2]],corners[side[3]],Color(color).darkened([.3,.14,.37,.22,.48,.0][k]))
  k+=1
func batch():
 var root=Node3D.new()
 add_child(root)
 var geometry=st.commit()
 for reflected in [true,false]:
  var model=MeshInstance3D.new()
  model.mesh=geometry
  var m=StandardMaterial3D.new()
  m.cull_mode=BaseMaterial3D.CULL_DISABLED
  m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  m.vertex_color_use_as_albedo=true
  if reflected:
   model.scale.y=-1.
   m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
   m.albedo_color=Color(.24,.39,.45,.45)
  if reflected:model.material_override=m
  else:
   var wood=ShaderMaterial.new()
   wood.shader=preload("res://art/pier.gdshader")
   wood.set_shader_parameter("timber",preload("res://art/photos/wood.jpg"))
   model.material_override=wood
  root.add_child(model)
 st.clear()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 return root
func pier(x,z,n,width):
 for j in n:
  var p=z+j*.25
  block(x,.44,p,width,.13,.238,["bc8c59","d0a374","c39869","af8052"][j%4])
  if j%6==0:
   for sign_x in [-1,1]:
    var px=x+sign_x*(width*.5-.07)
    block(px,.42,p,.13,.86,.14,"735034")
    for band in 3:block(px,.67+.045*band,p,.15,.035,.16,"e4c79a")
 for sign_x in [-1,1]:block(x+sign_x*(width*.5-.22),.3,z+n*.125,.13,.2,n*.25,"60432c")
func cottage(x,z,roof):
 pier(x,z-1.6,14,3.6)
 block(x,1.42,z,2.9,1.85,2.35,"825532")
 for j in 28:
  block(x-1.35+j*.1,1.42,z+1.19,.092,1.8,.05,["d3a460","b8864e","e5b675"][j%3])
 block(x,1.29,z+1.24,.64,1.58,.08,"392623")
 for s in [-1,1]:
  block(x+s*.9,1.54,z+1.24,.74,.85,.08,"3a5259")
  for a in [-1,0,1]:block(x+s*.9+a*.36,1.54,z+1.3,.045,.94,.06,"f1d895")
  for a in [-1,1]:block(x+s*.9,1.54+a*.44,z+1.3,.82,.055,.06,"f1d895")
  block(x,2.66,z+s*.84,3.64,.14,2.01,roof,0,s*.53)
  for j in 21:block(x-1.8+j*.18,2.74,z+s*.84,.024,.03,2.02,Color(roof).lightened(.15),0,s*.53)
  block(x+s*1.45,1.32,z+1.57,.1,1.7,.1,"825532")
 block(x,3.23,z,3.73,.12,.15,"d7b68a")
func canoe(x,z,angle,tint):
 for j in 20:
  var a=j*.1-1
  var b=a+.1
  for s in [-1,1]:
   var p=Vector3(a*2,.35+pow(a,4)*.34,s*(1-a*a)*.46)
   var q=Vector3(b*2,.35+pow(b,4)*.34,s*(1-b*b)*.46)
   quad(p,q,Vector3(b*2,.01,0),Vector3(a*2,.01,0),Color(tint))
   quad(p,q,q+Vector3.UP*.05,p+Vector3.UP*.05,Color("ffcc71"))
   quad(p,q,Vector3(b*2,.29,0),Vector3(a*2,.29,0),Color("432e23"))
 for j in range(-2,3):block(j*.5,.37,0,.19,.06,.85-.06*j*j,"ba8950")
 var obj=batch()
 obj.position=Vector3(x,0,z)
 obj.rotation.y=angle
 boats.append(obj)
func setup(items):
 rng.seed=320
 var cam=Camera3D.new()
 add_child(cam)
 cam.position=Vector3(0,3,12)
 cam.rotation.x=-.105
 cam.fov=47
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 pier(0,-1,35,1.68)
 if 0 in items:
  for k in 9:
   var x=-2.63-k*.43
   var z=2.8+sin(k*.65)
   block(x,.067,z,1.25,.14,1.3,"657037")
   for j in 44:
    var h=rng.randf_range(.22,1.)
    block(x+rng.randf_range(-.65,.65),h*.5,z+rng.randf_range(-.66,.66),.036,h,.03,["b2b74c","728331","d0aa50","536328"][j%4],rng.randf_range(-.5,.5))
 if 1 in items:
  pier(2,-1,6,2.38)
  for x in [1.,2.95]:
   for z in [-1.,.25]:block(x,1.29,z,.09,1.6,.09,"764929")
  for j in 10:block(.96+j*.23,2.1,-.36,.23,.08,1.8,"e9e2be" if j%2 else "277f79",0,.12)
  block(2,.76,-.6,2,.52,.53,"986630")
 if 2 in items:
  pier(-3,-2.25,6,6.16)
  cottage(-1.6,-3.91,"a64b2e")
  cottage(-5.54,-3.91,"526e69")
 batch()
 canoe(-1.5,1.31,1.52,"93462a")
 if 1 in items:
  canoe(3.57,1.09,.03,"14665c")
  canoe(1.58,4.23,-1.52,"bd4926")
func _process(dt):
 clock+=dt
 for j in boats.size():
  boats[j].position.y=.03+.026*sin(clock*1.7+j)
  boats[j].rotation.x=.043*sin(clock*1.45+j)
