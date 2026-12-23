extends Node3D
const Sim=preload("res://state.gd")
var heights=PackedFloat32Array()
var mask=PackedByteArray()
var centres=[]
var meshes={}
var batches={}
var traffic=[]
var paths=[]
var built=[]
var detail=[]
var coarse=[]
var far_view=false
var hazards=Node3D.new()
var watermask
var land=ShaderMaterial.new()
var layer_nodes=[[],[],[],[],[]]
var landmarks=[]
var last_size=0.0
var rng=RandomNumberGenerator.new()
var surface=SurfaceTool.new()
var clock=0.0
var map_sun=DirectionalLight3D.new()
var active=true

func height(p):
 var u=clampf(180+p.x/.75,0,359.999)
 var v=clampf(180+p.y/.75,0,359.999)
 var i=int(v)*361+int(u)
 return lerpf(lerpf(heights[i],heights[i+1],u-int(u)),lerpf(heights[i+361],heights[i+362],u-int(u)),v-int(v))
func pos(p,dy=0.0):
 return Vector3(p.x,height(p)+dy,p.y)
func tri(a,b,c,col):
 surface.set_color(col)
 surface.add_vertex(a)
 surface.add_vertex(b)
 surface.add_vertex(c)
func quad(a,b,c,d,col):
 tri(a,b,c,col)
 tri(c,d,a,col)
func flush(parent=self):
 var m=MeshInstance3D.new()
 m.mesh=surface.commit()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.material_override=mat
 parent.add_child(m)
 surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
func terrain():
 land.shader=preload("res://art/terrain.gdshader")
 land.set_shader_parameter("valley",preload("res://art/valley.jpg"))
 land.set_shader_parameter("east",preload("res://art/east.jpg"))
 land.set_shader_parameter("hills",preload("res://art/highlands.jpg"))
 land.set_shader_parameter("lake",preload("res://art/lake.png"))
 watermask=preload("res://art/lake.png").get_image()
 var img=preload("res://art/relief.png").get_image()
 for y in 361:
  for x in 361:
   var c=img.get_pixel(x,y)
   var h=(c.r8*256+c.g8-775)*.006
   heights.append(h if h>0 else h*.5)
   mask.append(c.b8)
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for step in [1,3]:
  for row in range(0,360,45):
   for col_start in range(0,360,45):
    tile(row,col_start,step)
func tile(row,col_start,step):
 var vertices=PackedVector3Array()
 var colors=PackedColorArray()
 var indices=PackedInt32Array()
 var span=int(45.0/step)+1
 for y in range(row,row+46,step):
  for x in range(col_start,col_start+46,step):
   var i=y*361+x
   var index=vertices.size()
   vertices.append(Vector3((x-180)*.75,heights[i],(y-180)*.75))
   colors.append(Color.WHITE if mask[i] else Color.BLACK)
   if x>col_start and y>row:
    indices.append_array(PackedInt32Array([index-span-1,index-span,index,index,index-1,index-span-1]))
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_COLOR]=colors
 arrays[Mesh.ARRAY_INDEX]=indices
 var tile_mesh=MeshInstance3D.new()
 tile_mesh.mesh=ArrayMesh.new()
 tile_mesh.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 tile_mesh.material_override=land
 add_child(tile_mesh)
 if step==1:detail.append(tile_mesh)
 else:
  coarse.append(tile_mesh)
  tile_mesh.hide()
func distance_mode(far_out):
 if far_out==far_view:return
 far_view=far_out
 for c in detail:c.visible=not far_out
 for c in coarse:c.visible=far_out
 for car in traffic:car[0].visible=not far_out

func ribbon(line,width,col,lift=.08):
 for i in range(1,line.size()):
  var a=line[i-1]
  var b=line[i]
  var count=ceili(a.distance_to(b)*3)
  var off=(b-a).normalized().orthogonal()*width
  for j in count:
   var p=a.lerp(b,float(j)/count)
   var q=a.lerp(b,float(j+1)/count)
   quad(pos(p-off,lift),pos(p+off,lift),pos(q+off,lift),pos(q-off,lift),col)

func disk(p,r,col,h):
 for i in 12:
  var a=p+Vector2.from_angle(i*TAU/12)*r
  var b=p+Vector2.from_angle((i+1)*TAU/12)*r
  tri(pos(p,h),pos(a,h),pos(b,h),col)
func model(key):
 if not meshes.has(key):
  var scene=load("res://art/"+key+".glb").instantiate()
  meshes[key]=scene.find_children("*","MeshInstance3D")[0].mesh
  scene.free()
 return meshes[key]
