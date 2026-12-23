extends Node3D
var lens=Camera3D.new()
var sun=DirectionalLight3D.new()
var mat=ShaderMaterial.new()
var sky_mat=ShaderMaterial.new()
var env=Environment.new()
var moving=[]
var site=MeshInstance3D.new()
var meshes={}
var current=-1
var yaw=.09
var distance=40.
var elevation=7.3
var low=false
var last_update=-1.
var ticker=0.
var road_time=0.
var photo=ShaderMaterial.new()

func mesh_for(key):
 if meshes.has(key):return meshes[key]
 var mesh=read_mesh(key)
 if not key.begins_with("site"):meshes[key]=mesh
 return mesh
static func read_mesh(key):
 var file=FileAccess.open("res://art/street/"+key+".meshbin",FileAccess.READ)
 var n=file.get_32()
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=file.get_buffer(n*12).to_vector3_array()
 arrays[Mesh.ARRAY_NORMAL]=file.get_buffer(n*12).to_vector3_array()
 arrays[Mesh.ARRAY_COLOR]=file.get_buffer(n*16).to_color_array()
 arrays[Mesh.ARRAY_TEX_UV]=file.get_buffer(n*8).to_vector2_array()
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 return mesh
func make(key):
 var obj=MeshInstance3D.new()
 obj.mesh=mesh_for(key)
 obj.material_override=mat
 add_child(obj)
 return obj
func is_route():return false
func _ready():
 mat.shader=preload("res://art/street.gdshader")
 mat.set_shader_parameter("shops",preload("res://art/photos/8.jpg"))
 mat.set_shader_parameter("weaves",preload("res://art/photos/11.jpg"))
 mat.set_shader_parameter("asphalt",preload("res://art/photos/asphalt_02.jpg"))
 mat.set_shader_parameter("brick_map",preload("res://art/photos/red_brick_03.jpg"))
 sky_mat.shader=preload("res://art/skies.gdshader")
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=sky_mat
 env.sky.radiance_size=Sky.RADIANCE_SIZE_32
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 env.fog_enabled=true
 env.fog_sky_affect=.14
 lens.environment=env
 lens.fov=37
 lens.near=.45
 lens.far=400
 add_child(lens)
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 sun.directional_shadow_max_distance=75
 sun.shadow_bias=.055
 sun.shadow_normal_bias=.8
 add_child(sun)
 if is_route():return
 make("avenue")
 photo.shader=preload("res://art/photo.gdshader")
 site.material_override=photo
 add_child(site)
 for i in 10:
  var obj=make("auto" if i%5==0 else "car"+str(i%5))
  var sign_x=1 if i%2==0 else -1
  obj.rotation.y=0 if sign_x==1 else PI
  moving.append([obj,sign_x,9.3,i*10.+(8 if i%2 else 0),15.5-sign_x*2.35,.055])
 for i in 24:
  var obj=make("walk"+str(i%6))
  var sign_x=1 if i%3 else -1
  obj.rotation.y=0 if sign_x==1 else PI
  moving.append([obj,sign_x,1.22+.07*(i%5),fmod(i*19.36,90.),8.+.52*(i%4) if i%4 else 21.48+.27*(i%3),.25])
func configure(index,battery):
 if current!=index:
  site.mesh=mesh_for("site"+str(index))
  current=index
  photo.set_shader_parameter("original",load("res://art/photos/%d.jpg"%index))
 low=battery
 sun.shadow_enabled=not low
 for j in moving.size():
  moving[j][0].visible=not low or (j%2==0 if j>=10 else j<6)
 lens.make_current()
 frame()
func frame():
 var target=Vector3(0,[6.3,6.1,5.6,2.65,6.65,5.1][maxi(0,current)],0)
 lens.position=Vector3(sin(yaw)*distance,elevation,cos(yaw)*distance)
 lens.look_at(target)
func update(phase,night,dusk,damp,fog,delta):
 ticker+=delta
 road_time+=delta*(1.-.22*damp-.15*fog)
 mat.set_shader_parameter("traffic",road_time*9.3)
 mat.set_shader_parameter("phase",ticker)
 for row in moving:
  var obj=row[0]
  if not obj.visible:continue
  var car=row[5]<.1
  var span=100. if car else 90.
  var t=(road_time if car else ticker)*row[2]
  obj.position=Vector3(row[1]*(fposmod(row[3]+t,span)-span*.5),row[5],row[4])
  if not car:obj.position.y+=absf(sin(ticker*6.25+row[4]*1.25))*.028
 lighting(phase,night,dusk,damp,fog)
func lighting(phase,night,dusk,damp,fog):
 if absf(last_update-phase)<.11:return
 last_update=phase
 if not is_route():photo.set_shader_parameter("night",night)
 if not is_route():photo.set_shader_parameter("wet",damp)
 mat.set_shader_parameter("dark",night)
 mat.set_shader_parameter("wet",damp)
 sky_mat.set_shader_parameter("dark",night)
 sky_mat.set_shader_parameter("dusk",dusk)
 sky_mat.set_shader_parameter("damp",damp)
 sky_mat.set_shader_parameter("phase",phase)
 sun.rotation_degrees=Vector3(-51+33*dusk,-42+sin(phase*.042)*29,0)
 sun.light_color=Color("fff4dd").lerp(Color("ffb267"),dusk).lerp(Color("95bfff"),night)
 sun.light_energy=(.72-damp*.44)*(1.-night*.85)
 env.ambient_light_color=Color("e7f0fa").lerp(Color("7496ce"),night)
 env.ambient_light_energy=.54-night*.24
 env.fog_density=.0024+fog*.024+damp*.003
 env.fog_light_color=Color("c3d4db").lerp(Color("38465a"),night)
