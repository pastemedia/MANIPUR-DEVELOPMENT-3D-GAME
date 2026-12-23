extends Node3D
const Sim=preload("res://state.gd")
var game=Sim.new()
var world=preload("res://world.gd").new()
var cam=Camera3D.new()
var focus=Vector2(-7,2)
var angle=0.0
var zoom=42.0
func camera():
 cam.size=zoom
 var target=world.pos(focus)
 cam.position=target+Vector3(0,lerpf(106,182,smoothstep(1.0,18.0,zoom)),175).rotated(Vector3.UP,angle)
 cam.look_at(target)
 cam.force_update_transform()
 world.lod(zoom)
 world.photo_detail(focus,zoom)
 dirty=true
const Icons=preload("res://icons.gd")
const INK=Color("122f36")
const NAVY=Color("102e35f8")
const PAPER=Color("fff9e9")
const GOLD=Color("ffca59")
const TEAL=Color("137364")
const MINT=Color("80e2b5")
const GREY=Color("557070")
const BOLD=preload("res://art/NotoSans-Bold.ttf")
const REG=preload("res://art/NotoSans-Regular.ttf")
const MONTHS=["Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec","Jan","Feb","Mar"]
var ui=Control.new()
var pins=Control.new()
var hud=Control.new()
var modal=Control.new()
var toast=Label.new()
var selected=1
var panel=""
var speed=1
var elapsed=0.0
var points={}
var dragging=false
var dims=Vector2(1440,810)
var tags=[]
var compact=false
var message_time=0.0
var pending=-1
var saved_scroll=0
var grid_scroll
var centre_tag
var dirty=true
var testing=false
var damaged=-1
var project_tags=[]
func _ready():
 get_tree().quit_on_go_back=false
 testing=OS.get_cmdline_user_args().has("photo")
 if not testing:game.restore()
 add_child(world)
 world.setup()
 for w in game.s.works:world.project(w,false)
 add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.far=600
 camera()
 var layer=CanvasLayer.new()
 add_child(layer)
 layer.add_child(ui)
 ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
 init_fx()
 for c in [pins,hud,modal]:
  ui.add_child(c)
  c.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui.add_child(toast)
 toast.mouse_filter=Control.MOUSE_FILTER_IGNORE
 toast.add_theme_font_override("font",BOLD)
 toast.add_theme_font_size_override("font_size",19)
 toast.add_theme_color_override("font_color",PAPER)
 toast.add_theme_stylebox_override("normal",style(INK,22))
 toast.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 toast.hide()
 get_viewport().size_changed.connect(resize)
 resize()
 if testing:
  await get_tree().process_frame
  await snap("game")
  if OS.get_cmdline_user_args().has("hall"):
   enter_hall()
   await snap("ima34")
   inspect_counter(1)
   hall.frame(1.)
   await snap("produce34")
   cycle_counter(0)
   apply_layout()
   toast.hide()
   await snap("market34")
   get_tree().quit()
   return
  if OS.get_cmdline_user_args().has("heritage"):
   enter_route()
   await snap("paona35")
   change_route()
   var r=street
   set_process(false)
   r.clock=12.
   r.accurate=2
   r.progress=73.5
   r.boarded=2
   r.prediction=.5
   r.started=true
   r.boarding=.72
   r.last_stop="Perfect stop   +₹5 Cr"
   r.pose()
   refresh_ride()
   await snap("walk35")
   r.boarding=0.
   r.progress=98.
   r.boarded=3
   r.prediction=6.
   r.clock=7.
   r.pose()
   refresh_ride()
   await snap("arrive35")
   r.boarded=4
   r.progress=104.
   r.result="Route complete"
   r.clock=3.
   r.pose()
   refresh_ride()
   await snap("museum35")
   get_tree().quit()
   return
  if OS.get_cmdline_user_args().has("auto"):
   enter_route()
   await snap("auto33")
   street.side_view=true
   street.advance_route(.01,0.)
   street.progress=14.
   street.prediction=2.
   street.started=true
   street.boarding=1.25
   street.last_stop="Passenger boarding"
   street.pose()
   await snap("near33")
   street.side_view=false
   street.reset_run()
   street.progress=31.
   street.prediction=14.
   street.boarded=1
   street.started=true
   street.pose()
   sky_cycle=3
   sky_slot=2
   street.last_update=-100
   climate(0,true)
   await snap("night33")
   get_tree().quit()
   return
  if OS.get_cmdline_user_args().has("pier"):
   open("Lake")
   show_photo(6)
   back_button()
   await snap("pier")
   for i in 3:
    lake_select(i)
    lake_fund()
   toast.hide()
   await snap("finished")
   get_tree().quit()
   return
  if OS.get_cmdline_user_args().has("photos"):
   for i in 6:
    street_view(i)
    await snap("actual%d"%i)
   show_photo(1)
   await snap("original")
   visit(-1)
   show_photo(6)
   await snap("lakephoto")
   get_tree().quit()
   return
  if OS.get_cmdline_user_args().has("v3"):
   street_view(1)
   await snap("v3day")
   start_survey()
   await snap("v3survey")
   survey_seconds=0
   toast.hide()
   sky_cycle=3
   sky_slot=2
   street_view(2)
   await snap("v3night")
   sky_slot=3
   sky_cycle=0
   street_view(3)
   await snap("v3fog")
   sky_slot=0
   sky_cycle=2
   street_view(0)
   await snap("v3dusk")
   visit(-1)
   open("Requests")
   await snap("requests")
   get_tree().quit()
   return
  open("Build")
  await snap("build")
  if OS.get_cmdline_user_args().has("tour"):
   visit(1)
   await snap("temple")
   visit(-1)
   focus=Vector2(-9,15)
   zoom=19
   camera()
   await snap("loktak")
  if OS.get_cmdline_user_args().has("full"):
   choose(0)
   await snap("confirm")
   apply()
   open("Districts")
   await snap("district")
   open("")
   zoom=246
   compact=true
   focus=Vector2.ZERO
   camera()
   await snap("state")
   for i in 3:game.tick()
   redraw()
   await snap("event")
  get_tree().quit()
func snap(file):
 await get_tree().process_frame
 await get_tree().process_frame
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_png("/tmp/"+file+".png")
func resize():
 dims=get_viewport().get_visible_rect().size
 redraw()
func style(bg,r,shadow=0):
 var s=StyleBoxFlat.new()
 s.bg_color=bg
 s.set_corner_radius_all(r)
 s.shadow_size=shadow
 s.shadow_color=Color(0.02,0.08,0.1,.25)
 s.shadow_offset=Vector2(0,shadow*.45)
 return s
func place(parent,c,x,y,w,h):
 parent.add_child(c)
 c.position=Vector2(x,y)
 c.size=Vector2(w,h)
 c.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return c
func box(parent,x,y,w,h,bg,r=14,shadow=0):
 var c=place(parent,Panel.new(),x,y,w,h)
 c.add_theme_stylebox_override("panel",style(bg,r,shadow))
 return c
func txt(parent,t,x,y,w,h,fs=19,color=INK,bold=true,center=false):
 var c=Label.new()
 c.text=t
 c.add_theme_font_override("font",BOLD if bold else REG)
 c.add_theme_font_size_override("font_size",fs)
 c.add_theme_color_override("font_color",color)
 c.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 if center:c.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 return place(parent,c,x,y,w,h)
func icon(parent,key,x,y,n,color):
 var c=TextureRect.new()
 c.texture=Icons.get_icon(key) if key!="crest" else preload("res://art/crest.svg")
 c.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 c.modulate=color
 return place(parent,c,x,y,n,n)
func button(parent,t,x,y,w,h,fn,bg=TEAL,fg=PAPER,key="",fs=20,r=14):
 var b=Button.new()
 b.focus_mode=Control.FOCUS_NONE
 b.add_theme_stylebox_override("normal",style(bg,r))
 b.add_theme_stylebox_override("hover",style(bg.lightened(.09),r))
 b.add_theme_stylebox_override("pressed",style(bg.darkened(.13),r))
 b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 place(parent,b,x,y,w,h)
 b.mouse_filter=Control.MOUSE_FILTER_STOP
 b.pressed.connect(fn)
 if key!="":
  icon(b,key,(w-27)/2 if t=="" else 16,(h-27)/2,27,fg)
 if t!="":
  var pad=38 if key!="" else 0
  txt(b,t,pad,0,w-pad,h,fs,fg,true,true)
 return b
