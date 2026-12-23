extends Node3D
const MeshReader=preload("res://street.gd")
var camera=Camera3D.new()
var material=ShaderMaterial.new()
var items=[]
var counters=[]
var signs=[]
var focus=-1
func model(mesh):
 var node=MeshInstance3D.new()
 node.mesh=mesh
 node.material_override=material
 add_child(node)
 return node
func _ready():
 material.shader=preload("res://art/hall.gdshader")
 material.set_shader_parameter("cloth",preload("res://art/photos/11.jpg"))
 material.set_shader_parameter("fruit",preload("res://art/photos/12.jpg"))
 material.set_shader_parameter("wood",preload("res://art/photos/wood.jpg"))
 model(MeshReader.read_mesh("hall"))
 add_child(camera)
 camera.fov=46.
 camera.far=25.
 for j in 3:
  items.append(MeshReader.read_mesh("goods"+str(j)))
  var stall=model(null)
  stall.position.x=(j-1)*2.4
  counters.append(stall)
  var signboard=Label3D.new()
  signboard.font=preload("res://art/NotoSans-Bold.ttf")
  signboard.font_size=54
  signboard.pixel_size=.0036
  signboard.modulate=Color("ffe8ad")
  signboard.outline_size=0
  signboard.position=Vector3(stall.position.x,2.085,-.455)
  add_child(signboard)
  signs.append(signboard)
 frame(1.)
func update_goods(mix,close):
 focus=close
 material.set_shader_parameter("selection",-12. if close<0 else (close-1)*2.4)
 for j in 3:
  counters[j].mesh=items[mix[j]]
  signs[j].text=["HANDLOOM","PRODUCE","FISH"][mix[j]]
func frame(blend):
 var x=(focus-1)*2.4 if focus>=0 else 0.
 var pos=Vector3(x+.91,2.14,3.1) if focus>=0 else Vector3(.15,2.36,4.68)
 camera.position=camera.position.lerp(pos,blend)
 camera.look_at(Vector3(camera.position.x-(.15 if focus<0 else .91),1.29,0))
func _process(dt):frame(1.-exp(-6.*dt))