func inside(p):
 var v=(p+Vector2(25,0))*64
 if minf(v.x,v.y)<0 or maxf(v.x,v.y)>=2048:return false
 return watermask.get_pixel(int(v.x),int(v.y)).r>.5

func read_atlas():
 var stream=FileAccess.open("res://art/atlas.bin",FileAccess.READ)
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 while stream.get_position()<stream.get_length():
  var count=stream.get_32()
  var layer=stream.get_32()
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=stream.get_buffer(count*12).to_vector3_array()
  arrays[Mesh.ARRAY_COLOR]=stream.get_buffer(count*16).to_color_array()
  var obj=MeshInstance3D.new()
  obj.mesh=ArrayMesh.new()
  obj.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  obj.material_override=mat
  layer_nodes[layer].append(obj)
  add_child(obj)
 for path in JSON.parse_string(FileAccess.get_file_as_string("res://art/traffic.json")):
  var route=[]
  for pt in path:route.append(Vector2(pt[0],pt[1]))
  var car=MeshInstance3D.new()
  car.mesh=model("taxi")
  car.scale=Vector3.ONE*.14
  add_child(car)
  traffic.append([car,route,rng.randf()*route.size()])
func lod(size_f):
 if last_size==size_f:return
 last_size=size_f
 land.set_shader_parameter("view_size",size_f)
 for j in 5:
  var on=size_f<[145,170,75,15,27][j]
  for obj in layer_nodes[j]:obj.visible=on
 for i in landmarks.size():
  var s=clampf(size_f*.018,.079,.54)
  landmarks[i].scale=Vector3.ONE*s
  landmarks[i].get_node("Grounds").visible=size_f<4
 for row in traffic:row[0].scale=Vector3.ONE*clampf(size_f*.004,.024,.16)
 distance_mode(size_f>105)
func setup():
 rng.seed=2456
 terrain()
 add_child(hazards)
 for d in Sim.DISTRICTS:centres.append(Vector2((d[1]-93.9)*101,(24.7-d[2])*111))
 read_atlas()
 for i in Sim.SITES.size():site_model(i)
 var sun=map_sun
 sun.rotation_degrees=Vector3(-52,-38,0)
 sun.light_energy=.88
 add_child(sun)
 var env=WorldEnvironment.new()
 env.environment=Environment.new()
 env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.environment.ambient_light_color=Color("fff6ed")
 env.environment.ambient_light_energy=.57
 add_child(env)