func wipe(c):
 for child in c.get_children():
  c.remove_child(child)
  child.queue_free()
func notify(t):
 toast.text=t
 toast.size=Vector2(maxf(420,BOLD.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+52),54)
 toast.position=Vector2((dims.x-toast.size.x)/2,dims.y-184)
 toast.show()
 message_time=4
func save():
 if not testing and not game.save_game():notify("Unable to save to this device")
func _notification(what):
 if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:
  if is_node_ready():save()
 if what==NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
  back_button()
func back_button():
 if panel=="Photo" and photo_return!="":open(photo_return)
 elif street_mode and panel=="":visit(tour)
 else:open("Menu" if panel=="" else "")
func open(name):
 panel=name
 points.clear()
 dragging=false
 if name!="Build":saved_scroll=0
 redraw()
func comma(n):
 var t=str(n)
 if n<1000:return t
 var rem=t.right(3)
 t=t.left(-3)
 while t.length()>2:
  rem=t.right(2)+","+rem
  t=t.left(-2)
 return t+","+rem
func redraw():
 world.visible=not street_mode and panel not in ["Lake","Hall"]
 var ratio=.68 if battery else (.85 if OS.has_feature("android") else 1.)
 if ratio!=last_scale:
  get_viewport().scaling_3d_scale=ratio
  last_scale=ratio
 if street_mode and game.s.event!="":
  leave_street()
  focus=world.site_pos(tour)
  zoom=1.1
  camera()
 wipe(hud)
 wipe(modal)
 var w=dims.x
 var h=dims.y
 var s=game.s
 if damaged!=s.flood:
  damaged=s.flood
  world.flood(damaged)
 if street_mode:
  wipe(pins)
  tags.clear()
  world.active=panel=="" and speed>0
  if panel=="":
   if riding:route_hud()
   else:street_hud()
  else:
   var veil=box(modal,0,0,w,h,Color(0.02,.10,.13,.48),0)
   veil.mouse_filter=Control.MOUSE_FILTER_STOP
   if panel=="Photo":photo_panel()
   else:sky_picker()
  return
 var t=game.totals()
 var brand=box(hud,24,22,245,78,NAVY,20,8)
 icon(brand,"crest",9,8,62,Color.WHITE)
 txt(brand,"MANIPUR",79,6,155,40,28,PAPER)
 txt(brand,"CHIEF MINISTER",81,43,155,24,15,MINT)
 var top=box(hud,w/2-305,22,610,78,NAVY,20,8)
 for j in 3:
  var x=[19,243,444][j]
  if j>0:box(top,x-14,16,1,46,Color("446063"),0)
  var color=[GOLD,MINT,Color("ff9387")][j]
  icon(top,["coin","people","heart"][j],x,24,30,color)
  txt(top,["TREASURY","POPULATION","TRUST"][j],x+42,9,142,24,14,Color("bbd1c9"))
  txt(top,["₹"+comma(s.funds)+" Cr",comma(s.population),str(t[2])+"%"][j],x+42,30,165,39,24,PAPER)
 var time=box(hud,w-330,22,306,78,NAVY,20,8)
 txt(time,MONTHS[s.month%12]+" • Y"+str(1+int(s.month/12.0)),14,0,100,78,20,PAPER,true,true)
 button(time,"",124,11,52,56,pause_game,Color("28474b"),PAPER,"pause" if speed>0 else "play")
 button(time,str(maxi(speed,1))+"×",182,11,50,56,fast,Color("28474b"),GOLD)
 button(time,"",239,11,56,56,open.bind("Menu"),NAVY,PAPER,"menu")
 var nav=box(hud,w/2-328,h-106,656,84,NAVY,24,9)
 var x=11
 for pair in [["Build",135],["Districts",167],["Cabinet",158],["Reports",160]]:
  var a=pair[0]
  button(nav,a,x,10,pair[1],64,open.bind(a),GOLD if a=="Build" else NAVY,INK if a=="Build" else PAPER,a,21,16)
  x+=pair[1]+5
 if panel=="" and s.event=="":
  if tour<0:mission()
  circuit()
  sky_controls()
  button(hud,"Photo gallery",w-323,181,210,54,show_photo.bind(tour if tour>=0 else 6),NAVY,MINT,"Tourism",17)
  button(hud,"Ima Keithel",w-323,380,210,58,enter_hall,NAVY,GOLD,"Trade",18)
  button(hud,"Auto route",w-323,311,210,58,enter_route,GOLD,INK,"Roads",19)
  button(hud,"Loktak pier",w-323,246,210,54,open.bind("Lake"),NAVY,GOLD,"Nature",18)
  var slot_y=(211 if compact else 430)+72 if tour<0 else 487
  button(hud,"Street view",24,slot_y,329,60,street_view.bind(tour if tour>=0 else 1),GOLD,INK,"pin",20)
  var completed=game.s.claimed==int(game.s.month/3.)
  var available=not completed and (game.proposal(0)[2].is_empty() or game.proposal(1)[2].is_empty())
  button(hud,"Quarter complete" if completed else ("Claim district grant" if available else "District requests"),24,slot_y+70,329,57,open.bind("Requests"),NAVY,MINT,"check" if completed else "flag",19)
  var dock=box(hud,w-91,h/2-143,67,286,NAVY,23,7)
  for j in 4:
   var ctrl=button(dock,"",4,6+69*j,59,65,nav_cam.bind(j),NAVY,GOLD if j==0 else PAPER,["north","plus","minus","rotate"][j])
   if j==0:
    var arrow=ctrl.get_child(0)
    arrow.pivot_offset=Vector2(13.5,13.5)
    arrow.rotation=angle
   if j<3:box(dock,14,73+69*j,39,1,Color("435d5f"),0)
  var sel=box(hud,24,h-96,286,64,NAVY,18,6)
  button(sel,Sim.DISTRICTS[selected][0],4,3,278,58,open.bind("Districts"),NAVY,GOLD,"pin",20)
  txt(hud,"© OpenStreetMap contributors   •   Copernicus Sentinel data 2025",dims.x-572,h-22,561,20,13,PAPER).add_theme_constant_override("outline_size",4)
  button(hud,"State map" if zoom<135 else "Return",w-195,h-96,171,64,overview,NAVY,PAPER,"Districts",18,18)
 else:
  var shade=box(modal,0,0,w,h,Color(0.02,.10,.13,.48),0)
  shade.mouse_filter=Control.MOUSE_FILTER_STOP
  if s.event!="":briefing()
  else:dialog()
 world.active=panel=="" and s.event=="" and speed>0
 dirty=true
 labels()
func mission():
 var s=game.s
 var intro=not s.grant
 var p=box(hud,24,126,329,72 if compact else 290,PAPER,19,9)
 p.mouse_filter=Control.MOUSE_FILTER_STOP
 icon(p,"flag",18,22,26,TEAL)
 txt(p,"Connect Manipur" if intro else ("Free play" if s.sandbox else "Next election"),54,10,225,48,22)
 button(p,"",273,10,48,48,toggle_mission,Color("edead9"),INK,"plus" if compact else "minus")
 if compact:return
 var flags=game.goals()
 var rows=["Link Bishnupur by road","Open a clinic in Bishnupur","Build a school in Imphal West","Protect Loktak wetlands"]
 var sectors=["Roads","Health","Education","Nature"]
 if not intro:
  var t=game.totals()
  flags=[t[2]>=50,t[3]>=8,t[0]>=5000,s.wins>0]
  rows=["Public trust • "+str(t[2])+" / 50%","Districts reached • "+str(t[3])+" / 8","Bonus goal • 5,000 jobs","Terms won • "+str(s.wins)]
  sectors=["heart","Districts","Trade","flag"]
 box(p,20,66,289,7,Color("e3e1d1"),4)
 if flags.count(true)>0:box(p,20,66,289*flags.count(true)/4.0,7,TEAL,4)
 for j in 4:
  var row=button(p,"",10,81+j*39,309,39,goal.bind(j) if intro else open.bind("Reports"),PAPER)
  var disc=box(row,8,5,29,29,TEAL if flags[j] else Color("e1ecdb"),15)
  icon(disc,"check" if flags[j] else sectors[j],5,5,19,PAPER if flags[j] else TEAL)
  txt(row,rows[j],46,0,263,39,17,GREY if flags[j] else INK,false)
 box(p,19,246,290,1,Color("dfdfcf"),0)
 txt(p,"Reward   ₹120 Cr" if intro else ("Unlimited time" if s.sandbox else str(60-s.month%60)+" months to vote"),20,249,240,38,16,TEAL)
 txt(p,str(flags.count(true))+" / 4",249,249,63,38,16,GREY,true,true)
