extends RefCounted

# Name, longitude, latitude, economic priority
const DISTRICTS = [
 ["Imphal West",93.923,24.81,"Housing"],["Bishnupur",93.763,24.63,"Tourism"],
 ["Imphal East",93.985,24.81,"Education"],["Thoubal",94.0,24.635,"Farming"],
 ["Kakching",93.99,24.50,"Farming"],["Churachandpur",93.68,24.34,"Health"],
 ["Noney",93.64,24.85,"Roads"],["Kangpokpi",93.97,25.13,"Trade"],
 ["Ukhrul",94.45,25.12,"Tourism"],["Senapati",94.02,25.27,"Roads"],
 ["Tamenglong",93.5,24.99,"Tourism"],["Jiribam",93.12,24.80,"Trade"],
 ["Tengnoupal",94.30,24.38,"Trade"],["Chandel",93.99,24.33,"Health"],
 ["Kamjong",94.52,24.86,"Farming"],["Pherzawl",93.19,24.26,"Education"]]
# Name, sector, capital cost in crore, monthly upkeep, jobs, model
const ITEMS = [
 ["Feeder road","Roads",65,1,140,0],["River bridge","Roads",110,2,320,0],
 ["Primary school","Education",55,2,110,2],["Health centre","Health",75,3,170,1],
 ["Rice cooperative","Farming",42,1,380,0],["Market hall","Trade",80,2,560,4],
 ["Affordable homes","Housing",95,2,250,3],["Eco lodge","Tourism",85,2,420,4],
 ["Storm drains","Safety",45,1,90,1],["Wetland reserve","Nature",50,1,130,4],
 ["College","Education",140,4,500,3],["District hospital","Health",165,5,620,3],
 ["Apartment block","Housing",120,2,450,3],["Craft centre","Trade",55,1,360,0],
 ["Farm irrigation","Farming",70,1,430,1],["Hill retreat","Tourism",115,3,570,4],
 ["Flood shelter","Safety",70,2,210,2],["Forest nursery","Nature",38,1,130,4],
 ["Sports academy","Education",100,2,340,2],["Technology park","Trade",225,5,1500,3]]
const FILE="user://manipur-v1.json"
var s={"museum_month":-1,"stalls":[],"leased":-1,"ride":-1,"lake":[],"version":1,"survey":-1,"claimed":-1,"streak":0,"contracts":0,"sites":[],"funds":1000,"month":0,"population":3000000,"works":[],"loss":0,
 "policy":"Balanced","event":"","wins":0,"sandbox":false,"intro":false,"grant":false,"flood":-1,"land":0,"mandate":0}
var events=[]
func has(d,k):
 for w in s.works:
  if w.d==d and ITEMS[w.i][1]==k:return true
 return false

func quote(d,i):
 var a=ITEMS[i]
 var discount=(s.policy=="Social" and a[1] in ["Education","Health","Housing"]) or (s.policy=="Growth" and a[1] in ["Trade","Farming","Tourism"])
 return roundi(a[2]*(0.85 if discount else 1.0)*(1.15 if d>=6 and a[1]=="Roads" else 1.0))

func build(d,i):
 if s.event!="":return "Resolve the current briefing first."
 for w in s.works:
  if w.d==d and w.i==i:return "Already built here."
 var cost=quote(d,i)
 if cost>s.funds:return "Insufficient funds. Let revenue accrue."
 s.funds-=cost
 s.works.append({"d":d,"i":i,"started":s.month})
 if done() and not s.grant:
  s.grant=true
  s.funds+=120
  s.loss=maxi(0,s.loss-5)
  events.append("Connect Manipur complete   •   ₹120 Cr grant")
 return ""

func goals():
 return [has(1,"Roads"),has(1,"Health"),has(0,"Education"),has(1,"Nature")]
func done():
 return not goals().has(false)
