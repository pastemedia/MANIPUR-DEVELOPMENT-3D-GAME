extends SceneTree
const Sim=preload("res://state.gd")
var failures=0
func check(result,label):
 print("PASS " if result else "FAIL ",label)
 if not result:failures+=1
func _initialize():
 var g=Sim.new()
 var path="user://lake-test.json"
 var legacy=g.s.duplicate(true)
 legacy.erase("lake")
 legacy.erase("ride")
 var f=FileAccess.open(path,FileAccess.WRITE)
 f.store_string(JSON.stringify(legacy))
 f.close()
 check(g.restore(path) and g.s.lake.is_empty() and g.s.ride==-1,"3.1 save migration")
 check(g.lake_build(2)!="" and g.s.funds==1000,"lodge requires boats")
 check(g.lake_build(1)=="" and g.s.funds==935,"fund boats")
 check(g.lake_build(1)!="" and g.s.funds==935,"prevent duplicate spending")
 check(g.lake_build(2)!="" and g.s.funds==935,"habitat gate")
 check(g.lake_build(0)=="" and g.lake_build(2)=="","restore then expand")
 check(g.metrics(1)==[690,7,52,71],"district results")
 check(g.totals()[0]==690 and g.totals()[1]==24,"state results")
 check(g.save_game(path),"save projects")
 var other=Sim.new()
 check(other.restore(path) and other.s.lake==[1,0,2] and other.s.funds==809,"restore built pier")
 other.tick()
 check(other.s.funds==833,"monthly revenue")
 g.s.lake=[1,1]
 g.save_game(path)
 check(not other.restore(path),"invalid duplicates")
 g.s.lake=[]
 g.s.funds=10
 check(g.lake_build(0)!="" and g.s.lake.is_empty(),"budget limit")
 DirAccess.remove_absolute(path)
 quit(failures)