func goal(j):
 tour=-1
 select([1,1,0,1][j],false)
 choose([0,3,2,9][j])
func toggle_mission():
 compact=not compact
 redraw()
func pause_game():
 speed=1 if speed==0 else 0
 redraw()
func fast():
 speed=2 if speed<=1 else (4 if speed==2 else 1)
 redraw()
func nav_cam(j):
 match j:
  0:angle=0
  1:zoom=maxf(.64,zoom*.75)
  2:zoom=minf(250,zoom*1.35)
  3:angle+=PI/4
 camera()
 redraw()
func overview():
 tour=-1
 if zoom<135:
  zoom=246
  compact=true
  focus=Vector2.ZERO
 else:
  focus=world.centres[selected]
  zoom=42
  compact=false
 angle=0
 camera()
 redraw()
func select(d,build=true):
 tour=-1
 selected=d
 focus=world.centres[d]
 zoom=23
 camera()
 open("Build" if build else "")
func labels():
 wipe(pins)
 tags.clear()
 project_tags.clear()
 if riding or panel!="" or game.s.event!="":return
 for d in range(17):
  var lake=d==16
  var name_text="Loktak Lake" if lake else Sim.DISTRICTS[d][0]
  var sel=d==selected
  var size_t=15 if zoom>90 else 18
  var width=BOLD.get_string_size(name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,size_t).x+33
  var tag=place(pins,Control.new(),0,0,width,61)
  if lake:
   button(tag,name_text,0,15,width,43,open.bind("Lake"),Color("124853df"),PAPER,"",18)
  else:
   var color=GOLD if sel else Color("16383beb")
   box(tag,width/2-2,31,4,20,color,1)
   box(tag,width/2-8,46,16,16,PAPER,9,3)
   box(tag,width/2-5,49,10,10,color,6)
   button(tag,name_text,0,0,width,37,select.bind(d),color,INK if sel else PAPER,"",size_t,12)
  tags.append(tag)
 for i in game.s.works.size():
  var w=game.s.works[i]
  var marker=box(pins,0,0,39,39,TEAL,20,4)
  icon(marker,Sim.ITEMS[w.i][1],8,8,23,PAPER)
  project_tags.append(marker)
 position_tags()
 dirty=true
func position_tags():
 var used=[]
 var order=[selected]
 for i in 17:
  if i!=selected:order.append(i)
 for d in order:
  var tag=tags[d]
  var p=Vector2(-9,15) if d==16 else world.centres[d]
  var xy=cam.unproject_position(world.pos(p,.55))
  tag.position=xy-Vector2(tag.size.x/2,54 if d!=16 else 30)
  var rect=tag.get_rect()
  var show_it=rect.position.y>105 and rect.end.y<dims.y-105 and rect.position.x>=5 and rect.end.x<dims.x-6
  if (d==16 and zoom>70) or zoom<3 or (rect.end.x>dims.x-330 and rect.position.y<242):show_it=false
  if rect.intersects(Rect2(20,120,380,510 if tour>=0 else (310 if compact else 528))) or rect.intersects(Rect2(dims.x-96,dims.y/2-150,96,300)):show_it=false
  for other in used:
   if rect.grow(3).intersects(other):show_it=false
  tag.visible=show_it
  if show_it:used.append(rect)
 for i in project_tags.size():
  var loc=world.built[i].get_child(-1).position
  var marker=project_tags[i]
  marker.position=cam.unproject_position(loc+Vector3.UP*.78)-Vector2(19,39)
  marker.visible=zoom<32
 dirty=false
func _process(delta):
 climate(delta)
 if dirty and tags.size()>0:position_tags()
 if toast.visible:
  message_time-=delta
  if message_time<=0:toast.hide()
 if riding:
  if panel=="":refresh_ride()
  return
 if not world.active:return
 survey_update(delta)
 if survey_seconds>0:return
 elapsed+=delta*speed
 if elapsed>=180:advance()
func advance():
 elapsed=0
 game.tick()
 save()
 redraw()
 if game.events.size():
  notify(game.events.pop_back())
  game.events.clear()
func pan(diff):
 if street_mode:
  street.yaw=clampf(street.yaw-diff.x*.0028,-.73,.73)
  street.elevation=clampf(street.elevation+diff.y*.034,2.1,17.)
  street.frame()
  return
 focus-=Vector2(diff.x,diff.y*1.305).rotated(-angle)*zoom/dims.y
 focus=focus.clamp(Vector2(-105,-110),Vector2(105,110))
 camera()
 dirty=true
func _unhandled_input(e):
 if riding or panel!="" or game.s.event!="":return
 if e is InputEventMouseButton and e.device!=-1:
  if e.button_index==MOUSE_BUTTON_LEFT:dragging=e.pressed
  if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   if street_mode:
    street_zoom(.87 if e.button_index==4 else 1.15)
    return
   zoom=clampf(zoom*(.87 if e.button_index==4 else 1.15),.64,250)
   camera()
   redraw()
 if e is InputEventMouseMotion and e.device!=-1:
  if dragging:pan(e.relative)
  if not street_mode and e.button_mask&MOUSE_BUTTON_MASK_RIGHT:
   angle+=e.relative.x*.005
   camera()
   dirty=true
 if e is InputEventScreenTouch:
  if e.pressed:points[e.index]=e.position
  else:points.erase(e.index)
 if e is InputEventScreenDrag and points.has(e.index):
  if points.size()==1:pan(e.relative)
  elif points.size()==2:
   var j=points.keys()[0] if points.keys()[1]==e.index else points.keys()[1]
   var old=points[e.index]-points[j]
   var now=e.position-points[j]
   if now.length()>8 and old.length()>8:
    if street_mode:
     street_zoom(old.length()/now.length())
     points[e.index]=e.position
     return
    zoom=clampf(zoom*old.length()/now.length(),.64,250)
    angle+=old.angle_to(now)
    camera()
    dirty=true
  points[e.index]=e.position
func _input(e):
 if e is InputEventMouseButton and not e.pressed:dragging=false
 if e is InputEventScreenTouch and not e.pressed:points.erase(e.index)
 if e is InputEventKey and e.pressed and not e.echo and game.s.event=="":
  if e.keycode==KEY_ESCAPE:back_button()
  if e.keycode==KEY_SPACE and panel=="":pause_game()

func sheet(title,sub,width,height):
 var p=box(modal,(dims.x-width)/2,(dims.y-height)/2,width,height,PAPER,26,16)
 txt(p,title,33,17,width-106,46,30)
 txt(p,sub,35,66,width-55,31,18,GREY,false)
 if game.s.event=="":button(p,"",width-77,20,53,53,open.bind(""),Color("e8e8d9"),INK,"close")
 box(p,32,111,width-64,1,Color("dbdfd3"),0)
 return p