func metrics(d,preview=-1):
 var jobs=0
 var net=0
 var access=has(d,"Roads") and s.flood!=d
 var trust=43 if d<6 else 38
 var eco=78
 var kinds=[]
 for w in s.works:
  if w.d!=d:continue
  var a=ITEMS[w.i]
  var k=a[1]
  var count=a[4]
  if access:count=roundi(count*1.25)
  if k==DISTRICTS[d][3]:count=roundi(count*1.2)
  if k=="Tourism" and has(d,"Nature"):count+=210
  jobs+=count
  net+=roundi(count/125.0)-a[3]
  if not k in kinds:
   kinds.append(k)
   trust+=8 if k in ["Education","Health","Housing"] else 5
   if k==DISTRICTS[d][3]:trust+=4
  if k=="Nature":eco+=15
  if k in ["Roads","Trade","Housing"]:eco-=8
 if d==0 and not s.stalls.is_empty():
  var trade=market_yield(s.stalls)
  jobs+=trade[0]
  net+=trade[1]
  trust+=trade[2]
 if d==1:
  var projects=s.lake
  if preview>=0 and preview not in projects:projects=s.lake+[preview]
  for i in projects:
   jobs+=LAKE[i][2]
   net+=LAKE[i][3]
   trust+=LAKE[i][4]
   eco+=LAKE[i][5]
 for index in s.sites:
  if SITES[index][3]==d:
   jobs+=120
   net+=2 if access else 1
   trust+=3
 if access:
  trust+=5
  if has(d,"Health"):trust+=3
  if has(d,"Education"):trust+=3
 if has(d,"Housing"):
  trust+=mini(5,s.land)
 elif s.land>0:trust-=s.land
 if s.flood==d:
  trust-=12
  net-=6
 if eco<60:trust-=8
 return [jobs,net,clampi(trust-s.loss,0,100),clampi(eco,0,100)]

func totals():
 var jobs=0
 var revenue=17 if s.policy=="Balanced" else 14
 var trust=0
 var reach=0
 for d in 16:
  var m=metrics(d)
  jobs+=m[0]
  revenue+=m[1]
  trust+=m[2]
  if m[0]>0:reach+=1
 return [jobs,revenue,mini(100,roundi(trust/16.0)+(5 if s.grant else 0)+s.mandate),reach]

func tick():
 if s.event!="":return
 var t=totals()
 if s.month%3==2 and s.claimed!=int(s.month/3.0):s.streak=0
 s.month+=1
 if s.month%3==0:events.append("Two new district requests   •   Choose a grant")
 s.funds+=t[1]
 s.population+=180+int(t[0]/18.0)
 if s.funds<0:
  s.funds=75
  s.policy="Balanced"
  s.loss+=3
  events.append("Emergency grant   •   Trust penalty")
 if s.month%12==5:s.flood=-1
 if s.month%12==3:
  var d=[1,3,4,0,5][int(s.month/12.0)%5]
  if not has(d,"Safety"):
   s.flood=d
   s.event="Monsoon"
  else:events.append("Flood defences protected "+DISTRICTS[d][0])
 if s.month%12==8:
  s.event=["Land auction","Festival season","Rural services"][int(s.month/12.0)%3]
 if s.month==12 and not s.intro:
  s.intro=true
  s.event="Year in review"
 if s.month%60==0 and not s.sandbox:
  if elected():
   s.wins+=1
   s.event="Re-elected"
  else:s.event="Election lost"
func elected():
 var t=totals()
 return t[2]>=50 and t[3]>=8
func resolve(pay=false):
 match s.event:
  "Monsoon":
   if pay:
    if s.funds<35:return
    s.funds-=35
    s.flood=-1
   else:s.loss+=1
  "Land auction":
   if pay:
    s.funds+=110
    s.land=mini(8,s.land+2)
   else:s.land=maxi(0,s.land-1)
  "Festival season":
   if pay:
    if s.funds<60:return
    s.funds-=60
    for d in 16:
     if has(d,"Tourism"):s.funds+=45
    s.mandate=mini(4,s.mandate+1)
  "Rural services":
   if pay:
    if s.funds<80:return
    s.funds-=80
    s.mandate=mini(4,s.mandate+2)
    s.loss=maxi(0,s.loss-1)
   else:s.funds+=25
  "Election lost":s.sandbox=true
  "Re-elected":s.funds+=250
 s.event=""
