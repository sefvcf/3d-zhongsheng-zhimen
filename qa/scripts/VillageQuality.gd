extends SceneTree
# Run only against the isolated QA project described in qa/README.md.
var failures=0
var menu
var village

func _initialize():
 run.call_deferred()

func expect(condition,label):
 if not condition:
  failures+=1
  push_error("VillageQuality: "+label)

func sample(label):
 for i in 24:await RenderingServer.frame_post_draw
 var times=[]
 var start=Time.get_ticks_usec()
 for i in 60:
  await RenderingServer.frame_post_draw
  var now=Time.get_ticks_usec()
  times.append((now-start)*.001)
  start=now
 times.sort()
 var total=int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
 print("%s @ %d%%: %d primitives, %d draws, median %.2f ms, P95 %.2f ms"%[
  label,roundi(root.scaling_3d_scale*100),total,
  Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
  (times[29]+times[30])*.5,times[56]])
 return total

func run():
 var dir=OS.get_user_data_dir().replace("\\","/").to_lower()
 if OS.get_environment("DEV33_QA_ISOLATED")!="1" or not dir.contains("/repo-qa-data/") or not dir.ends_with("/qinglandev33repoqa") or DisplayServer.get_name()=="headless":
  push_error("Use the isolated graphics project from qa/README.md")
  quit(90)
  return
 # An existing configuration from before the resolution selector was added.
 var cfg=ConfigFile.new()
 cfg.set_value("play","quality",0)
 cfg.set_value("play","sync",false)
 if cfg.save("user://qinglan_options.cfg")!=OK:
  quit(91)
  return
 if change_scene_to_file("res://Main.tscn")!=OK:
  quit(92)
  return
 await scene_changed
 village=current_scene
 village.set_physics_process(false)
 village.set_process_input(false)
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 village.p.position=Vector3(1.1,3.1,59.5)
 village.cam.look_at(Vector3(110,-10,4))
 menu=village.pause_ui
 expect(menu.prefs.resolution==0 and is_equal_approx(root.scaling_3d_scale,.75),"legacy options")
 var low=await sample("smooth")
 menu.change("quality",1)
 var mid=await sample("balanced")
 expect(village.evening.keylight.shadow_enabled,"balanced shadows")
 menu.change("quality",2)
 var high=await sample("original")
 expect(low>0 and low<mid and mid<high,"bridge render budgets")
 expect(root.msaa_3d==Viewport.MSAA_4X and root.mesh_lod_threshold==1.,"restore original detail")
 expect(village.mirror.render_target_update_mode==SubViewport.UPDATE_ALWAYS,"restore reflection")
 expect(village.bank_plants.patches.all(func(n):return not n.visible),"no duplicated grass")
 menu.change("resolution",85)
 menu.change("quality",0)
 expect(is_equal_approx(root.scaling_3d_scale,.85),"independent resolution")
 expect(village.mirror.render_target_update_mode==SubViewport.UPDATE_DISABLED,"no reflection pass")
 expect(village.bank_plants.full_batches.all(func(n):return not n.visible),"no full banks")
 menu.change("resolution",0)
 var again=await sample("smooth again")
 expect(absf(float(again-low))<low*.02,"repeatable quality switch")
 menu.save()
 expect(cfg.load(menu.FILE)==OK and cfg.get_value("play","resolution")==0 and cfg.get_value("play","quality")==0,"options round trip")
 print("VillageQuality failures: ",failures)
 quit(1 if failures else 0)