func dialog():
 var d=Sim.DISTRICTS[selected]
 var s=game.s
 match panel:
  "Circuit":site_list()
  "Requests":request_list()
  "Sky":sky_picker()
  "Photo":photo_panel()
  "Lake":lake_panel()
  "Hall":market_panel()
  "Build":
   var p=sheet("Build in "+d[0],"₹"+comma(s.funds)+" Cr available    •    Local priority: "+d[3]+"    •    Scroll for all 20 projects",874,683)
   button(p,"Change district",634,21,152,44,open.bind("Districts"),TEAL,PAPER,"",16)
   grid_scroll=place(p,ScrollContainer.new(),26,125,822,539)
   grid_scroll.mouse_filter=Control.MOUSE_FILTER_STOP
   grid_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
   var grid=Control.new()
   grid.custom_minimum_size=Vector2(790,10*108)
   grid_scroll.add_child(grid)
   for i in Sim.ITEMS.size():
    var a=Sim.ITEMS[i]
    var finished=exists(i)
    var card=button(grid,"",i%2*401,int(i/2.0)*108,390,98,choose.bind(i),Color("dfedda" if finished else "f0eddd"))
    box(card,13,19,60,60,Color("cde2cd"),17)
    icon(card,a[1],26,32,34,TEAL)
    txt(card,a[0],88,10,300,39,20)
    txt(card,"Completed" if finished else "₹"+str(game.quote(selected,i))+" Cr   •   "+str(a[4])+" jobs",88,48,283,35,17,TEAL)
    if finished:icon(card,"check",344,37,24,TEAL)
   grid_scroll.set_deferred("scroll_vertical",saved_scroll)
  "Districts":
   var p=sheet("Districts","Select a district to move the camera and choose a project. Figures are simulated.",1012,620)
   for i in 16:
    var m=game.metrics(i)
    var b=button(p,"",29+i%4*240,133+int(i/4.0)*118,231,108,select.bind(i),TEAL if selected==i else Color("e6ebd9"))
    txt(b,Sim.DISTRICTS[i][0],13,8,210,34,19,PAPER if selected==i else INK)
    txt(b,Sim.DISTRICTS[i][3],14,42,205,24,16,MINT if selected==i else TEAL)
    txt(b,str(m[2])+"% trust   •   "+str(m[0])+" jobs",14,70,215,28,15,PAPER if selected==i else GREY,false)
  "Confirm":
   var a=Sim.ITEMS[pending]
   var cost=game.quote(selected,pending)
   var p=sheet(a[0],d[0]+"   /   "+a[1],650,418)
   var desc={"Roads":"Improve access and raise local employment by 25%.","Education":"Expand learning access and increase public trust.","Health":"Improve treatment access and raise public trust.","Farming":"Create rural jobs and improve the local economy.","Trade":"Generate jobs at the cost of environmental quality.","Tourism":"Gain 210 extra jobs with a local nature project.","Housing":"Improve housing access at an environmental cost.","Nature":"Improve ecology and support tourism employment.","Safety":"Prevent monsoon damage in this district."}
   txt(p,desc[a[1]],34,128,585,51,18,INK,false)
   txt(p,"₹"+str(cost)+" Cr capital   •   ₹"+str(a[3])+" Cr monthly upkeep",34,183,570,41,21,TEAL)
   txt(p,str(a[4])+" base jobs   •   "+str(s.funds-cost)+" Cr remaining",34,229,565,38,18,GREY)
   button(p,"Back",33,318,175,66,open.bind("Build"),Color("e8e8d9"),INK)
   button(p,"Already built" if exists(pending) else ("Insufficient funds" if cost>s.funds else "Construct  •  ₹"+str(cost)+" Cr"),222,318,396,66,apply,GOLD,INK)
  "Cabinet":
   var p=sheet("Cabinet policy","Choose a budget priority. Discounts apply to future projects.",740,488)
   for i in 3:
    var name_p=["Balanced","Social","Growth"][i]
    var b=button(p,"",28,131+i*113,684,100,policy.bind(name_p),TEAL if name_p==s.policy else Color("e3e9d8"))
    txt(b,name_p,21,8,550,38,22,PAPER if name_p==s.policy else INK)
    txt(b,["₹17 Cr monthly grant. Standard project costs.","₹14 Cr grant. Save 15% on health, education and housing.","₹14 Cr grant. Save 15% on trade, tourism and farming."][i],21,48,630,36,18,PAPER if name_p==s.policy else INK,false)
    if name_p==s.policy:icon(b,"check",627,17,32,GOLD)
  "Reports":
   var t=game.totals()
   var m=game.metrics(selected)
   var p=sheet("Development report","Election target    •    Reach 8 districts and 50% trust by the end of year five.",763,578)
   for i in 6:
    var row_y=130+54*i
    txt(p,["Monthly balance","Jobs created","Districts reached","Statewide trust",d[0]+" ecology","Local service access"][i],35,row_y,375,43,20)
    txt(p,["₹"+str(t[1])+" Cr",comma(t[0]),str(t[3])+" / 16",str(t[2])+"%",str(m[3])+"%",("Improved" if game.has(selected,"Roads") and s.flood!=selected else "Limited")][i],504,row_y,225,45,20,TEAL)
   button(p,"View districts",32,476,313,68,open.bind("Districts"))
   button(p,"Advance one month",362,476,367,68,next_month,GOLD,INK)
  "Menu":
   var p=sheet("Chief Minister","Offline   •   Progress saves automatically after decisions and each month.",731,531)
   for i in 6:
    button(p,["Resume","Save game","Advance month","How to play","New campaign","Sandbox"][i],31+338*(i%2),131+int(i/2.0)*96,327,79,[open.bind(""),manual_save,next_month,open.bind("Help"),open.bind("Restart"),open.bind("Free")][i],TEAL if i<4 else Color("e6e7d5"),PAPER if i<4 else INK)
   button(p,"Mapzen terrain   •   DataMeet outline   •   Credits & licences",31,425,665,45,open.bind("Credits"),Color("e6e7d5"),INK,"",16)
   txt(p,"Geography simplified for play. All economic figures are fictional.",31,470,665,32,16,GREY,false,true)
  "Credits":
   var p=sheet("Credits & licences","Manipur • Chief Minister",896,650)
   var log_text=RichTextLabel.new()
   log_text.add_theme_font_override("normal_font",REG)
   log_text.add_theme_font_size_override("normal_font_size",18)
   log_text.add_theme_color_override("default_color",INK)
   log_text.text=FileAccess.get_file_as_string("res://NOTICE.txt")+"\n"+Engine.get_license_text()+"\n"+Engine.get_copyright_info().map(func(row):return str(row.name)).reduce(func(a,b):return a+", "+b,"")
   place(p,log_text,32,133,832,482)
   log_text.mouse_filter=Control.MOUSE_FILTER_STOP
  "Help":
   var p=sheet("How to play","Start with Connect Manipur to earn a ₹120 Cr grant.",740,512)
   for i in 6:
    txt(p,["Tap an objective to build its project in the right district.","Drag to pan. Pinch to zoom. Twist two fingers to rotate.","Tap a place name or Districts to choose where to build.","Roads boost jobs. Protect wetlands to increase tourism income.","Budget for upkeep. Storm drains protect against monsoons.","Win every five years with 50% trust across at least 8 served districts."][i],32,130+44*i,685,40,18,INK,false)
   button(p,"Return to map",30,421,680,61,open.bind(""))
  "Restart","Free":
   var p=sheet("Start a new "+("sandbox" if panel=="Free" else "campaign")+"?","This replaces your current save.",620,250)
   button(p,"Cancel",30,148,267,68,open.bind("Menu"))
   button(p,"Start over",315,148,274,68,restart.bind(panel=="Free"),GOLD,INK)
func exists(i):
 for a in game.s.works:
  if a.d==selected and a.i==i:return true
 return false
func choose(i):
 if panel=="Build":saved_scroll=grid_scroll.scroll_vertical
 pending=i
 open("Confirm")
func apply():
 tour=-1
 var error=game.build(selected,pending)
 if error:
  notify(error)
  return
 focus=world.project(game.s.works.back())
 zoom=6
 camera()
 save()
 open("")
 notify(game.events.pop_back() if game.events.size() else Sim.ITEMS[pending][0]+"   •   "+Sim.DISTRICTS[selected][0]+" complete")
func policy(value):
 game.s.policy=value
 save()
 open("")
 notify(value+" budget adopted")
func manual_save():
 open("")
 if game.save_game():notify("Progress saved on this device")
 else:notify("Could not save")
func next_month():
 open("")
 advance()
func restart(free):
 tour=-1
 game=Sim.new()
 sky_time=0.
 game.s.sandbox=free
 for c in world.built:c.queue_free()
 world.built.clear()
 focus=Vector2(-7,2)
 zoom=42
 selected=1
 angle=0
 elapsed=0
 speed=1
 compact=false
 camera()
 save()
 open("")