func save_game(path=FILE):
 var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
 if not file:return false
 file.store_string(JSON.stringify(s))
 file.close()
 return DirAccess.rename_absolute(path+".tmp",path)==OK
func restore(path=FILE):
 if not FileAccess.file_exists(path):return false
 var data=JSON.parse_string(FileAccess.get_file_as_string(path))
 if typeof(data)!=TYPE_DICTIONARY or data.get("version")!=1:return false
 if not data.has("stalls"):data.stalls=[]
 if not data.has("leased"):data.leased=-1
 if typeof(data.stalls)!=TYPE_ARRAY or data.stalls.size() not in [0,3]:return false
 for j in data.stalls.size():
  var stall=data.stalls[j]
  if typeof(stall) not in [TYPE_INT,TYPE_FLOAT] or stall!=int(stall) or stall<0 or stall>2:return false
  data.stalls[j]=int(stall)
 if not data.has("museum_month"):data.museum_month=-1
 if not data.has("ride"):data.ride=-1
 if not data.has("lake"):data.lake=[]
 if typeof(data.lake)!=TYPE_ARRAY:return false
 var checked=[]
 for id in data.lake:
  if typeof(id) not in [TYPE_INT,TYPE_FLOAT] or id!=int(id) or id<0 or id>=LAKE.size() or int(id) in checked:return false
  checked.append(int(id))
 if 2 in checked and 1 not in checked:return false
 data.lake=checked
 if not data.has("sites"):data.sites=[]
 if typeof(data.sites)!=TYPE_ARRAY:return false
 for j in data.sites.size():
  if typeof(data.sites[j]) not in [TYPE_INT,TYPE_FLOAT]:return false
  data.sites[j]=int(data.sites[j])
  if data.sites[j]<0 or data.sites[j]>=SITES.size():return false
 if not data.has("claimed"):data.claimed=-1
 if not data.has("survey"):data.survey=-1
 for k in ["land","mandate","streak","contracts"]:
  if not data.has(k):data[k]=0
 for k in s:
  if not data.has(k):return false
  if typeof(s[k])==TYPE_INT:
   if typeof(data[k]) not in [TYPE_INT,TYPE_FLOAT]:return false
   data[k]=int(data[k])
  elif typeof(data[k])!=typeof(s[k]):return false
 if data.museum_month< -1 or data.museum_month>data.month:return false
 if data.leased< -1 or data.leased>data.month or (data.stalls.is_empty()!=(data.leased==-1)):return false
 if data.flood< -1 or data.flood>=16 or data.month<0:return false
 if data.event=="Monsoon" and data.flood<0:return false
 for w in data.works:
  if typeof(w)!=TYPE_DICTIONARY:return false
  for k in ["d","i","started"]:
   if typeof(w.get(k)) not in [TYPE_INT,TYPE_FLOAT]:return false
   w[k]=int(w[k])
  if w.i<0 or w.i>=ITEMS.size() or w.d<0 or w.d>=16:return false
 s=data
 return true

# Site name, longitude, latitude, serving district, capital cost, prerequisite, intervention
const SITES=[
 ["Kangla Palace",93.94255,24.80895,0,68,"Education","Interpretation centre"],
 ["Shree Govindajee Temple",93.94845,24.7978,2,52,"Roads","Accessible paths"],
 ["Nupi Keithel",93.93370,24.80808,0,58,"Trade","Market sanitation"],
 ["Imphal War Cemetery",93.94629,24.82233,2,36,"Nature","Garden restoration"],
 ["INA Museum",93.77689,24.50226,1,62,"Tourism","Museum conservation"],
 ["Imphal Airport",93.89647,24.75817,0,95,"Roads","Airport shuttle"]]
func invest(i):
 var site=SITES[i]
 if i in s.sites:return "Already funded"
 if not has(site[3],site[5]):return "Build "+site[5]+" first"
 if s.funds<site[4]:return "Insufficient funds"
 s.funds-=site[4]
 s.sites.append(i)
 if s.sites.size()==6:
  s.funds+=150
  return "Circuit complete   •   ₹150 Cr earned"
 return site[6]+" funded"