func project(w,animate=true):
 var base=Node3D.new()
 add_child(base)
 built.append(base)
 var mid=centres[w.d]
 var p=mid+Vector2.from_angle(w.i*TAU/20)* (5.8 if w.d==0 else 3.7)
 for turn in 12:
  if not inside(p):break
  p=mid+(p-mid).rotated(PI/6)
 var a=Sim.ITEMS[w.i]
 if a[1]=="Roads":
  var end=mid+Vector2(6,0) if w.i==1 else mid+Vector2(-5,-3)
  if w.d==1:end=Vector2(6,4) if w.i==1 else Vector2(-19,12)
  ribbon([mid,p,end],.089,Color("ffd887"),.065)
  ribbon([mid,p,end],.057,Color("49565a"),.074)
  if w.i==1:
   for side in [-1,1]:
    var edge=(end-p).normalized().orthogonal()*.072*side
    ribbon([p+edge,end+edge],.012,Color("e48344"),.145)
    for j in 7:
     block(base,pos(p.lerp(end,j/6.0)+edge,.07),Vector3(.028,.16,.028),"e48344")
  flush(base)
 else:
  disk(p,.41,Color("c6b887"),.065)
  flush(base)
 var house=MeshInstance3D.new()
 house.mesh=model("home"+str(a[5]))
 base.add_child(house)
 identify(house,a[1])
 house.position=pos(p,.078)
 house.scale=Vector3(.5,.01,.5)
 if animate:create_tween().tween_property(house,"scale:y",.58,1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
 else:house.scale.y=.58
 return p
func _process(delta):
 if not active or far_view or not visible:return
 clock+=delta*1.45
 for row in traffic:
  var path=row[1]
  var t=fposmod(clock+row[2],(path.size()-1)*2.0)
  var reverse=t>=path.size()-1
  if reverse:t=(path.size()-1)*2-t
  var j=mini(int(t),path.size()-2)
  var dir=path[j+1]-path[j]
  row[0].position=pos(path[j].lerp(path[j+1],t-j),.036)
  row[0].rotation.y=atan2(dir.x,dir.y)+(PI if reverse else 0.0)

func flood(d):
 for c in hazards.get_children():c.queue_free()
 if d<0:return
 for j in 12:
  var p=centres[d]+Vector2.from_angle(j*.67)*(.8+j*.27)
  disk(p,1.18,Color("498da5"),.19)
  ribbon([p-Vector2(.43,0),p+Vector2(.43,0)],.045,Color("90deea"),.25)
 flush(hazards)

# Low-cost silhouettes distinguish project types even with the labels hidden.
var pieces={}
func block(parent,loc,dims,color):
 var part=MeshInstance3D.new()
 if not pieces.has(color):
  var shape=BoxMesh.new()
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color(color)
  shape.material=mat
  pieces[color]=shape
 part.mesh=pieces[color]
 part.scale=dims
 part.position=loc
 parent.add_child(part)
 return part
func identify(house,sector):
 match sector:
  "Health":
   for extent in [Vector3(.36,.1,.05),Vector3(.1,.36,.05)]:
    block(house,Vector3(0,.36,.395),extent,"db4438")
  "Education":
   block(house,Vector3(.45,.68,.3),Vector3(.03,1.3,.03),"eeeece")
   block(house,Vector3(.64,1.23,.3),Vector3(.4,.23,.025),"e86b26")
  "Housing","Trade":
   for x in [-.28,0,.28]:
    block(house,Vector3(x,.76,.38),Vector3(.25,.08,.09),"f4dfa2")
   block(house,Vector3(0,.06,.5),Vector3(1,.08,.36),"a78d6d")
  "Tourism","Nature":
   for x in [-.58,.58]:
    block(house,Vector3(x,.3,.32),Vector3(.07,.6,.07),"68402b")
    block(house,Vector3(x,.68,.32),Vector3(.26,.4,.26),"398952")
  "Farming":
   for i in 3:
    block(house,Vector3(0,.06,.45+i*.09),Vector3(.95,.09,.06),"739737")
  "Safety":
   block(house,Vector3(0,.05,.45),Vector3(1.1,.18,.16),"465d66")

func dome(parent,loc,r):
 var cap=MeshInstance3D.new()
 var mesh=SphereMesh.new()
 mesh.radial_segments=24
 mesh.rings=10
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color("e7b14d")
 mat.metallic=.28
 mat.roughness=.32
 mesh.material=mat
 cap.mesh=mesh
 cap.position=loc
 cap.scale=Vector3(r*2,r*1.36,r*2)
 parent.add_child(cap)
 block(parent,loc+Vector3.UP*r*1.63,Vector3(.12*r,.7*r,.12*r),"e0a242")
func site_pos(i):
 var site=Sim.SITES[i]
 return Vector2((site[1]-93.9)*101,(24.7-site[2])*111)
func site_model(i):
 var node=Node3D.new()
 landmarks.append(node)
 add_child(node)
 node.position=pos(site_pos(i),.013)
 var cream="f6e2b7"
 var red="ab4f30"
 var stone="b89e7a"
 var dark="39474a"
 block(node,Vector3(0,-.14,0),Vector3(1.72,.4,1.16),stone)
 grounds(node,i)
 match i:
  0:
   # Gatehouse with stepped parapets and paired flanking towers.
   for j in [-1,1]:
    block(node,Vector3(j*.54,.31,0),Vector3(.61,.57,.38),red)
    block(node,Vector3(j*.41,.46,0),Vector3(.26,.87,.52),"ca744c")
    for k in 3:block(node,Vector3(j*.41,.91+k*.075,0),Vector3(.38-k*.08,.075,.62-k*.1),red)
    for k in 4:block(node,Vector3(j*(.49+k*.1),.66,0),Vector3(.06,.13,.4),red)
   block(node,Vector3(0,.66,0),Vector3(.62,.3,.4),red)
   block(node,Vector3(0,.85,0),Vector3(.65,.09,.46),cream)
  1:
   for j in [-1,1]:
    var x=j*.36
    block(node,Vector3(x,.35,0),Vector3(.69,.55,.72),cream)
    block(node,Vector3(x,.64,0),Vector3(.74,.08,.82),"fff4db")
    dome(node,Vector3(x,.69,0),.30)
    block(node,Vector3(x,.58,0),Vector3(.79,.035,.87),stone)
    for k in 6:
     block(node,Vector3(x-.31+k*.124,.34,.435),Vector3(.037,.52,.045),"fff7e5")
     block(node,Vector3(x-.31+k*.124,.54,.435),Vector3(.063,.055,.072),cream)
    for corner in [-1,1]:
     dome(node,Vector3(x+corner*.29,.703,.33),.063)
     block(node,Vector3(x+corner*.29,.73,.33),Vector3(.12,.046,.12),"f6d899")
    for k in 4:
     block(node,Vector3(x-.24+k*.16,.31,.37),Vector3(.10,.36,.02),dark)
  2:
   for j in range(-1,2):
    block(node,Vector3(j*.54,.25,0),Vector3(.46,.4,.88),"e8bd8e")
    block(node,Vector3(j*.54,.28,.45),Vector3(.47,.14,.02),dark)
    for sign_x in [-1,1]:
     var roof=block(node,Vector3(j*.54+.12*sign_x,.52,0),Vector3(.3,.045,.98),"608682")
     roof.rotation.z=-sign_x*.48
    for k in 4:block(node,Vector3(j*.54-.19+k*.13,.26,.47),Vector3(.032,.4,.04),cream)
  3:
   block(node,Vector3(0,.08,0),Vector3(1.63,.06,1.1),"67834e")
   for j in 7:
    for k in 4:block(node,Vector3(j*.21-.63,.17,k*.24-.36),Vector3(.087,.14,.035),cream)
   block(node,Vector3(0,.5,-.4),Vector3(.065,.8,.065),cream)
   block(node,Vector3(0,.68,-.4),Vector3(.43,.071,.063),cream)
  4:
   block(node,Vector3(0,.3,-.1),Vector3(1.4,.49,.6),cream)
   block(node,Vector3(0,.57,-.1),Vector3(1.56,.09,.79),red)
   for j in 7:block(node,Vector3(j*.2-.6,.31,.21),Vector3(.12,.3,.02),dark)
   block(node,Vector3(0,.7,.45),Vector3(.025,1.3,.025),dark)
   for j in 3:block(node,Vector3(.21,1.31-j*.078,.45),Vector3(.41,.078,.02),["eb8e2a","ffffff","2e914b"][j])
   block(node,Vector3(.21,1.232,.463),Vector3(.05,.05,.01),"1a407c")
  5:
   block(node,Vector3(0,.22,0),Vector3(1.48,.31,.68),"d9d5c9")
   block(node,Vector3(0,.27,.35),Vector3(1.45,.16,.03),"42718a")
   block(node,Vector3(0,.42,0),Vector3(1.6,.085,.85),"839b9e")
   block(node,Vector3(.57,.61,-.16),Vector3(.15,1.08,.17),cream)
   block(node,Vector3(.57,1.11,-.16),Vector3(.3,.2,.32),"446a7a")

func grounds(node,i):
 var yard=Node3D.new()
 yard.name="Grounds"
 node.add_child(yard)
 block(yard,Vector3(0,-.175,0),Vector3(2.84,.34,2.16),"768550")
 block(yard,Vector3(.07,.004,-.11),Vector3(1.86,.025,1.33),"565c43")
 for j in 5:
  block(yard,Vector3(0,.055-j*.011,.59+.049*j),Vector3(.67,.023,.062),"ddcaad")
 block(yard,Vector3(0,.006,.944),Vector3(.67,.025,.29),"cfbfa3")
 for side in [-1,1]:
  block(yard,Vector3(side*1.4,.066,0),Vector3(.037,.15,2.15),"dbc8a6")
  block(yard,Vector3(side*.9,.066,1.07),Vector3(1.0,.15,.035),"dbc8a6")
  for k in 5:
   block(yard,Vector3(side*1.4,.086,k*.5-1),Vector3(.072,.20,.072),"f1e5d0")
 var plants=[]
 for j in 38:
  var p=Vector3(rng.randf_range(-1.29,1.29),.01,rng.randf_range(-.97,.97))
  if absf(p.x)<.94 and (p.z>-.65 or absf(p.x)<.48):continue
  var tree=MeshInstance3D.new()
  tree.mesh=model("tree"+str((i+j)%3))
  tree.position=p
  tree.scale=Vector3.ONE*rng.randf_range(.14,.37)
  yard.add_child(tree)
  block(yard,p+Vector3(.035,0,-.025),Vector3(.17,.006,.16),"536b40")

# Keep a single high-detail model in memory for the closest map site.
var near_site=-1
var facade
func photo_detail(focus,zoom):
 var closest=-1
 var dist=zoom*.57
 if zoom<3.5:
  for i in landmarks.size():
   var delta=site_pos(i).distance_to(focus)
   if delta<dist:
    closest=i
    dist=delta
 if closest==near_site:return
 if near_site!=-1:
  landmarks[near_site].show()
  facade.queue_free()
 near_site=closest
 if closest<0:return
 landmarks[closest].hide()
 facade=MeshInstance3D.new()
 facade.mesh=preload("res://street.gd").read_mesh("site"+str(closest))
 var photo=ShaderMaterial.new()
 photo.shader=preload("res://art/photo.gdshader")
 photo.set_shader_parameter("original",load("res://art/photos/%d.jpg"%closest))
 facade.material_override=photo
 facade.position=pos(site_pos(closest),.021)
 facade.scale=Vector3.ONE*.008
 add_child(facade)