func briefing():
 var s=game.s
 var p=sheet(s.event,"Office of the Chief Minister   •   Year "+str(1+int(s.month/12.0)),720,340)
 var desc=""
 var choice="Continue"
 match s.event:
  "Monsoon":
   desc="Floods in "+Sim.DISTRICTS[s.flood][0]+" have cut road access. Pay for relief now\nor take two months of disruption and lose one trust point."
   choice="Wait it out"
   button(p,"Release ₹35 Cr" if s.funds>=35 else "Funds too low",32,234,319,70,resolve.bind(true),GOLD,INK)
  "Land auction":
   desc="Lease public land for ₹110 Cr. Rising prices will cost two trust\npoints in districts without housing. Holding land eases pressure."
   choice="Keep public land"
   button(p,"Lease land",32,234,319,70,resolve.bind(true),GOLD,INK)
  "Festival season":
   var venues=0
   for d in 16:
    if game.has(d,"Tourism"):venues+=1
   desc="Host a statewide festival for ₹60 Cr and gain public support.\nYour "+str(venues)+" tourism districts would return ₹"+str(45*venues)+" Cr in visitor spending."
   choice="Skip this year"
   button(p,"Host festival" if s.funds>=60 else "Funds too low",32,234,319,70,resolve.bind(true),GOLD,INK)
  "Rural services":
   desc="Fund mobile clinics for ₹80 Cr to rebuild trust, or direct the\ntransport grant to freight services and earn ₹25 Cr."
   choice="Fund freight"
   button(p,"Send clinics" if s.funds>=80 else "Funds too low",32,234,319,70,resolve.bind(true),GOLD,INK)
  "Year in review":
   desc=("You completed Connect Manipur." if s.grant else "Your remaining missions are still available.")+"\nPrepare for the vote in year five with 50% trust and 8 districts."
  "Election lost":
   desc="The mandate required 50% trust and 8 districts served.\nContinue this state in sandbox mode or start a new campaign."
   choice="Enter sandbox"
   button(p,"New campaign",32,234,319,70,restart.bind(false),GOLD,INK)
  "Re-elected":desc="A new five-year term begins with a ₹250 Cr grant.\nKeep improving public services to retain the mandate."
 txt(p,desc,34,125,652,88,19,INK,false)
 button(p,choice,367,234,320,70,resolve.bind(false))
func resolve(pay):
 game.resolve(pay)
 save()
 redraw()

var tour=-1
func visit(i):
 leave_street()
 tour=i
 if i<0:
  focus=Vector2(-7,2)
  selected=1
  zoom=42
  angle=0
 else:
  selected=Sim.SITES[i][3]
  focus=world.site_pos(i)
  zoom=.69
  angle=.31
 camera()
 open("")

func circuit():
 if tour<0:
  var y=211 if compact else 430
  var b=button(hud,"Heritage circuit    "+str(game.s.sites.size())+"/6",24,y,329,61,open.bind("Circuit"),NAVY,GOLD,"Tourism",19,17)
  b.tooltip_text="Visit six sites and fund local improvements"
  return
 var a=Sim.SITES[tour]
 var d=a[3]
 var paid=tour in game.s.sites
 var ready=game.has(d,a[5])
 var p=box(hud,24,126,370,346,PAPER,20,8)
 p.mouse_filter=Control.MOUSE_FILTER_STOP
 txt(p,"SITE 0"+str(1+tour)+"   /   HERITAGE CIRCUIT",22,17,280,30,16,TEAL)
 button(p,"",311,11,47,47,visit.bind(-1),Color("ebe9da"),INK,"close")
 txt(p,a[0],22,56,336,40,23)
 txt(p,Sim.DISTRICTS[d][0]+"    •    "+str(a[2])+"° N",23,98,325,30,17,GREY,false)
 txt(p,a[6],22,144,326,34,21)
 txt(p,"120 jobs   •   ₹1–2 Cr per month",22,178,335,31,17,TEAL)
 var title="Fund   •   ₹"+str(a[4])+" Cr" if ready else "Build "+a[5]+" first"
 button(p,"Funded" if paid else title,20,219,330,57,fund_site,GOLD if not paid else MINT,INK)
 button(p,"All sites",20,286,158,46,open.bind("Circuit"),TEAL,PAPER,"",17)
 button(p,"Next site",190,286,160,46,visit.bind((tour+1)%6),TEAL,PAPER,"",17)
func fund_site():
 var a=Sim.SITES[tour]
 if tour in game.s.sites:return
 if not game.has(a[3],a[5]):
  var i=tour
  tour=-1
  selected=a[3]
  choose([2,0,5,17,7,0][i])
  return
 var msg=game.invest(tour)
 save()
 redraw()
 notify(msg)
func site_list():
 var p=sheet("Heritage circuit","Fund six local improvements to earn a ₹150 Cr grant. Tap a site to visit.",890,598)
 for i in Sim.SITES.size():
  var a=Sim.SITES[i]
  var complete=i in game.s.sites
  var card=button(p,"",30+i%2*420,132+int(i/2.0)*148,409,137,visit.bind(i),Color("d7ead7" if complete else "edead9"))
  icon(card,"check" if complete else "pin",16,16,30,TEAL)
  txt(card,a[0],58,12,344,40,22)
  txt(card,a[6],21,56,380,31,18,INK,false)
  txt(card,"Funded" if complete else Sim.DISTRICTS[a[3]][0]+"   •   ₹"+str(a[4])+" Cr",21,92,365,33,17,TEAL)

var street
var street_mode=false
var sky_fx=ColorRect.new()
var fx=ShaderMaterial.new()
var weather_button
var sky_time=0.0
var sky_slot=-1
var sky_cycle=-1
var wetness=0.0
var fog=0.0
var battery=false
var weather_signature=""
var last_scale=1.0
const SKY=["Clear","Cloudy","Rain","Mist"]
const TIMES=["Morning","Noon","Sunset","Night"]
func init_fx():
 battery=FileAccess.file_exists("user://battery-mode")
 if OS.has_feature("android"):Engine.max_fps=30 if battery else 60
 fx.shader=preload("res://art/weather.gdshader")
 sky_fx.material=fx
 sky_fx.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui.add_child(sky_fx)
 sky_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func weather():
 if sky_slot>=0:return sky_slot
 var month=game.s.month%12
 var sequence=[0,1,0,3,0,1,0,2]
 if month>=2 and month<=5:sequence=[1,2,2,0,1,2,3,2]
 elif month>=7:sequence=[0,3,0,1,3,0,0,0]
 if game.s.flood>=0:return 2
 return sequence[(int(sky_time/34.)+game.s.month)%8]
func daylight():
 if sky_cycle!=-1:return [7.2,12.,17.85,22.][sky_cycle]
 return fposmod(9.+sky_time/6.,24.)
func climate(delta,instant=false):
 var run=panel=="" and game.s.event=="" and speed>0
 var dt=delta if run else 0.
 sky_time+=dt*maxi(speed,1)
 var hour=daylight()
 var alt=sin((hour-6.)*PI/12.)
 var night=1.-smoothstep(-.26,.23,alt)
 var amber=1.-smoothstep(.01,.39,absf(alt))
 var mode=weather()
 var change=1.0 if instant else dt*.43
 wetness=move_toward(wetness,[0.,.39,1.,.22][mode],change)
 fog=move_toward(fog,[0.,.07,.21,1.][mode],change)
 sky_fx.visible=not street_mode or wetness>.51
 fx.set_shader_parameter("phase",sky_time)
 fx.set_shader_parameter("night",night)
 fx.set_shader_parameter("damp",wetness)
 fx.set_shader_parameter("rain",smoothstep(.51,.93,wetness))
 fx.set_shader_parameter("amber",amber)
 fx.set_shader_parameter("mist",fog)
 fx.set_shader_parameter("street",street_mode)
 if street_mode:
  street.update(sky_time,night,amber,wetness,fog,dt)
 var label="%02d:%02d   •   %s"%[int(hour),int(hour*60)%60,SKY[mode]]
 if is_instance_valid(weather_button) and label!=weather_signature:
  weather_signature=label
  weather_button.text=label
func sky_controls():
 var b=button(hud,"",dims.x-234,116,210,54,open.bind("Sky"),NAVY,PAPER)
 weather_button=txt(b,"",0,0,210,54,19,PAPER,true,true)
 weather_signature=""
 climate(0.)