# Every quarter has two fixed proposals. Only one grant may be claimed.
const PRIORITIES=[
 ["Safe routes to school",0,2],["Prepare for the rains",8,3],
 ["Farm to market",4,5],["Responsible tourism",7,17],
 ["Homes and healthcare",6,3],["Regional trade",1,13],
 ["Skills and employment",10,5],["Flood recovery",16,14]]
func proposal(slot):
 var q=int(s.month/3.0)
 var d=([1,3,8,11][q%4]+int(q/4.0)*3+slot*7)%16
 var pair=PRIORITIES[(q+slot*4)%8]
 var tasks=[]
 for i in [pair[1],pair[2]]:
  var finished=false
  for w in s.works:
   if w.i==i and w.d==d:
    finished=true
    break
  if not finished:tasks.append(i)
 return [d,pair[0],tasks,50+mini(30,10*s.streak)]
func claim(slot):
 var q=int(s.month/3.0)
 if slot not in [0,1] or s.claimed==q or s.event!="":return false
 var order=proposal(slot)
 if not order[2].is_empty():return false
 s.claimed=q
 s.streak+=1
 s.contracts+=1
 s.funds+=order[3]
 if s.streak%3==0:s.mandate=mini(4,s.mandate+1)
 return true
func reward_survey():
 if s.survey==s.month:return false
 s.survey=s.month
 s.funds+=15
 return true

# Capital, jobs, monthly net, local trust, ecology
const LAKE=[
 ["Reed nursery",38,90,-1,4,14,"Restore habitat along the shore."],
 ["Boat cooperative",65,260,3,3,-8,"Run a local passenger service."],
 ["Lakeside lodge",88,340,5,2,-13,"Host visitors in stilt cottages."]]
func lake_block(i):
 if i<0 or i>=LAKE.size():return "Unknown project"
 if i in s.lake:return "Operating"
 if i==2 and 1 not in s.lake:return "Open the boat cooperative first"
 if s.funds<LAKE[i][1]:return "Insufficient funds"
 if metrics(1,i)[3]<60 and LAKE[i][5]<0:return "Restore habitat to reach 60 ecology"
 return ""
func lake_build(i):
 var reason=lake_block(i)
 if reason!="":return reason
 s.lake.append(i)
 s.funds-=LAKE[i][1]
 return ""

func route_grant(stops,precise):
 if stops!=3 or precise<0 or precise>3 or s.ride==s.month:return 0
 var grant=25+5*precise
 s.ride=s.month
 s.funds+=grant
 return grant

const GOODS=["Handloom","Produce","Fish"]
const MARKET_COST=54
func demand():
 return [1,2,0,1,0,2][int(s.month/3.)%6]
func market_yield(layout):
 var jobs=0
 var net=0
 var trust=0
 for i in layout:
  jobs+=[85,45,115][i]
  net+=[2,0,1][i]
  trust+=[0,2,0][i]
  if i==demand():net+=2
 if layout.count(demand())==2:net+=3
 if layout.has(0) and layout.has(1) and layout.has(2):trust+=4
 if layout.has(2) and has(0,"Roads") and s.flood!=0:net+=2
 return [jobs,net,trust]
func lease_market(layout):
 if layout.size()!=3 or s.leased==s.month or s.event!="":return false
 for i in layout:
  if typeof(i)!=TYPE_INT or i<0 or i>2:return false
 if s.stalls.is_empty():
  if s.funds<MARKET_COST:return false
  s.funds-=MARKET_COST
 elif s.stalls==layout:return false
 s.stalls=layout.duplicate()
 s.leased=s.month
 return true

func museum_grant(stops,precise):
 if stops!=4 or precise<0 or precise>4 or s.museum_month==s.month:return 0
 var bonus=35+precise*5+(10 if 0 in s.sites else 0)
 s.museum_month=s.month
 s.funds+=bonus
 return bonus
