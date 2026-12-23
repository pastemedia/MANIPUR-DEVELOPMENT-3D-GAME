extends "res://street.gd"

var rider
var taxi
var strips=[]
var hills
var museum
var express=false
var bay=2.45
var rider_material
var route_camera=0
var front_near
var front_far
var standing=[]
var distant=[]
var stop_label
var brake_light=0.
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
 mat.set_shader_parameter("portico",preload("res://art/photos/13.jpg"))
 mat.set_shader_parameter("bazaar",preload("res://art/photos/14.jpg"))
 front_near=mesh_for("paona")
 front_far=mesh_for("block_far")
 museum=make("museum")
 museum.position.z=-119.
 var plaque=Label3D.new()
 plaque.font=preload("res://art/NotoSans-Bold.ttf")
 plaque.text="K A N G L A    M U S E U M"
 plaque.font_size=58
 plaque.outline_size=11
 plaque.pixel_size=.0083
 plaque.position=Vector3(0,5.7,2.96)
 museum.add_child(plaque)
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
 make("lane")
 for j in 6:standing.append(mesh_for("walk"+str(j)))
 for j in 3:distant.append(mesh_for("distant"+str(j)))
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
 stop_label=sign_label
 sign_label.text="AUTO"
 sign_label.font=preload("res://art/NotoSans-Bold.ttf")
 sign_label.font_size=54
 sign_label.pixel_size=.0047
 sign_label.position=Vector3(-4.58,2.88,-1.86)
 stop.add_child(sign_label)
 rider=make("walk3")
 rider_material=mat.duplicate()
 rider_material.set_shader_parameter("passenger",true)
 rider.material_override=rider_material
 reset_run()
func switch_route():
 if started and result=="":return
 express=not express
 reset_run()
func reset_run():
 stops=[19.,46.,74.,104.] if express else [16.,45.,80.]
 bay=1.7 if express else 2.45
 museum.visible=express
 stop_label.text="TOUR" if express else "AUTO"
 stop.scale.z=bay/2.45
 brake_light=0.
 progress=0.
 drive=false
 velocity=0.
 boarded=0
 accurate=0
 boarding=0.
 clock=27. if express else 30.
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
   if boarded==stops.size():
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
 if gap< -bay:
  result="Missed the stop"
 elif velocity==0 and absf(gap)<=bay:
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
  var depth=-strips[j].position.z-progress
  strips[j].visible=depth> -37. and depth<(81. if low else 104.) and (not express or strips[j].position.z>= -108.)
  var block=front_far if depth>(55. if low else 67.) else front_near
  if strips[j].mesh!=block:strips[j].mesh=block
  if strips[j].visible:
   for signboard in strips[j].get_children():signboard.visible=depth<47.
 for j in traffic_cars.size():
  traffic_cars[j].position=Vector3(1.97,.054,14.-fposmod(23.+j*13.-road_time*7.-progress,117.)-progress)
  traffic_cars[j].visible=not (express and boarded==4) and (not low or j%2==0) and (not express or traffic_cars[j].position.z> -110.)
 for j in walkers.size():
  var direction=1. if j%4<2 else -1.
  var x=(5.15+.47*(j%3))*(-1 if j%2 else 1)
  walkers[j].position=Vector3(x,.26+absf(sin(ticker*6.25+j))*.022,10.-fposmod(13.+j*7.73+ticker*1.19*direction-progress,84.)-progress)
  var depth=-walkers[j].position.z-progress
  walkers[j].visible=not (express and boarded==4) and (not low or j%4<2) and depth> -5. and depth<(24. if low else 39.) and (not express or walkers[j].position.z> -107.)
  if walkers[j].visible:
   var detail=standing[j%6] if depth<(9. if low else 15.) else distant[j%3]
   if walkers[j].mesh!=detail:walkers[j].mesh=detail
 stop.visible=boarded<stops.size()
 rider.visible=stop.visible
 if stop.visible:
  stop.position.z=-stops[boarded]
  rider.mesh=standing[[3,0,5,1][boarded]]
  var t=1.-boarding/1.25 if boarding>0 else 0.
  var walk=smoothstep(0.,.88,t)
  var origin=Vector3(-4.94,.27,stop.position.z)
  var door=taxi.position+Vector3(-.61,.012,.25)
  rider.position=origin.lerp(door,walk)
  rider.position.y+=.24*smoothstep(.74,1.,t)
  rider.position.y+=.026*absf(sin(ticker*6.25))*sin(t*PI)
  rider.rotation.y=lerpf(-1.17,atan2(origin.z-door.z,door.x-origin.x),smoothstep(0.,.18,t))
  rider.scale.y=1.-.31*smoothstep(.75,1.,t)
  rider.visible=t<.94
  rider_material.set_shader_parameter("phase",ticker)
  rider_material.set_shader_parameter("wave",1.-smoothstep(0.,.16,t))
  rider_material.set_shader_parameter("stride",smoothstep(0.,.13,t)*(1.-smoothstep(.76,.95,t)))
 if express and boarded==4:
  lens.position=Vector3(2.86,2.45,-104.7)
  lens.look_at(Vector3(0,2.55,-116.))
  return
 if route_camera==2:
  lens.position=Vector3(.46,1.34,2.38-progress)
  lens.look_at(Vector3(-2.53,1.21,-.56-progress))
  return
 lens.position=Vector3(.05,2.32,5.88-progress) if not side_view else Vector3(-3.86,1.87,5.27-progress)
 lens.look_at(Vector3(-1.79,1.2,-1.41-progress) if not side_view else Vector3(-2.,1.22,-1.7-progress))
func update(phase,night,dusk,damp,fog,delta):
 ticker+=delta
 road_time+=delta*(1.-.22*damp)
 mat.set_shader_parameter("phase",ticker)
 mat.set_shader_parameter("traffic",road_time*7.)
 mat.set_shader_parameter("travel",progress)
 brake_light=move_toward(brake_light,1. if started and not drive else 0.,delta*12.)
 mat.set_shader_parameter("brake",brake_light)
 rider_material.set_shader_parameter("dark",night)
 rider_material.set_shader_parameter("wet",damp)
 lighting(phase,night,dusk,damp,fog)
 env.fog_density=.0075+fog*.024+damp*.003
 # Integrate in small steps so low FPS does not change braking accuracy.
 var remaining=minf(delta,.25)
 while remaining>0:
  var step=minf(.016,remaining)
  advance_route(step,damp)
  remaining-=step
 pose()
