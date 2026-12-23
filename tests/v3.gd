extends SceneTree
const Sim=preload("res://state.gd")
var failed=0
func check(ok,desc):
 if ok:print("PASS ",desc)
 else:
  failed+=1
  printerr("FAIL ",desc)
func _initialize():
 call_deferred("test")
func test():
 var g=Sim.new()
 var old=g.s.duplicate(true)
 for key in ["survey","claimed","streak","contracts"]:old.erase(key)
 var path="user://legacy-v2-test.json"
 var f=FileAccess.open(path,FileAccess.WRITE)
 f.store_string(JSON.stringify(old))
 f.close()
 check(g.restore(path) and g.s.funds==1000 and g.s.claimed==-1,"v2 migration")
 check(not g.claim(0),"incomplete request rejected")
 g.s.funds=5000
 for q in 3:
  var job=g.proposal(0)
  for i in job[2]:g.build(job[0],i)
  var before=g.s.funds
  check(g.claim(0) and g.s.funds==before+50+10*q,"grant tier "+str(q))
  check(not g.claim(1) and not g.claim(0),"one reward per quarter "+str(q))
  for j in 3:
   g.tick()
   g.resolve()
 check(g.s.mandate==1 and g.s.streak==3,"three consecutive grants")
 for j in 3:g.tick()
 check(g.s.streak==0 and g.s.contracts==3,"missed quarter")
 check(g.reward_survey() and not g.reward_survey(),"survey limited to one grant per month")
 g.save_game(path)
 var other=Sim.new()
 check(other.restore(path) and other.s==g.s,"v3 progress roundtrip")
 DirAccess.remove_absolute(path)
 var app=load("res://main.tscn").instantiate()
 root.add_child(app)
 app.testing=true
 app.restart(false)
 await process_frame
 app.open("Requests")
 app.handle_request(0)
 check(app.panel=="Confirm","request navigates to project")
 app.apply()
 app.open("Requests")
 app.handle_request(0)
 app.apply()
 app.handle_request(0)
 check(app.game.s.contracts==1,"claim from request panel")
 for i in 6:
  app.street_view(i)
  check(app.street.lens.current and app.street.current==i and not app.world.visible,"street camera "+str(i))
 app.open("Sky")
 app.set_sky(0,3)
 app.set_sky(1,2)
 check(app.daylight()==22 and app.wetness==1.0,"night rain")
 app.set_sky(1,3)
 check(app.fog==1.0,"mist")
 app.set_sky(0,-1)
 app.set_sky(1,-1)
 app.open("")
 app.sky_time=0
 app.climate(0,true)
 var hour=app.daylight()
 app.climate(12)
 check(app.daylight()>hour,"clock progression")
 app.pause_game()
 hour=app.daylight()
 app.climate(6)
 check(app.daylight()==hour,"paused clock")
 app.pause_game()
 app.battery=false
 app.street.configure(5,false)
 app.redraw()
 app.start_survey()
 app.climate(.1)
 app.survey_update(.1)
 for target in app.targets:
  if target.visible:
   var event=InputEventMouseButton.new()
   event.button_index=MOUSE_BUTTON_LEFT
   event.position=target.position+Vector2(31,31)
   event.pressed=true
   root.push_input(event,true)
   event=event.duplicate()
   event.pressed=false
   root.push_input(event,true)
   break
 check(app.scanned.size()==1,"survey button input")
 app.survey_update(26)
 check(app.survey_seconds==0 and app.game.s.survey==-1,"survey timeout and retry")
 app.battery=true
 app.street.configure(5,true)
 app.redraw()
 check(not app.street.sun.shadow_enabled and app.street.moving.filter(func(r):return r[0].visible).size()==18,"battery mode")
 app.start_survey()
 var start=app.game.s.funds
 for j in 160:
  app.climate(.1)
  app.survey_update(.1)
  for k in app.targets.size():
   if app.targets[k].visible:app.count_vehicle(k)
   if app.survey_seconds==0:break
  if app.survey_seconds==0:break
 check(app.game.s.funds==start+15 and app.scanned.size()==5,"five visible targets earn a grant")
 app.start_survey()
 check(app.survey_seconds==0,"survey duplicate blocked")
 app.back_button()
 check(app.cam.current and not app.street.visible and app.world.visible,"map camera restored")
 app.visit(-1)
 app.street_view(0)
 app.game.s.month=2
 app.advance()
 check(not app.street_mode and app.game.s.event=="Monsoon","weather event interrupts street view")
 quit(failed)
