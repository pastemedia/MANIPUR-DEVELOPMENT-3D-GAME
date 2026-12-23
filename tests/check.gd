extends SceneTree
const Sim=preload("res://state.gd")
var errors=0
func check(result,note):
 if not result:
  printerr("FAIL: ",note)
  errors+=1
 else:print("PASS ",note)
func _init():
 var g=Sim.new()
 check(g.s.funds==1000 and g.totals()[3]==0,"initial budget")
 g.build(1,3)
 var jobs=g.metrics(1)[0]
 g.build(1,0)
 check(g.metrics(1)[0]>jobs+140,"connectivity")
 g.build(1,9)
 g.build(0,2)
 check(g.s.funds==875 and g.s.grant,"mission and grant")
 check(g.build(0,2)!="" and g.s.funds==875,"duplicate rejected")
 for i in 3:g.tick()
 check(g.s.event=="Monsoon" and g.s.flood==1,"July event")
 var path="user://test-state.json"
 check(g.save_game(path),"save")
 var b=Sim.new()
 check(b.restore(path) and b.s==g.s,"roundtrip")
 b.resolve(true)
 check(b.s.flood==-1 and b.s.funds==g.s.funds-35,"relief cost")
 g.resolve()
 g.tick()
 g.tick()
 check(g.s.flood==-1 and g.s.loss==1,"flood recovery")
 b.build(3,8)
 for d in range(2,16):b.build(d,4)
 for i in 57:
  b.tick()
  if b.s.month==15:check(b.s.event=="","flood prevention")
  if b.s.month<60:b.resolve(true)
 check(b.s.event=="Re-elected" and b.s.wins==1,"winning election")
 var c=Sim.new()
 for i in 60:
  c.tick()
  if i<59:c.resolve()
 check(c.s.event=="Election lost","neglected districts")
 c.resolve()
 check(c.s.sandbox,"sandbox")
 c.s.funds=0
 check(c.build(0,0)!="","overdraft rejection")
 c.s.policy="Growth"
 check(c.quote(2,4)<42,"policy discount")
 var f=FileAccess.open(path,FileAccess.WRITE)
 f.store_string("{}")
 f.close()
 check(not c.restore(path),"reject invalid save")
 DirAccess.remove_absolute(path)
 var e=Sim.new()
 var trust=e.totals()[2]
 e.s.event="Land auction"
 e.resolve(true)
 check(e.s.funds==1110 and e.totals()[2]==trust-2,"public land tradeoff")
 e.build(0,7)
 e.build(1,7)
 var funds=e.s.funds
 e.s.event="Festival season"
 e.resolve(true)
 check(e.s.funds==funds+30,"festival returns")
 e.s.event="Rural services"
 e.resolve(true)
 check(e.s.mandate==3,"mobile clinics")
 var all=Sim.new()
 all.s.funds=200000
 for d in 16:
  for i in 20:all.build(d,i)
 check(all.s.works.size()==320 and all.totals()[2]<=100,"every project and district")
 var v=Sim.new()
 check(v.invest(0)=="Build Education first","site prerequisite")
 v.s.erase("sites")
 v.save_game(path)
 var upgrade=Sim.new()
 check(upgrade.restore(path) and upgrade.s.sites==[],"v1 save migration")
 for pair in [[0,2],[2,0],[0,5],[2,17],[1,7],[0,0]]:
  upgrade.build(pair[0],pair[1])
 var baseline=upgrade.totals()
 var start=upgrade.s.funds
 for i in 6:upgrade.invest(i)
 check(upgrade.s.sites.size()==6 and upgrade.s.funds==start-221,"circuit grant")
 check(upgrade.totals()[0]==baseline[0]+720 and upgrade.totals()[1]>baseline[1],"heritage jobs and revenue")
 funds=upgrade.s.funds
 upgrade.invest(0)
 check(upgrade.s.funds==funds,"no duplicate site funding")
 upgrade.save_game(path)
 check(b.restore(path) and b.s.sites==upgrade.s.sites,"site persistence")
 DirAccess.remove_absolute(path)
 quit(errors)
