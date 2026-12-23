import bpy as b, math, os
b.ops.wm.read_factory_settings(use_empty=True)
mats={}
def block(p,d,c,angle=0,kind='cube'):
 if kind=='cube': b.ops.mesh.primitive_cube_add(size=1)
 else:b.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=.5)
 o=b.context.object
 o.location=p;o.scale=d;o.rotation_euler.x=angle
 if c not in mats:
  m=b.data.materials.new(c)
  m.diffuse_color=[(int(c[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
  mats[c]=m
 o.data.materials.append(mats[c])
def save(name):
 b.ops.object.select_all(action='SELECT')
 b.context.view_layer.objects.active=b.context.selected_objects[0]
 b.ops.object.join()
 o=b.context.object
 b.ops.object.transform_apply(location=True,rotation=True,scale=True)
 o.name=name
 b.ops.export_scene.gltf(filepath=os.path.abspath('art/'+name+'.glb'),export_format='GLB',use_selection=True)
 b.ops.object.delete()
def roof(h,c,w=1):
 for i in [-1,1]:
  block((0,i*.21,h+.10),(w+.16,.51,.055),c,-i*.46)
 block((0,0,h+.2),(w+.19,.055,.06),'ffe7b3')
for i,c in enumerate(['d05836','247782','de903a','466184','55a57a']):
 h=.42 if i<3 else .8
 block((0,0,h/2-.03),(1,.72,h+.06),'fff0cd')
 block((0,0,.04),(1.06,.8,.09),'826454')
 for j in [-1,1]:
  for x in [-.32,0,.32]:
   block((x,j*.36,.24),(.15,.024,.18 if x else .32),'25465a')
  if h>.5:block((0,j*.36,.6),(.87,.025,.16),'294d60')
 roof(h,c)
 if i==4:
  block((0,0,1.04),(.53,.48,.18),'f7e4b8')
  roof(1.16,c,.58)
 save('home'+str(i))
for i,c in enumerate(['347249','679738','207256','91ad42']):
 block((0,0,.28),(.12,.12,.63),'634438')
 block((0,0,.79),(.83,.8,1.25),c,0,'ico')
 block((.12,0,1.07),(.51,.54,.79),['669b45','a6c447','458d58','b4ca4e'][i],0,'ico')
 save('tree'+str(i))
block((0,0,.14),(.5,1,.23),'f6ac32')
block((0,0,.32),(.47,.7,.19),'24465e')
block((0,0,.44),(.5,.76,.06),'fff4da')
save('taxi')