func sky_picker():
 var p=sheet("Sky & performance","Automatic weather follows the seasons. One day lasts 144 seconds at 1×.",818,498)
 for j in 2:
  txt(p,["Time of day","Weather"][j],33,125+j*111,740,31,19,TEAL)
  for i in 5:
   var on=(sky_slot if j else sky_cycle)==i-1
   var title="Auto" if not i else (SKY if j else TIMES)[i-1]
   button(p,title,33+151*i,166+j*111,143,55,set_sky.bind(j,i-1),TEAL if on else Color("e3e8d6"),PAPER if on else INK,"",17)
 button(p,"Battery saver   •   "+("On" if battery else "Off"),32,379,353,73,toggle_battery,NAVY,PAPER)
 button(p,"Return",402,379,380,73,open.bind(""),GOLD,INK)
func set_sky(row,pick):
 if row:sky_slot=pick
 else:sky_cycle=pick
 if street_mode:street.last_update=-100.
 climate(0,true)
 redraw()
func toggle_battery():
 battery=not battery
 if battery:
  var f=FileAccess.open("user://battery-mode",FileAccess.WRITE)
  if f:f.close()
 else:DirAccess.remove_absolute("user://battery-mode")
 if OS.has_feature("android"):Engine.max_fps=30 if battery else 60
 if riding:street.quality(battery)
 elif street_mode:street.configure(tour,battery)
 redraw()
func street_view(i):
 if not street:
  street=preload("res://street.gd").new()
  add_child(street)
 street_mode=true
 tour=i
 selected=Sim.SITES[i][3]
 world.hide()
 world.map_sun.visible=false
 street.show()
 street.configure(i,battery)
 street.last_update=-100
 climate(0,true)
 open("")
func leave_street():
 if not street_mode:return
 if riding:
  riding=false
  speed=ride_return_speed
  street.hide()
  street.queue_free()
  street=null
 survey_seconds=0
 targets.clear()
 street_mode=false
 if street:street.hide()
 world.show()
 world.map_sun.visible=true
 cam.make_current()
func street_hud():
 survey_ui()
 var w=dims.x
 var h=dims.y
 var place_name=Sim.SITES[tour][0]
 var head=box(hud,24,22,462,78,NAVY,20,6)
 button(hud,"Real photo",24,112,190,55,show_photo.bind(tour),NAVY,GOLD,"Tourism",18)
 txt(head,"STREET VIEW    /    "+str(tour+1)+" OF 6",20,7,408,24,14,MINT)
 txt(head,place_name,20,28,432,42,24,PAPER)
 button(hud,"Map",w-164,24,140,68,visit.bind(tour),NAVY,PAPER,"Districts")
 button(hud,"",w-232,24,61,68,pause_game,NAVY,PAPER,"pause" if speed else "play")
 sky_controls()
 var dock=box(hud,w/2-320,h-96,640,74,NAVY,21,7)
 button(dock,"Previous",9,8,142,58,street_view.bind((tour+5)%6),NAVY,PAPER,"",17)
 button(dock,"",156,8,58,58,street_zoom.bind(1.19),TEAL,PAPER,"minus")
 button(dock,"Site project",224,8,192,58,visit.bind(tour),GOLD,INK,"",19)
 button(dock,"",426,8,58,58,street_zoom.bind(.84),TEAL,PAPER,"plus")
 button(dock,"Next",490,8,141,58,street_view.bind((tour+1)%6),NAVY,PAPER,"",18)
func street_zoom(factor):
 street.distance=clampf(street.distance*factor,22.,55.)
 street.frame()
func request_list():
 var q=int(game.s.month/3.)
 var taken=game.s.claimed==q
 var p=sheet("District requests","Choose one grant this quarter. Every third consecutive grant adds trust, up to the mandate cap.",960,558)
 txt(p,"%d months left     •     %d consecutive grants     •     %d delivered"%[3-game.s.month%3,game.s.streak,game.s.contracts],35,121,865,42,19,TEAL)
 for j in 2:
  var order=game.proposal(j)
  var d=order[0]
  var tasks=order[2]
  var card=box(p,30+j*455,182,443,260,Color("e8ebda"),18)
  txt(card,Sim.DISTRICTS[d][0],18,12,400,43,24)
  txt(card,order[1],18,57,416,31,19,TEAL)
  var cost=0
  var names=[]
  for i in tasks:
   cost+=game.quote(d,i)
   names.append(Sim.ITEMS[i][0])
  txt(card," + ".join(names) if names.size() else "All requirements met",18,99,415,35,17,INK,false)
  txt(card,"Cost ₹%d Cr    •    Grant ₹%d Cr"%[cost,order[3]],18,137,416,34,17,GREY)
  button(card,"Quarter closed" if taken else ("Claim grant" if tasks.is_empty() else "Review next project"),16,184,411,59,handle_request.bind(j),Color("cdd7c8") if taken else GOLD,INK)
 button(p,"Advance a month",30,463,899,66,next_month,TEAL,PAPER)
func handle_request(j):
 if game.s.claimed==int(game.s.month/3.):return
 var order=game.proposal(j)
 if order[2].size():
  selected=order[0]
  tour=-1
  focus=world.centres[selected]
  zoom=18
  camera()
  choose(order[2][0])
 elif game.claim(j):
  save()
  open("")
  notify("Grant earned   •   ₹"+str(order[3])+" Cr")

var survey_seconds=0.
var scanned={}
var targets=[]
var remaining_label
func start_survey():
 if survey_seconds>0 or game.s.survey==game.s.month:return
 survey_seconds=25.
 scanned.clear()
 if not speed:speed=1
 street.distance=43
 street.elevation=7.3
 street.yaw=.18
 street.frame()
 redraw()
 notify("Tap 5 different vehicles in 25 seconds   •   ₹15 Cr")
func survey_ui():
 targets.clear()
 if survey_seconds<=0:
  var done=game.s.survey==game.s.month
  button(hud,"Survey complete" if done else "Traffic survey",24,dims.y-92,260,65,start_survey,NAVY,MINT if done else GOLD,"Reports",18)
  return
 var card=box(hud,24,dims.y-99,285,78,NAVY,17)
 txt(card,"TAP THE VEHICLES",17,4,258,26,14,MINT)
 remaining_label=txt(card,"",17,28,260,43,21,PAPER)
 for j in 10:
  var b=button(hud,"",0,0,63,63,count_vehicle.bind(j),Color("ffc94dd9"),INK,"plus",18,32)
  b.action_mode=BaseButton.ACTION_MODE_BUTTON_PRESS
  targets.append(b)
 survey_update(0.)
func survey_update(dt):
 if survey_seconds<=0 or not street_mode or panel!="":return
 survey_seconds=maxf(0,survey_seconds-dt)
 if survey_seconds==0:
  redraw()
  notify("Survey ended   •   Try again anytime")
  return
 remaining_label.text="%d / 5     •     %d seconds"%[scanned.size(),ceili(survey_seconds)]
 for j in targets.size():
  var obj=street.moving[j][0]
  var pos=obj.position+Vector3.UP*(1.44 if j%5==3 else .95)
  var loc=street.lens.unproject_position(pos)
  var target=targets[j]
  target.visible=speed>0 and obj.visible and not scanned.has(j) and not street.lens.is_position_behind(pos) and Rect2(31,188,dims.x-62,dims.y-320).has_point(loc)
  target.position=loc-Vector2(31,31)
func count_vehicle(j):
 if survey_seconds<=0 or scanned.has(j) or not speed or not targets[j].visible:return
 scanned[j]=true
 targets[j].hide()
 if scanned.size()==5:
  survey_seconds=0
  if game.reward_survey():
   save()
   notify("Traffic survey complete   •   ₹15 Cr earned")
  redraw()

var photograph=0
var photo_return=""
const Gallery=preload("res://photos.gd")
func show_photo(index):
 if panel!="Photo":photo_return=panel if panel in ["Lake","Hall"] else ""
 photograph=posmod(index,Gallery.SOURCES.size())
 open("Photo")
