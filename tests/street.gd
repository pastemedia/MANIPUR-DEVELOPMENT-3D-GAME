extends SceneTree
func _initialize():
 call_deferred("go")
func go():
 var s=preload("res://street.gd").new()
 root.add_child(s)
 for i in [1,2,0,5,4,3]:
  s.configure(i,false)
  s.update(20+i,1 if i==2 else 0,0,0,0,.1)
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/site"+str(i)+".png")
 quit()
