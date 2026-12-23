extends RefCounted
# Local-only QA overlay. No network transport, persistent settings, or globals for flags.
var g
var field=false
var enabled=false
var world=preload("res://runtime/dev_world.gd").new()
func setup(host,is_field):
 g=host
 field=is_field
 world.setup(host,is_field)
func allowed()->bool:
 if not is_instance_valid(g) or not g.is_inside_tree() or not g.vitals.enabled:return false
 if not is_instance_valid(g.pause_ui) or g.pause_ui.online:return false
 if field and (not g.live_run or g.field_link!=null or g.network_preview or g.touring or g.film):return false
 if not field and (g.test or g.vista):return false
 return world.allowed()
func begin()->bool:
 if not allowed():return false
 if enabled:return true
 if not g.vitals.begin_test_session():return false
 if not world.activate():
  g.vitals.end_test_session()
  return false
 enabled=true
 return true
func end()->bool:
 if not enabled:return true
 world.deactivate()
 if not g.vitals.end_test_session():return false
 enabled=false
 return true
func leave_scene():
 if not enabled:return
 # The departing scene is never serialized while a test is running.
 g.vitals.discard_test_session_on_exit()
 enabled=false
func get_flag(key:String)->bool:
 if not enabled or not allowed():return false
 match key:
  "god":return g.vitals.test_is_invulnerable()
  "spirit":return g.vitals.test_has_spirit()
  "stamina":return g.vitals.test_has_stamina()
  "all_arts":return g.vitals.test_all_abilities()
  "flight":return world.flight_wanted
 return false
func set_flag(key:String,on:bool)->String:
 if not enabled or not allowed():return "仅支持已开启的本地单机测试。"
 match key:
  "god":g.vitals.test_invulnerable=on
  "spirit":g.vitals.test_spirit=on
  "stamina":g.vitals.test_stamina=on
  "all_arts":
   if not field:return "请进入原野测试全部能力。"
   g.vitals.test_unlock=on
  "flight":
   if not world.request_flight(on):return "无法切换飞行。"
   return "继续游戏后生效。空格上升，Ctrl 下降。" if on else "继续游戏后安全落地。"
  _:return "未知选项。"
 g.vitals.apply_test_limits()
 g.vitals.publish()
 return "已开启，仅在本次测试生效。" if on else "已关闭此项。"
func places()->Array[String]:
 var out:Array[String]=[]
 if allowed() and field:
  for p in world.points():out.append(str(p[0]))
 return out
func perform(action:String,arg:int=0)->String:
 if not enabled or not allowed():return "仅支持已开启的本地单机测试。"
 var ok=false
 match action:
  "restore":return "气血、灵力、体力已恢复。" if g.vitals.refill_test_resources() else "无法恢复。"
  "cooldown":return "已重置冷却。" if g.vitals.reset_test_cooldowns() else "无法重置。"
  "teleport":
   var ps=world.points()
   if arg<0 or arg>=ps.size():return "请选择有效的地图地点。"
   ok=world.request_travel(ps[arg][1],ps[arg][2])
  "spawn":
   if not arg in [0,1]:return "请选择有效的测试怪。"
   ok=world.request_spawn("wolf" if arg==0 else "boss")
  "dummy":ok=world.request_spawn("dummy")
  "clear":ok=world.request_clear()
  _:return "未知操作。"
 return "已安排，继续游戏后执行。" if ok else world.message
func tick(dt:float,modal_open)->bool:
 if not enabled:return false
 if not allowed():
  end()
  return false
 return world.tick(dt,modal_open)