func photo_panel():
 var credit=Gallery.SOURCES[photograph]
 var names=["Kangla Gate","Shree Govindajee Temple","Nupi Keithel","Imphal War Cemetery","INA Memorial, Moirang","Imphal Airport","Loktak Lake","Loktak Lake • Floating phumdis","Paona Bazaar, Imphal","Imphal • Auto stand","Imphal • Market crowds","Ima Keithel • Handloom","Ima Keithel • Produce and fish","Kangla Museum, Imphal","Paona Bazaar, Imphal"]
 var w=dims.x
 var h=dims.y
 var back=box(modal,0,0,w,h,Color("081c22"),0)
 back.mouse_filter=Control.MOUSE_FILTER_STOP
 var pic=TextureRect.new()
 pic.texture=load("res://art/photos/%d.jpg"%photograph)
 pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 place(back,pic,94,85,w-188,h-184)
 txt(back,names[photograph],30,14,w-460,55,29,PAPER)
 txt(back,"PHOTO   %02d / %02d"%[photograph+1,Gallery.SOURCES.size()],w-335,17,220,48,18,MINT,true,true)
 button(back,"",w-84,11,60,60,open.bind(photo_return),TEAL,PAPER,"close")
 button(back,"‹",18,h*.5-39,64,78,show_photo.bind(photograph-1),TEAL,PAPER,"",38)
 button(back,"›",w-82,h*.5-39,64,78,show_photo.bind(photograph+1),TEAL,PAPER,"",38)
 txt(back,"© "+credit[0]+"    •    "+credit[1]+"    •    Wikimedia Commons",30,h-89,w-415,38,19,PAPER)
 txt(back,credit[3]+"    •    "+credit[2],30,h-49,w-415,29,15,MINT,false)
 button(back,"Return to route" if riding else "Return to market" if photo_return=="Hall" else "Return to pier" if photo_return=="Lake" else "Return to street" if street_mode else "Return to map",w-291,h-81,260,61,open.bind(photo_return),GOLD,INK)

var lake_id=1
func lake_select(i):
 lake_id=i
 open("Lake")
func lake_fund():
 var err=game.lake_build(lake_id)
 if err!="":
  notify(err)
  return
 save()
 redraw()
 notify(Sim.LAKE[lake_id][0]+" opened in Bishnupur")
func lake_panel():
 var h=dims.y
 var w=dims.x-430
 var scene=box(modal,0,0,dims.x,h,NAVY,0)
 scene.mouse_filter=Control.MOUSE_FILTER_STOP
 var pic=TextureRect.new()
 pic.texture=preload("res://art/photos/6.jpg")
 pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 pic.material=ShaderMaterial.new()
 pic.material.shader=preload("res://art/lake.gdshader")
 pic.material.set_shader_parameter("aspect",w/h)
 place(scene,pic,0,0,w,h)
 var frame=place(scene,SubViewportContainer.new(),0,0,w,h)
 frame.stretch=true
 frame.stretch_shrink=2 if battery else 1
 var vp=SubViewport.new()
 vp.own_world_3d=true
 vp.transparent_bg=true
 frame.add_child(vp)
 var pier=preload("res://lake.gd").new()
 vp.add_child(pier)
 var projects=game.s.lake.duplicate()
 var active=lake_id in projects
 if not active:projects.append(lake_id)
 pier.setup(projects)
 var nameplate=box(scene,24,24,325,92,NAVY,18)
 txt(nameplate,"BISHNUPUR    /    LOKTAK LAKE",19,9,295,27,15,MINT)
 txt(nameplate,"Loktak pier",18,33,290,50,32,PAPER)
 button(scene,"Real photo",w-202,24,178,57,show_photo.bind(6),NAVY,PAPER,"Tourism",17)
 var credit=box(scene,0,h-57,w,57,NAVY,0)
 txt(credit,"Lake photo © Harvinder Chandigarh   •   CC BY-SA 4.0   •   Simulated waterfront",17,0,w-30,57,15,PAPER,false)
 var a=Sim.LAKE[lake_id]
 var status=box(scene,24,h-134,355,55,NAVY,15)
 txt(status,("OPERATING" if active else "PREVIEW")+"    /    "+a[0],14,0,329,55,17,MINT if active else GOLD,true,true)
 var p=box(scene,w,0,430,h,PAPER,0)
 txt(p,"Lake projects",26,19,312,50,30)
 button(p,"",349,19,56,56,open.bind(""),INK,PAPER,"close")
 txt(p,"₹"+comma(game.s.funds)+" Cr available   •   "+str(game.s.lake.size())+" of 3 open",27,72,378,36,19,GREY)
 for i in 3:
  var data=Sim.LAKE[i]
  var chosen=i==lake_id
  var row=button(p,"",24,128+78*i,382,68,lake_select.bind(i),TEAL if chosen else Color("e4e9dd"))
  txt(row,data[0],16,0,242,68,19,PAPER if chosen else INK)
  txt(row,"Open" if i in game.s.lake else "₹%d Cr"%data[1],252,0,117,68,18,GOLD if chosen else TEAL,true,true)
 txt(p,a[6],27,370,380,46,18,INK,false)
 var metrics=game.metrics(1)
 for i in 4:
  var col=box(p,25+i%2*196,428+floori(i/2.)*84,184,76,Color("e9ecdf"),12)
  txt(col,["JOBS","NET / MONTH","LOCAL TRUST","ECOLOGY"][i],14,6,160,23,14,GREY)
  var effect=a[i+2]
  var val="%+d"%effect+[""," Cr"," pts"," pts"][i]
  txt(col,val,14,27,164,42,24,TEAL if effect>0 else Color("a44c34"))
 var block=game.lake_block(lake_id)
 txt(p,("District ecology   %d / 100"%metrics[3]) if active else ("Ecology   %d → %d / 100"%[metrics[3],game.metrics(1,lake_id)[3]]),26,598,376,32,18)
 box(p,26,637,376,9,Color("d4dcce"),4)
 box(p,26,637,3.76*metrics[3],9,TEAL,4)
 txt(p,block if block!="" else "Keep ecology at 60 or above to expand.",26,656,380,38,16,GREY)
 if block=="":
  button(p,"Fund for ₹%d Cr"%a[1],24,h-96,382,68,lake_fund,GOLD,INK)
 else:
  button(p,"Return to map",24,h-96,382,68,open.bind(""))

var riding=false
var ride_info
var ride_hint
var ride_distance
var pedal_text
var pedal_button
var ride_cursor
var ride_return_speed=1
var switch_button
func change_route():
 street.switch_route()
 redraw()
func enter_route():
 if street:
  street.hide()
  street.queue_free()
 ride_return_speed=speed
 speed=1
 world.hide()
 world.map_sun.visible=false
 riding=true
 street_mode=true
 street=preload("res://route.gd").new()
 add_child(street)
 street.quality(battery)
 climate(0,true)
 open("")
func cycle_view():
 street.route_camera=(street.route_camera+1)%3
 street.side_view=street.route_camera==1
 street.pose()
func ride_action():
 if street.result!="":
  street.reset_run()
  speed=1
  redraw()
  return
 if not speed:
  pause_game()
  return
 if not street.drive and street.velocity>0:return
 street.pedal()
 refresh_ride()
func route_hud():
 var w=dims.x
 var h=dims.y
 var head=box(hud,24,22,365,89,NAVY,19)
 txt(head,"IMPHAL    /    KANGLA" if street.express else "IMPHAL    /    PAONA BAZAAR",18,6,338,29,15,MINT)
 txt(head,"Museum express" if street.express else "Auto-rickshaw route",18,31,340,49,26,PAPER)
 switch_button=button(hud,"Local route" if street.express else "Museum express",24,192,336,58,change_route,GOLD,INK,"flag",18)
 button(hud,"Photos",24,124,162,56,show_photo.bind(13 if street.express else 14),NAVY,PAPER,"Tourism",18)
 button(hud,"Camera",196,124,164,56,cycle_view,NAVY,GOLD,"rotate",18)
 button(hud,"Map",w-161,22,137,68,visit.bind(tour),NAVY,PAPER,"Districts")
 button(hud,"",w-231,22,60,68,pause_game,NAVY,PAPER,"pause" if speed else "play")
 sky_controls()
 var info=box(hud,w*.5-196,22,392,78,NAVY,20)
 ride_info=txt(info,"",4,0,384,78,21,PAPER,true,true)
 var bar=box(hud,24,h-139,w-333,116,NAVY,20)
 ride_distance=txt(bar,"",22,10,bar.size.x-43,41,23,GOLD)
 ride_hint=txt(bar,"",22,51,bar.size.x-43,35,18,PAPER,false)
 box(bar,22,93,bar.size.x-44,6,GREY,3)
 box(bar,(bar.size.x-44)*.41+22,90,(bar.size.x-44)*.18,12,MINT,4)
 ride_cursor=box(bar,22,84,8,24,GOLD,4)
 pedal_button=button(hud,"",w-290,h-139,266,116,ride_action,GOLD,INK,"",26,20)
 pedal_text=txt(pedal_button,"GO",0,0,266,116,30,INK,true,true)
 pedal_button.action_mode=BaseButton.ACTION_MODE_BUTTON_PRESS
 refresh_ride()
