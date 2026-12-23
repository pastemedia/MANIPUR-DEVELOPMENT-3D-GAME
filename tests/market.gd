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
 var g=app.game
 var path="user://market-test.json"
 var legacy=g.s.duplicate(true)
 legacy.erase("stalls")
 legacy.erase("leased")
 var f=FileAccess.open(path,FileAccess.WRITE)
 f.store_string(JSON.stringify(legacy))
 f.close()
 check(g.restore(path) and g.s.stalls==[] and g.s.leased==-1,"3.3 migration")
 check(not g.lease_market([0,1,3]) and not g.lease_market([1]),"invalid stalls")
 g.s.funds=53
 check(not g.lease_market([0,1,2]) and g.s.funds==53,"opening fee enforced")
 g.s.funds=1000
 await tap(app.dims.x-190,402)
 check(app.panel=="Hall" and not app.world.active,"market opens from map")
 check(g.market_yield(app.layout)==[245,5,6],"diversity trust bonus")
 await tap(140,app.dims.y-120)
 check(app.layout==[1,1,2] and g.s.stalls==[],"preview without committing")
 check(g.market_yield(app.layout)==[205,8,4],"two high demand goods")
 await tap(app.dims.x-350,44)
 check(app.panel=="Photo" and app.photograph==11,"market reference")
 app.back_button()
 check(app.panel=="Hall" and app.layout==[1,1,2],"return preserves preview")
 await tap(app.dims.x-228,app.dims.y-130)
 check(g.s.stalls==[1,1,2] and g.s.funds==946,"opening charged once")
 check(not g.lease_market([0,1,2]),"in-month lock")
 check(g.metrics(0)==[205,8,47,78],"West district totals")
 check(g.save_game(path) and g.restore(path) and g.s.stalls==[1,1,2] and g.s.leased==0,"market roundtrip")
 g.tick()
 check(g.s.funds==971,"monthly net applied")
 check(g.lease_market([0,0,2]) and g.s.funds==971,"free next-month reassignment")
 g.s.month=3
 check(g.demand()==2 and g.market_yield(g.s.stalls)==[285,7,0],"new quarter")
 g.s.works.append({"d":0,"i":0,"started":3})
 check(g.market_yield(g.s.stalls)[1]==9,"fish transport synergy")
 g.s.flood=0
 check(g.market_yield(g.s.stalls)[1]==7,"flood interrupts transport")
 g.s.stalls=[0,2,5]
 g.save_game(path)
 check(not g.restore(path),"invalid save rejected")
 DirAccess.remove_absolute(path)
 quit(errors)
