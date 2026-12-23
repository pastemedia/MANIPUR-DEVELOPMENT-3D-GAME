"""Project the OSM extract into the game's local kilometre grid. Run from project root."""
import numpy as np, sqlite3, shapely as sh, json, struct, re
from PIL import Image, ImageDraw
from collections import defaultdict, Counter
from scipy.ndimage import map_coordinates
db=sqlite3.connect('file:/tmp/map.gpkg?mode=ro',uri=True)
db.row_factory=sqlite3.Row
def geometry(row):
 b=row['geom']
 return sh.from_wkb(b[8+[0,32,48,48,64][(b[3]>>1)&7]:],on_invalid='ignore')
def xy(pts):
 return (np.asarray(pts)[:,:2]-[93.9,24.7])*[101,-111]
region=sh.geometry.shape(json.load(open('/tmp/m.json'))['features'][0]['geometry'])
sh.prepare(region)
height=np.array(Image.open('art/relief.png')).astype(float)
height=(height[:,:,0]*256+height[:,:,1]-775)*.006
height=np.maximum(height,height*.5)
def z(a):
 return map_coordinates(height,[180+a[:,1]/.75,180+a[:,0]/.75],order=1,mode='nearest')
mask=Image.new('L',(2048,2048))
draw=ImageDraw.Draw(mask)
def ring(r,color):
 draw.polygon([tuple(p) for p in (xy(r.coords)+[25,0])*64],color)
lake=geometry(db.execute("select * from multipolygons where name='Loktak Lake'").fetchone())
for p in sh.get_parts(lake):
 ring(p.exterior,255)
 for i in p.interiors:ring(i,0)
mask.save('art/lake.png')
print('Lake islands',sum(len(p.interiors) for p in sh.get_parts(lake)),flush=True)
routes=[]
out=open('art/osm.bin','wb')
counts=Counter()
def emit(v,c,k):
 v=np.array(v,dtype='<f4').reshape(-1,3)
 c=np.array(c,dtype='<f4').reshape(-1,3)/255
 out.write(struct.pack('<II',len(v),k))
 out.write(v.tobytes())
 out.write(c.tobytes())
def col(hex):return tuple(bytes.fromhex(hex))
segments=defaultdict(list)
source=open('tools/osm.ndjson','w')
def record(row,kind,p):
 source.write(json.dumps([kind,row['osm_id'] or row['osm_way_id'],np.round(p,5).tolist()],separators=(',',':'))+'\n')
for row in db.execute("select * from lines where highway in ('trunk','primary','secondary','tertiary','residential','unclassified','motorway','primary_link','trunk_link') or waterway='river'"):
 line=geometry(row)
 if line is None:continue
 mid=line.centroid
 if not sh.contains_xy(region,mid.x,mid.y) and not line.intersects(region):continue
 key=row['highway']
 tier=0 if row['waterway']=='river' else 1 if key in ('primary','trunk','motorway','trunk_link','primary_link') else 2 if key in ('secondary','tertiary') else 3
 if tier==3 and not (93.66<mid.x<94.07 and 24.42<mid.y<24.92):continue
 for l in sh.get_parts(line if region.contains(line) else region.intersection(line)):
  if l.geom_type!='LineString':continue
  p=xy(l.simplify(.00005).segmentize(.0013).coords)
  if len(p)<2:continue
  counts[['river','arterial','connector','local'][tier]]+=1
  record(row,key or 'river',p)
  if tier<=2 and tier and len(p)>20 and abs(p[0,0])<28 and abs(p[0,1])<32:routes.append(p)
  segments[tier,int(p[0,0]//18),int(p[0,1]//18)].append(p)
print(counts,flush=True)
for (tier,_,_),paths in segments.items():
 a=np.vstack([p[:-1] for p in paths])
 b=np.vstack([p[1:] for p in paths])
 d=b-a
 n=np.maximum(np.linalg.norm(d,axis=1),.00001)[:,None]
 u=d/n
 r=u[:,::-1]*[-1,1]
 for layer in range(2 if tier==1 else 1):
  width=[.049,.047,.023,.006][tier]*(.65 if layer else 1)
  colour=col('626267' if layer else ['488c96','e6d2a5','c7bda6','b1aa98'][tier])
  p=a-u*width*.25
  q=b+u*width*.25
  off=r*width
  v=np.stack([p-off,p+off,q+off,q+off,q-off,p-off],1).reshape(-1,2)
  verts=np.column_stack([v[:,0],z(v)+[.008,.024,.016,.008][tier]+.006*layer,v[:,1]])
  emit(verts,np.tile(colour,(len(v),1)),tier)
json.dump([np.round(r,4).tolist() for r in sorted(routes,key=len,reverse=True)[:26]],open('art/traffic.json','w'))
groups=defaultdict(list)
for row in db.execute("select * from multipolygons where building is not null and building!='no'"):
 geom=geometry(row)
 if geom is None:continue
 mid=geom.centroid
 if not sh.contains_xy(region,mid.x,mid.y):continue
 for poly in sh.get_parts(geom):
  if not poly.is_valid or poly.area<1e-9:continue
  p=xy(poly.simplify(.000006).exterior.coords)
  if len(p)<4:continue
  levels=re.search(r'building:levels"=>"(\d+)',row['other_tags'] or '')
  h=min(int(levels[1]),16) if levels else (3 if poly.area>4e-8 else 2 if row['fid']%4==0 else 1)
  groups[int(p[0,0]//3),int(p[0,1]//3)].append((p,h))
  record(row,'building',p)
  counts['footprints']+=1
  if levels:counts['tagged levels']+=1
print(counts,flush=True)
for rows in groups.values():
 a=np.vstack([p[:-1] for p,h in rows])
 b=np.vstack([p[1:] for p,h in rows])
 m=np.array([np.mean(p[:-1],axis=0) for p,h in rows])
 rep=[len(p)-1 for p,h in rows]
 centres=np.repeat(m,rep,axis=0)
 bot=np.repeat(z(m),rep)
 top=bot+.005+np.repeat([h*.006 for p,h in rows],rep)
 def v(p,y):return np.column_stack((p[:,0],y,p[:,1]))
 u,vv,w,t,r=v(a,bot-.013),v(b,bot-.013),v(b,top),v(a,top),v(centres,top+.003)
 d=b-a
 lighting=(.62+.23*d[:,0]/np.maximum(np.linalg.norm(d,axis=1),1.e-6))[:,None]
 walls=np.tile([238,226,202],(len(a),1))*lighting
 roofs=np.repeat([col(['9ca7aa','ad6652','c6bdb2','929693','7a9299','bcc3c4'][j%6]) for j in range(len(m))],rep,axis=0)
 roofs=roofs*(lighting*.38+.74)
 emit(np.stack([u,vv,w,w,t,u,t,w,r],1),np.stack([walls]*6+[roofs]*3,1),4)
out.close()
json.dump(dict(counts),open('tools/counts.json','w'))
