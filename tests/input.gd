extends SceneTree
const Sim=preload("res://state.gd")
var app
var errors=0
func _initialize():
 call_deferred("test")
func tap(x,y):
 var e=InputEventMouseButton.new()
 e.position=Vector2(x,y)
 e.button_index=MOUSE_BUTTON_LEFT
 e.pressed=true
 root.push_input(e,true)
 var release=e.duplicate()
 release.pressed=false
 root.push_input(release,true)
 await process_frame
func verify(ok,title):
 if not ok:
  printerr("FAIL "+title)
  errors+=1
 else:print("PASS "+title)
func test():
 app=load("res://main.tscn").instantiate()
 root.add_child(app)
 app.testing=true
 app.restart(false)
 print("dims ",app.dims)
 await process_frame
 await tap(app.dims.x*.5-245,app.dims.y-65)
 verify(app.panel=="Build","toolbar")
 await tap(app.dims.x*.5-235,app.dims.y*.5-165)
 verify(app.panel=="Confirm","project selection")
 await tap(app.dims.x*.5+107,app.dims.y*.5+141)
 verify(app.game.s.works.size()==1,"purchase")
 await tap(149,267)
 verify(app.panel=="Confirm" and app.pending==3,"mission shortcut")
 app.open("")
 await tap(app.dims.x-114,app.dims.y-70)
 verify(app.zoom>200,"state overview")
 var visible=0
 for tag in app.tags:
  if tag.visible:visible+=1
 verify(visible>=5,"state labels "+str(visible))
 for p in ["Reports","Cabinet","Menu","Help","Credits","Restart","Free","Districts"]:
  app.open(p)
  await process_frame
 app.open("")
 var before=app.zoom
 for i in 2:
  var e=InputEventScreenTouch.new()
  e.pressed=true
  e.index=i
  e.position=Vector2(450+i*100,500)
  root.push_input(e,true)
 var drag=InputEventScreenDrag.new()
 drag.index=1
 drag.position=Vector2(650,550)
 root.push_input(drag,true)
 verify(app.zoom<before and abs(app.angle)>0.01,"two-finger zoom and rotation")
 app.game.s.funds=200000
 for i in Sim.ITEMS.size():
  app.selected=3
  app.pending=i
  app.apply()
 verify(app.game.s.works.size()==21 and app.world.built.size()==21,"all 20 project visuals")
 for name_event in ["Monsoon","Festival season","Land auction","Rural services","Year in review","Election lost","Re-elected"]:
  app.game.s.event=name_event
  app.game.s.flood=1
  app.redraw()
  await process_frame
  app.resolve(true)
  verify(app.game.s.event=="","resolve "+name_event)
 app.open("Circuit")
 await process_frame
 for i in 6:
  app.visit(i)
  await process_frame
  verify(app.tour==i and app.world.near_site==i and app.world.facade.visible and not app.world.landmarks[i].visible,"tour "+str(i))
 app.visit(-1)
 verify(app.world.inside(Vector2(-9,15)) and not app.world.inside(Vector2(4,-12)),"lake alignment")
 verify(app.world.layer_nodes[4].size()>0 and app.world.traffic.size()>0,"OSM atlas and traffic")
 for i in 13:
  app.show_photo(i)
  await process_frame
  var texture=load("res://art/photos/%d.jpg"%i)
  verify(app.panel=="Photo" and texture.get_width()>300 and texture.get_width()<=2048 and app.Gallery.SOURCES[i][2].begins_with("https://commons.wikimedia.org/"),"offline photo and source "+str(i))
 app.open("")
 for i in 6:
  app.street_view(i)
  app.show_photo(i)
  await process_frame
  verify(app.street.photo.get_shader_parameter("original")==load("res://art/photos/%d.jpg"%i) and not app.world.active,"street texture and pause "+str(i))
  app.back_button()
  verify(app.street_mode and app.panel=="","return to street "+str(i))
 app.visit(-1)
 verify(app.world.near_site==-1 and app.world.landmarks.all(func(v):return v.visible),"far map detail restored")
 quit(errors)
