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
 check(app.panel=="Photo" and app.photograph==8,"open street reference")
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
 DirAccess.remove_absolute(path)
 app.back_button()
 check(app.cam.current and not app.riding and app.speed==0,"restore camera and speed")
 app.street_view(2)
 check(app.street.current==2,"landmark scene after route")
 quit(errors)
