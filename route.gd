extends "res://street.gd"

var rider
var taxi
var strips=[]
var hills
var road_surface=StandardMaterial3D.new()
var traffic_cars=[]
var walkers=[]
var stop
var progress=0.
var velocity=0.
var drive=false
var boarded=0
var accurate=0
var boarding=0.
var clock=30.
var started=false
var result=""
var stops=[16.,45.,80.]
var prediction=16.
var last_stop=""
var award=0
var side_view=false

func is_route():return true
func solid(parent,where,size,color):
 var node=MeshInstance3D.new()
 node.mesh=BoxMesh.new()
 node.mesh.size=size
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(color)
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 node.material_override=m
 parent.add_child(node)
 node.position=where
 return node
func _ready():
 super()
 site.free()
 hills=make("hills")
 mat.set_shader_parameter("market",true)
 lens.fov=51
 lens.far=136
 sun.directional_shadow_max_distance=42
 for j in 4:
  var frontage=make("paona")
  strips.append(frontage)
  for i in 4:
   var board=Label3D.new()
   var side=-1 if i%2==0 else 1
   board.text=["HANDLOOM","SPICES","TEA HOUSE","CRAFTS"][i]
   board.font=preload("res://art/NotoSans-Bold.ttf")
   board.font_size=68
   board.outline_size=14
   board.modulate=Color("fff7d2")
   board.outline_modulate=Color("152d32")
   board.pixel_size=.006
   board.position=Vector3(side*6.08,2.95,9.+18*floori(i/2.))
   board.rotation.y=-side*PI/2
   frontage.add_child(board)
 var road=MeshInstance3D.new()
 road.mesh=BoxMesh.new()
 road.mesh.size=Vector3(10,.08,270)
 road.position=Vector3(0,.005,-91)
 add_child(road)
 # Road only uses the asphalt material, no per-vertex tags.
 var asphalt=road_surface
 asphalt.albedo_texture=preload("res://art/photos/asphalt_02.jpg")
 asphalt.uv1_scale=Vector3(1.8,42,1)
 asphalt.albedo_color=Color("b1acac")
 road.material_override=asphalt
 for j in 35:
  var stripe=solid(self,Vector3.ZERO,Vector3(.077,.009,2.1),"d0c89f")
  stripe.position=Vector3(0,.054,10-j*5)
 taxi=make("auto")
 taxi.rotation.y=PI/2
 for j in 9:
  var car=make("auto" if j%3==0 else "car"+str(1+j%4))
  car.rotation.y=-PI/2
  car.visibility_range_end=62.
  traffic_cars.append(car)
 for j in 42:
  var person=make("walk"+str(j%6))
  person.rotation.y=PI/2 if j%4<2 else -PI/2
  person.visibility_range_end=39.
  walkers.append(person)
 stop=Node3D.new()
 add_child(stop)
 for side in [-1,1]:
  solid(stop,Vector3(-2.39,.068,side*2.45),Vector3(3.15,.018,.14),"ffce52")
  solid(stop,Vector3(-2.39+side*1.561,.068,0),Vector3(.092,.018,4.97),"ffce52")
 solid(stop,Vector3(-4.58,1.62,-1.99),Vector3(.09,2.82,.09),"34474a")
 solid(stop,Vector3(-4.58,2.88,-1.99),Vector3(.98,.98,.15),"f9bf32")
 solid(stop,Vector3(-4.58,2.88,-1.90),Vector3(.78,.78,.04),"12594e")
 var sign_label=Label3D.new()
 sign_label.text="AUTO"
 sign_label.font=preload("res://art/NotoSans-Bold.ttf")
 sign_label.font_size=54
 sign_label.pixel_size=.0047
 sign_label.position=Vector3(-4.58,2.88,-1.86)
 stop.add_child(sign_label)
 rider=make("walk3")
 rider.rotation.y=0.
 reset_run()
func reset_run():
 progress=0.
 drive=false
 velocity=0.
 boarded=0
 accurate=0
 boarding=0.
 clock=30.
 started=false
 result=""
 award=0
 prediction=stops[0]
 last_stop=""
 pose()
func quality(battery):
 low=battery
 sun.shadow_enabled=not low
 for j in walkers.size():
  walkers[j].visible=not low or j%4<2
  walkers[j].visibility_range_end=24. if low else 39.
 for j in traffic_cars.size():traffic_cars[j].visible=not low or j%2==0
 strips.back().visible=not low
 hills.position.z=-progress
 lens.make_current()
func pedal():
 if result!="" or boarding>0:return
 started=true
 drive=not drive
 last_stop=""
func advance_route(dt,rain):
 if result!="" or not started:return
 clock=maxf(0.,clock-dt)
 if clock<=0:
  result="Time up"
  return
 if boarding>0:
  boarding=maxf(0.,boarding-dt)
  if boarding<=0:
   boarded+=1
   if boarded==3:
    result="Route complete"
    return
   prediction=stops[boarded]-progress
  return
 var decel=6.5-rain*1.6
 var old=velocity
 velocity=move_toward(velocity,8.6 if drive else 0.,dt*(4.4 if drive else decel))
 progress+=(old+velocity)*.5*dt
 var gap=stops[boarded]-progress
 prediction=gap-velocity*velocity/(2.*decel)
 if gap< -2.45:
  result="Missed the stop"
 elif velocity==0 and absf(gap)<=2.45:
  boarding=1.25
  if absf(gap)<=.8:
   accurate+=1
   last_stop="Perfect stop   +₹5 Cr"
  else:last_stop="Passenger boarding"
func pose():
 hills.position.z=-progress
 taxi.position=Vector3(-2.38,.054,-progress)
 for j in strips.size():
  strips[j].position.z=-36.*(j+floor((progress-10.)/36.))
  strips[j].visible=strips[j].position.z+progress<37 and strips[j].position.z+progress> (-81 if low else -104)
 for j in traffic_cars.size():
  traffic_cars[j].position=Vector3(1.97,.054,14.-fposmod(23.+j*13.-road_time*7.-progress,117.)-progress)
 for j in walkers.size():
  var direction=1. if j%4<2 else -1.
  var x=(5.15+.47*(j%3))*(-1 if j%2 else 1)
  walkers[j].position=Vector3(x,.26+absf(sin(ticker*6.25+j))*.022,10.-fposmod(13.+j*7.73+ticker*1.19*direction-progress,84.)-progress)
 stop.visible=boarded<3
 rider.visible=stop.visible
 if stop.visible:
  stop.position.z=-stops[boarded]
  rider.position=Vector3(-4.98,.27,stop.position.z)
  if boarding>0:rider.position=rider.position.lerp(taxi.position,1.-boarding/1.25)
 lens.position=Vector3(.05,2.32,5.88-progress) if not side_view else Vector3(-3.86,1.87,5.27-progress)
 lens.look_at(Vector3(-1.79,1.2,-1.41-progress) if not side_view else Vector3(-2.,1.22,-1.7-progress))
func update(phase,night,dusk,damp,fog,delta):
 ticker+=delta
 road_time+=delta*(1.-.22*damp)
 mat.set_shader_parameter("phase",ticker)
 road_surface.roughness=lerpf(.91,.22,damp)
 road_surface.albedo_color=Color("b1acac").lerp(Color("747885"),damp)
 lighting(phase,night,dusk,damp,fog)
 env.fog_density=.0075+fog*.024+damp*.003
 # Integrate in small steps so low FPS does not change braking accuracy.
 var remaining=minf(delta,.25)
 while remaining>0:
  var step=minf(.016,remaining)
  advance_route(step,damp)
  remaining-=step
 pose()
