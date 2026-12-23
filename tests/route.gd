extends SceneTree
var errors=0
func check(ok,label):
 if ok:print("PASS ",label)
 else:
  printerr("FAIL ",label)
  errors+=1
func _initialize():call_deferred("test")
func tap(x,y):
 var e=InputEventMouseButton.new()
 e.position=Vector2(x,y)
 e.button_index=MOUSE_BUTTON_LEFT
 e.pressed=true
 root.push_input(e,true)
 var up=e.duplicate()
 up.pressed=false
 root.push_input(up,true)
 await process_frame
func test():
 var app=load("res://main.tscn").instantiate()
 root.add_child(app)
 app.testing=true
 app.game=preload("res://state.gd").new()
 app.speed=0
 app.redraw()
 await process_frame
 await tap(app.dims.x-190,338)
 var r=app.street
 check(app.riding and r.lens.current and not app.world.visible,"route camera")
 await tap(app.dims.x-150,app.dims.y-80)
 app.climate(.2)
 check(r.velocity>0 and r.progress>0,"accelerate")
 await tap(96,150)
 check(app.panel=="Photo" and app.photograph==14,"open street reference")
 var before=r.progress
 app.climate(1.)
 check(r.progress==before,"photo freezes driving")
 app.back_button()
 check(app.panel=="" and app.riding,"return to route")
 for j in 180:r.advance_route(.05,0.)
 check(r.result=="Missed the stop" and app.game.s.funds==1000,"overshoot")
 app.ride_action()
 check(not r.started and r.progress==0,"reset")
 r.started=true
 r.advance_route(31.,0.)
 check(r.result=="Time up","timeout")
 for rain in [0.,1.]:
  r.reset_run()
  for i in 1000:
   if r.result!="":break
   if r.boarding<=0 and ((not r.drive and r.velocity==0.) or (r.drive and r.prediction<.2)):app.ride_action()
   r.advance_route(.033,rain)
  app.refresh_ride()
  check(r.boarded==3 and r.accurate==3,"three perfect pickups rain "+str(rain))
  check(app.game.s.funds==1040,"one monthly grant")
 var path="user://route-test.json"
 app.game.save_game(path)
 var other=preload("res://state.gd").new()
 check(other.restore(path) and other.route_grant(3,3)==0,"restore route reward")
 other.tick()
 check(other.route_grant(3,0)==25,"new month")
 await tap(161,218)
 check(r.express and r.stops.size()==4 and r.clock==27.,"museum route selector")
 check(r.museum.visible and r.bay<2.45,"museum and tighter stops")
 for distance in r.stops:
  r.progress=distance
  r.pose()
  var connected=false
  for block in r.strips:
   if block.visible and block.position.z<=-distance and block.position.z+36>=-distance:connected=true
  check(connected,"pavement at "+str(distance))
 r.reset_run()
 check(r.front_far.get_faces().size()<r.front_near.get_faces().size()/3,"distant street geometry budget")
 check(r.distant[0].get_faces().size()<r.standing[0].get_faces().size()/5,"distant walker budget")
 var count=r.walkers.filter(func(w):return w.visible).size()
 r.quality(true)
 r.pose()
 check(r.walkers.filter(func(w):return w.visible).size()<count and not r.sun.shadow_enabled,"route battery budget")
 r.quality(false)
 r.pedal()
 r.switch_route()
 check(r.express,"no switching during a run")
 r.advance_route(28.,0.)
 check(r.result=="Time up","express timeout")
 for rain in [0.,1.]:
  r.reset_run()
  for i in 1200:
   if r.result!="":break
   if r.boarding<=0 and ((not r.drive and r.velocity==0.) or (r.drive and r.prediction<.18)):app.ride_action()
   r.advance_route(.033,rain)
   if r.boarding>0:r.pose()
  r.pose()
  app.refresh_ride()
  check(r.boarded==4 and r.accurate==4 and not r.rider.visible,"museum finish rain "+str(rain))
  check(app.game.s.funds==1095,"independent express reward")
 app.game.save_game(path)
 check(other.restore(path) and other.museum_grant(4,4)==0,"express reward persists")
 other.tick()
 other.s.sites.append(0)
 check(other.museum_grant(4,4)==65,"Kangla investment bonus")
 var legacy=app.game.s.duplicate(true)
 legacy.erase("museum_month")
 var file=FileAccess.open(path,FileAccess.WRITE)
 file.store_string(JSON.stringify(legacy))
 file.close()
 check(other.restore(path) and other.s.museum_month==-1 and other.s.ride==0,"3.4 migration keeps local award")
 r.reset_run()
 r.progress=18.7
 r.boarding=.65
 r.pose()
 check(r.rider.position.x> -4.94 and r.rider.position.x< -2.95 and r.rider.visible,"passenger walks to the door")
 app.cycle_view()
 app.cycle_view()
 check(r.route_camera==2 and r.lens.position.y<1.5,"third camera")
 DirAccess.remove_absolute(path)
 app.back_button()
 check(app.cam.current and not app.riding and app.speed==0,"restore camera and speed")
 app.street_view(2)
 check(app.street.current==2,"landmark scene after route")
 quit(errors)