func refresh_ride():
 var r=street
 switch_button.visible=not r.started or r.result!=""
 ride_info.text="%d / %d riders     •     %02d s     •     %d km/h"%[r.boarded,r.stops.size(),ceili(r.clock),roundi(r.velocity*3.6)]
 ride_cursor.position.x=18+(dims.x-377)*clampf(.5-r.prediction*.09/r.bay,0.,1.)
 var cue=absf(r.prediction)<=r.bay
 var text="BRAKE" if r.drive else "GO"
 ride_distance.text="Next passenger   •   %.1f m"%maxf(0.,r.stops[mini(r.boarded,r.stops.size()-1)]-r.progress)
 ride_hint.text="Tap GO, then BRAKE when the gold marker enters the green zone."
 if r.result!="":
  if r.boarded==r.stops.size() and not r.award:
   r.award=game.museum_grant(r.boarded,r.accurate) if r.express else game.route_grant(r.boarded,r.accurate)
   if r.award:save()
   else:r.award=-1
  text="REPLAY"
  ride_distance.text=r.result
  ride_hint.text="Stop inside each yellow bay before time runs out."
  if r.boarded==r.stops.size():
   ride_hint.text="%d perfect stops   •   "%r.accurate+("₹%d Cr earned"%r.award if r.award>0 else "This month’s grant already collected")
 elif not speed:
  text="RESUME"
  ride_hint.text="Route paused"
 elif r.boarding>0:
  text="WAIT"
  ride_hint.text=r.last_stop
 elif r.drive:
  ride_hint.text="BRAKE NOW   •   Aim for the centre for a ₹5 Cr bonus." if cue else "Keep going until the marker reaches green." if r.prediction>0 else "Brake earlier on your next attempt."
 elif r.velocity>0:
  text="SLOWING"
  ride_hint.text="Braking for the passenger…"
 elif not r.started:
  ride_distance.text="Pick up 3 riders   •   "+("Practice run" if game.s.ride==game.s.month else "Earn ₹25–40 Cr")
  if r.express:
   ride_distance.text="4 riders   •   27 seconds   •   "+("Practice run" if game.s.museum_month==game.s.month else ("Earn ₹45–65 Cr" if 0 in game.s.sites else "Earn ₹35–55 Cr"))
   ride_hint.text="Smaller bays. Brake in green. Funding Kangla adds ₹10 Cr to your grant."
 pedal_text.text=text
 if pedal_button.get_meta("state","")!=text+str(cue):
  pedal_button.set_meta("state",text+str(cue))
  var bg=MINT if cue and r.drive else (Color("ffa17d") if r.drive else GOLD)
  for k in ["normal","hover","pressed"]:pedal_button.add_theme_stylebox_override(k,style(bg,20))

var hall
var layout=[]
var close_counter=-1
var booth_labels=[]
var trading_stats=[]
var confirm_trade
var trade_status
var trade_note
func enter_hall():
 close_counter=-1
 layout=[0,1,2] if game.s.stalls.is_empty() else game.s.stalls.duplicate()
 open("Hall")
func market_panel():
 var w=dims.x
 var h=dims.y
 var bg=box(modal,0,0,w,h,INK,0)
 bg.mouse_filter=Control.MOUSE_FILTER_STOP
 var frame=place(bg,SubViewportContainer.new(),0,88,w,h-306)
 frame.stretch=true
 frame.stretch_shrink=2 if battery else 1
 var vp=SubViewport.new()
 vp.own_world_3d=true
 frame.add_child(vp)
 hall=preload("res://market.gd").new()
 vp.add_child(hall)
 txt(bg,"IMA KEITHEL",25,8,275,42,29,PAPER)
 txt(bg,"IMPHAL WEST   /   "+MONTHS[game.s.month%12].to_upper(),27,47,270,28,15,MINT)
 txt(bg,"High demand   •   "+Sim.GOODS[game.demand()],288,8,540,37,22,GOLD)
 txt(bg,"Two in demand earn ₹3 Cr extra. Three different goods add 4 trust.",288,44,650,31,16,PAPER,false)
 button(bg,"Real photos",w-463,15,184,56,show_photo.bind(11),TEAL,PAPER,"Tourism",17)
 button(bg,"Wide view",w-268,15,164,56,inspect_counter.bind(-1),TEAL,PAPER,"",17)
 button(bg,"",w-85,15,60,56,open.bind(""),PAPER,INK,"close")
 var deck=box(bg,0,h-218,w,218,PAPER,0)
 var col=(w-470)/3.
 booth_labels.clear()
 trading_stats.clear()
 for j in 3:
  var x=22+j*col
  var row=box(deck,x,18,col-12,110,Color("e5e9db"),14)
  booth_labels.append(txt(row,"",15,5,col-95,46,21))
  button(row,"",col-86,8,62,43,inspect_counter.bind(j),INK,PAPER,"plus")
  if game.s.leased!=game.s.month:
   button(row,"Change goods",9,58,col-30,44,cycle_counter.bind(j),TEAL,PAPER,"",17,10)
  else:txt(row,"Operating",12,55,col-35,41,18,TEAL)
 var totals_bar=box(deck,22,139,w-480,56,INK,13)
 txt(totals_bar,"MARKET TOTAL",18,0,165,56,16,MINT)
 var span=(w-660)/3.
 for j in 3:trading_stats.append(txt(totals_bar,"",170+j*span,0,span,56,19,PAPER,true,true))
 box(deck,w-438,18,1,176,Color("cdd3c7"),0)
 trade_status=txt(deck,"",w-419,15,400,38,18,GREY,true,true)
 confirm_trade=button(deck,"",w-412,59,384,68,apply_layout,GOLD,INK)
 trade_note=txt(deck,"",w-427,134,414,68,16,GREY,true,true)
 update_hall()
func inspect_counter(j):
 close_counter=-1 if close_counter==j else j
 update_hall()
func cycle_counter(j):
 if game.s.leased==game.s.month:return
 layout[j]=(layout[j]+1)%3
 update_hall()
func update_hall():
 hall.update_goods(layout,close_counter)
 var values=game.market_yield(layout)
 var active=layout==game.s.stalls
 for j in 3:
  booth_labels[j].text="%d   %s"%[j+1,Sim.GOODS[layout[j]]]
  trading_stats[j].text=["+%d jobs"%values[0],"+₹%d Cr / month"%values[1],"+%d local trust"%values[2]][j]
 trade_status.text="Operating now" if active else "Projected market benefits"
 var change=values[1]-(game.market_yield(game.s.stalls)[1] if not game.s.stalls.is_empty() else 0)
 trade_note.text="₹%s Cr available    •    One plan per month"%comma(game.s.funds)
 if layout.has(2):
  trade_note.text+="\n"+("Road access adds ₹2 Cr for fish" if game.has(0,"Roads") and game.s.flood!=0 else "Open roads in Imphal West add ₹2 Cr for fish")
 var caption="Approve changes"
 if not active and not game.s.stalls.is_empty():trade_status.text="Monthly income change   %s₹%d Cr"%["+" if change>=0 else "−",absi(change)]
 if game.s.stalls.is_empty():caption="Open market   •   ₹54 Cr" if game.s.funds>=Sim.MARKET_COST else "Insufficient funds"
 if active:caption="Return to map"
 wipe(confirm_trade)
 txt(confirm_trade,caption,0,0,384,68,21,INK,true,true)
func apply_layout():
 if layout==game.s.stalls:
  open("")
  return
 if not game.lease_market(layout):
  notify("Opening the market requires ₹54 Cr")
  return
 save()
 close_counter=-1
 redraw()
 notify("Ima Keithel   •   New stall plan in operation")
