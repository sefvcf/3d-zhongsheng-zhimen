extends SceneTree
func _initialize():run.call_deferred()
func fail(msg):
 push_error("WorldTest FAIL "+msg)
 quit(3)
func wait_frames(n):
 for j in n:await physics_frame
func run():
 var qa_dir=OS.get_user_data_dir().replace("\\","/").to_lower()
 if OS.get_environment("DEV33_QA_ISOLATED")!="1" or not qa_dir.contains("/repo-qa-data/") or not qa_dir.ends_with("/qinglandev33repoqa"):
  push_error("Refusing QA; use the isolated test project and dedicated user-data directory")
  quit(90)
  return
 var ec=change_scene_to_file("res://March.tscn")
 if ec!=OK:fail("March load");return
 await scene_changed
 var g=current_scene
 await wait_frames(6)
 if not g.devbench.begin():fail("session begin");return
 var original=g.pack[0]
 var normal_count=g.pack.size()
 var original_hp=original.hp
 var original_won=g.won
 var original_visible=original.node.visible
 var original_transform=original.node.transform
 var initial=g.player.position
 # This QA script never changes the user's saves; run with isolated project name + APPDATA.
 var world=g.devbench.world
 var places=world.points()
 if places.size()<8:fail("map destination list");return
 var snow_index=-1
 var field_index=-1
 for i in places.size():
  if places[i][0]=="北部雪山":snow_index=i
  if places[i][0]=="东部田野":field_index=i
 if min(snow_index,field_index)<0:fail("required map places missing");return
 g.devbench.perform("teleport",snow_index)
 await wait_frames(10)
 var dest=places[snow_index]
 var pos=Vector2(g.player.position.x,-g.player.position.z)
 if pos.distance_to(Vector2(dest[1],dest[2]))>14.:fail("snow teleport "+world.message);return
 if absf(g.player.position.y-g.prairie.surface(g.player.position.x,-g.player.position.z))>1.1 or not g.player.is_on_floor():
  fail("teleport floor");return
 print("WORLD TELEPORT snow ",g.player.position," grounded=",g.player.is_on_floor())
 var floor=g.player.position.y
 g.devbench.set_flag("flight",true)
 world.drive_override=Vector3.UP
 await wait_frames(30)
 world.drive_override=Vector3.ZERO
 var altitude=g.player.position.y
 if not world.flying or altitude-floor<3.:fail("ascend "+world.message);return
 world.drive_override=Vector3.DOWN
 await wait_frames(10)
 world.drive_override=Vector3.ZERO
 if altitude-g.player.position.y<1.:fail("descend");return
 g.devbench.set_flag("flight",false)
 await wait_frames(12)
 if world.flying or not g.player.is_on_floor():fail("safe landing "+world.message);return
 print("WORLD FLY gain=",altitude-floor," grounded=",g.player.is_on_floor()," altitude=",g.player.position.y)
 g.devbench.perform("teleport",field_index)
 await wait_frames(10)
 dest=places[field_index]
 if Vector2(g.player.position.x,-g.player.position.z).distance_to(Vector2(dest[1],dest[2]))>14.:fail("field teleport");return
 g.devbench.perform("spawn",0)
 await wait_frames(2)
 g.devbench.perform("spawn",1)
 await wait_frames(2)
 g.devbench.perform("dummy")
 await wait_frames(2)
 if world.spawned.size()!=3 or g.pack.size()!=normal_count+3:fail("spawn count "+world.message);return
 var kinds=[]
 for row in world.spawned:
  kinds.append("dummy" if row.dev_dummy else ("boss" if row.boss else "wolf"))
 if kinds!=["wolf","boss","dummy"]:fail("spawn kinds "+str(kinds));return
 print("WORLD SPAWN ",kinds," count=",g.pack.size())
 g.devbench.perform("clear")
 await wait_frames(4)
 if g.pack.size()!=normal_count or not world.spawned.is_empty():fail("clear changed ordinary enemies");return
 # Damage an original target during sandbox. On exit its previous node/dict/HP should restore.
 g.hit_target(original,19)
 if original.hp>=original_hp:fail("test damage did not apply");return
 g.won=not original_won
 g.devbench.end()
 g.set_physics_process(false)
 await wait_frames(3)
 if g.pack.size()!=normal_count or original.hp!=original_hp or original.node.visible!=original_visible or g.won!=original_won or original.node.transform!=original_transform:
  fail("original target state not restored");return
 if world.flying or world.enabled:fail("test world left active");return
 print("WORLD RESTORE original_count=",normal_count," hp=",original.hp," won=",g.won," started_at=",initial," player=",g.player.position)
 print("WORLD TEST PASS")
 quit()
