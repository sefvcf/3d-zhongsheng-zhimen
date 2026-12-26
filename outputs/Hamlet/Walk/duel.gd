extends Node3D
var devbench=preload("res://runtime/dev_bench.gd").new()
var pause_ui=preload("res://runtime/pause_menu.gd").new()
var districts=[]
var prairie=preload("res://commons.gd").new()
var survey_input=Vector3.ZERO
var touring=false
var grass_times=[]
func travel_to(x,d):
 jumping.reset(player)
 fighter.cancel()
 conduct.reset(self)
 conduct.rack.breadcrumbs.clear()
 for s in swords:
  s.vertical=false
  s.obstructed=false
  s.mode=0
  s.placed=false
  s.obj.hide()
  s.trail.clear()
  s.erase("via")
 weave.cancel(self)
 for shot in weave.active:
  if shot.has("plume") and is_instance_valid(shot.plume):shot.plume.queue_free()
 weave.active.clear()
 stride=Vector3.ZERO
 player.position=Vector3(x,prairie.surface(x,d)+.22,-d)
 player.velocity=Vector3.ZERO
 yaw=0
func scenic():
 touring=true
 set_physics_process(false)
 for item in [ui,meter,bar,status,hero,red]:item.hide()
 for sword in swords:sword.obj.hide()
 for shot in [["ExitView",0,1.62,14,1,1.45,78],["EastVerge",25,1.58,29,81,1.74,64],["NorthTrace",0,2.11,632,-45,1,731],["TraceSky",114,109,523,-28,0,701],["ForkSouth",0,2.5,83,0,1.1,200],["BogLook",-287,1.61,1018,-300,1.2,1050]]:
  camera.position=Vector3(shot[1],shot[2],-shot[3])
  camera.look_at(Vector3(shot[4],shot[5],-shot[6]))
  for k in 48:prairie.follow(camera.position)
  for k in 6:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../"+shot[0]+".png"))
 get_tree().quit()
func fir_preview():
 touring=true
 ui.hide()
 status.hide()
 travel_to(-333,970)
 pitch=.08
 for k in 50:await get_tree().physics_frame
 survey_input=Vector3.FORWARD*1.5
 for i in 144:
  await get_tree().physics_frame
  if i%6==5:
   await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../Fir%02d.jpg"%int(i/6)),.95)
   print("forest ",player.position," ",player.is_on_floor())
 get_tree().quit()
func wet_preview():
 touring=true
 ui.hide()
 status.hide()
 travel_to(-285,1027)
 pitch=.41
 for k in 48:await get_tree().physics_frame
 survey_input=Vector3.FORWARD*.75
 for i in 120:
  await get_tree().physics_frame
  if i%5==4:
   await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../Wake%02d.jpg"%int(i/5)),.94)
 print("WADING ",player.position," ",player.is_on_floor())
 get_tree().quit()
func check_fields():
 touring=true
 ui.hide()
 status.hide()
 for shot in [["Sward",-285,907],["Sunfield",264,1130],["Windreach",-92,1430],["OldPath",0,20],["Hollow",15,949],["StoneGate",-92,1514],["WestFork",52,811],["MesaEdge",279,1188],["TrailBend",-132,879],["Fen",-285,1011],["Fording",-285,1034],["ReedBank",-310,1022]]:
  travel_to(shot[1],shot[2])
  if shot[0]=="WestFork":yaw=1.04
  if shot[0]=="TrailBend":yaw=1.56
  pitch=.015 if shot[0]=="MesaEdge" else .19
  if shot[0]=="MesaEdge":yaw=-.38
  if shot[0]=="ReedBank":yaw=-1.09
  if shot[0]=="Fording":pitch=.33
  for frame in 44:await get_tree().physics_frame
  print(shot[0]," ",player.position," grounded ",player.is_on_floor())
  if DisplayServer.get_name()!="headless":
   for frame in 4:await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../"+shot[0]+".png"))
 if DisplayServer.get_name()!="headless":
  travel_to(0,1035)
  for k in 28:await get_tree().physics_frame
  for warm in 18:await get_tree().physics_frame
  print("warp max ms ",grass_times.max())
  survey_input=Vector3.FORWARD*2.
  var prev=Time.get_ticks_usec()
  var costs=[]
  grass_times.clear()
 
  for frame in 85:
   await get_tree().physics_frame
   var clock=Time.get_ticks_usec()
   costs.append((clock-prev)*.001)
   prev=clock
   if frame==84:
    grass_times.sort()
    print("Grass build max ms ",grass_times.back())
    costs.sort()
    print("physics loop wall ms median/p95/max ",costs[42]," ",costs[80]," ",costs[84])
   if frame in [20,53,84]:
    await RenderingServer.frame_post_draw
    print("Stride ",player.position," contact ",player.is_on_floor())
    get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../Stride%d.png"%frame))
  set_physics_process(false)
  travel_to(-285,907)
  for k in 46:prairie.follow(player.position)
  for blade in swords:blade.obj.hide()
  hero.hide()
  camera.position=Vector3(-285,.68,-909)
  camera.look_at(Vector3(-287,.3,-916))
  for frame in 6:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../Bloom.png"))
  travel_to(-310,1015)
  hero.hide()
  for k in 46:prairie.follow(player.position)
  camera.position=Vector3(-308,1.04,-1017)
  camera.look_at(Vector3(-288,.27,-1036))
  for k in 5:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../RillClose.png"))
  camera.position=Vector3(-358,46,-991)
  camera.look_at(Vector3(-281,0,-1042))
  for k in 5:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../RillSky.png"))
  camera.position=Vector3(90,154,-835)
  camera.look_at(Vector3(-120,0,-1120))
  for frame in 5:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../WildSky.png"))
 else:
  travel_to(0,690)
  for dest in [Vector2(0,825),Vector2(-285,907),Vector2(-200,907),Vector2(-285,995),Vector2(0,1050),Vector2(264,1130),Vector2(264,1215),Vector2(0,1300),Vector2(-92,1430),Vector2(-92,1530),Vector2(-92,1574),Vector2(-92,1530),Vector2(-92,1430),Vector2(0,1300),Vector2(264,1215),Vector2(264,1130),Vector2(0,1050),Vector2(-285,995),Vector2(-200,907),Vector2(-285,907),Vector2(0,825),Vector2(0,690)]:
   for frame in 2000:
    var delta2=Vector3(dest.x,0,-dest.y)-player.position
    delta2.y=0
    if delta2.length()<.4:break
    survey_input=delta2.normalized()*2.4
    await get_tree().physics_frame
   print("ROUTE ",dest," ",player.position," grounded ",player.is_on_floor())
 get_tree().quit()
var player=CharacterBody3D.new()
var camera=Camera3D.new()
var hero
var jumping=preload("res://runtime/jump.gd").new()
var fighter=preload("res://runtime/qingshan.gd").new()
var close_fade=0.
var pack=[]
var swords=[]
var hp=100
var vitals=preload("res://runtime/journey.gd").new()
var showers
var sky_clock=preload("res://runtime/almanac.gd").new()
var satchel
var live_run=false
var network_preview=false
var field_link
var conduct=preload("res://runtime/conduct.gd").new()
var weave=preload("res://runtime/weave.gd").new()
var arts=preload("res://runtime/arts.gd").new()
const Motion=preload("res://runtime/motion.gd")
var stride=Vector3.ZERO
var recoil=Vector3.ZERO
var pace=0.
var blade_count=5
func clear_line(a,b):
 return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1,[player.get_rid()])).is_empty()
const Trail=preload("res://runtime/depth/trail.gd")
func hit_target(e,amount):
 if e.hp<=0:return
 if live_run and not field_link:
  var t=Trail.init(vitals.bag)
  amount=roundi(amount*(1.+(.16 if 1 in t.wear else (.08 if 0 in t.wear else 0.))+(.1 if t.role==1 else 0.)))
 e.hp=maxi(0,e.hp-amount)
 e.stun=.13
 if live_run and not touring:
  var hit=preload("res://runtime/bloom.gd").new()
  hit.tone=Color(arts.TINT.get(arts.last_spell,"ffe49b"))*1.9
  hit.spawn(self,"impact",e.node.position+Vector3.UP*(1.7 if e.boss else 1.),.24)
  flash=maxf(flash,.115 if amount>15 else .055)
 if e.hp==0:
  ring(e.node.position+Vector3.UP*.1,3.,Color.GOLD,.46)
  e.burn=0
  e.node.hide()
  e.cd=18.
  if live_run and not field_link and not e.get("dev_spawned",false) and not vitals.test_session:
   var loot=Trail.init(vitals.bag)
   Trail.gain(loot,1)
   Trail.add(loot,3,1)
   if e.boss or int(loot.xp[1])%5==0:
    Trail.add(loot,4,1)
    inform("霜牙 +1   月髓 +1    J 工坊")
   else:inform("霜牙 +1    J 工坊")
   vitals.checkpoint()
  if e.boss and not e.get("dev_spawned",false):won=true
func take_hit(incoming,dir,attacker=null):
 if live_run and not field_link and vitals.test_is_invulnerable():return
 if hurt>0 or dodge>0:return
 if attacker!=null and conduct.live and conduct.id=="metal" and conduct.rack.intercept(self,conduct,dir,attacker.node.position+Vector3.UP,incoming):
  attacker.phase=0
  attacker.cd=.84
  attacker.stun=.19
  attacker.root_time=.16
  return
 hurt=.38
 recoil=dir.normalized()
 var loss=vitals.damage(incoming) if live_run else incoming
 if live_run and 5 in Trail.init(vitals.bag).wear:loss=maxi(1,roundi(loss*.88))
 if live_run and vitals.bag.worn:loss=maxi(1,roundi(loss*.8))
 hp-=maxi(1,roundi(loss*.4)) if arts.ward>0 else loss
 spark(player.position+Vector3.UP,Color("ff5437"))

var notice=""
var notice_time=0.
func inform(txt):
 notice=txt
 notice_time=1.25
func _exit_tree():
 if vitals.test_session:
  devbench.leave_scene()
  return
 if live_run:vitals.checkpoint()
var time=0.
var dodge=0.
var lock=0.
var dash=Vector3.ZERO
var hurt=0.
var cast=0.
var flash=0.
var yaw=0.
var pitch=.19
var ui=Label.new()
var meter=Label.new()
var bar=ColorRect.new()
var red=ColorRect.new()
var actor
var film=false
var won=false
var moving=0.
var aim=null
var arena=false
var status=Label.new()
var step=0.
var lingli_ui=null
func rigid(at,size):
 var b=StaticBody3D.new()
 add_child(b)
 b.position=at
 var c=CollisionShape3D.new()
 b.add_child(c)
 c.shape=BoxShape3D.new()
 c.shape.size=size
func _ready():
 film="--demo" in OS.get_cmdline_user_args()
 arena=get_tree().get_meta("boss",false) or film or "--boss" in OS.get_cmdline_user_args()
 get_tree().set_meta("boss",false)
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 var sm=ShaderMaterial.new()
 sm.shader=load("res://clouds.gdshader")
 env.sky.sky_material=sm
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("e0edff")
 env.ambient_light_energy=.42
 env.fog_enabled=true
 env.fog_density=.00058
 env.fog_light_color=Color("a5cce6")
 env.fog_sky_affect=.18
 env.ssao_radius=.86
 env.ssao_intensity=2.3
 env.ssao_power=1.46
 env.glow_enabled=true
 env.glow_intensity=1.1
 env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 add_child(camera)
 camera.environment=env
 camera.fov=55
 add_child(prairie)
 prairie.build()
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-39,-128,0)
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=148
 sun.light_volumetric_fog_energy=3.3
 sun.light_energy=1.46
 sun.light_color=Color("ffedcc")
 for side in [false,true]:
  var city=preload("res://borough.gd").new()
  add_child(city)
  city.build(side)
  districts.append(city)
 var divide=load("res://Divide.glb").instantiate()
 divide.scale=Vector3(4.,1.42,3.65)
 divide.position.z=2080.
 add_child(divide)
 for ridge in divide.get_children():
  if ridge.name=="Groves":ridge.hide()
  if ridge.name=="Ridges":ridge.hide()
  if ridge.name.begins_with("Divide"):
   var cliff=ShaderMaterial.new()
   cliff.shader=load("res://moors.gdshader")
   ridge.extra_cull_margin=1500.
   ridge.material_override=cliff

 add_child(player)
 var shape=CollisionShape3D.new()
 player.add_child(shape)
 shape.shape=CapsuleShape3D.new()
 shape.shape.height=1.81
 shape.shape.radius=.31
 shape.position.y=.91
 hero=load("res://Qingshan.scn").instantiate()
 player.add_child(hero)
 fighter.bind(hero)
 player.position=Vector3(0,0,-125 if arena else -12)
 var forged=[preload("res://JinYan.glb"),preload("res://JinYue.glb"),preload("res://JinDai.glb"),preload("res://JinChi.glb"),preload("res://JinLian.glb")]
 for i in range(5):
  var sword=forged[i].instantiate()
  sword.rotation.z=[-.68,-.43,.16,.51,.73][i]
  var pivot=Node3D.new()
  add_child(pivot)
  pivot.add_child(sword)
  sword=pivot
  sword.hide()
  swords.append({"obj":sword,"mode":0,"wait":0.,"target":null,"trail":[]})
 for pos in [Vector3(-8,0,-54),Vector3(9,0,-64),Vector3(14,0,-76),Vector3(-24,0,-82),Vector3(-121,0,-203),Vector3(138,0,-198),Vector3(0,0,-139)]:
  var boss=pos.z==-139
  var n=load("res://King.glb" if boss else "res://Wolf.glb").instantiate()
  add_child(n)
  n.position=pos
  n.rotation.y=PI
  n.scale=Vector3.ONE*(1.91 if boss else .96)
  var life=1260 if boss else 134
  pack.append({"node":n,"home":pos,"hp":life,"full":life,"boss":boss,"phase":0,"cd":0.,"dir":Vector3.ZERO,"stun":0.,"gait":0.,"hit":false,"warn":null})
 actor=pack.back()
 var hud=CanvasLayer.new()
 add_child(hud)
 hud.add_child(red)
 red.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for lab in [ui,meter]:
  hud.add_child(lab)
  lab.add_theme_font_size_override("font_size",19)
  lab.add_theme_constant_override("outline_size",5)
  lab.modulate=Color("ffedc5")
 ui.position=Vector2(26,24)
 var backing=StyleBoxFlat.new()
 backing.bg_color=Color(.035,.08,.1,.73)
 backing.set_corner_radius_all(8)
 backing.set_content_margin_all(12)
 ui.add_theme_stylebox_override("normal",backing)
 hud.add_child(status)
 status.add_theme_font_size_override("font_size",21)
 status.add_theme_constant_override("outline_size",6)
 status.modulate=Color("ffe795")
 hud.add_child(bar)
 bar.color=Color("f15b32")
 if not film:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 player.floor_snap_length=.65
 if "--scenic" in OS.get_cmdline_user_args():scenic()
 if "--fir" in OS.get_cmdline_user_args():fir_preview()
 if "--wet" in OS.get_cmdline_user_args():wet_preview()
 if "--wildcheck" in OS.get_cmdline_user_args():check_fields()
 if not film and DisplayServer.get_name()!="headless":
  lingli_ui=preload("res://ui/lingli_hud.gd").new()
  add_child(lingli_ui)
  lingli_ui.setup(self,"march")
  jumping.hints(lingli_ui)
  live_run=not network_preview and not touring and (OS.get_cmdline_user_args().is_empty() or OS.get_cmdline_user_args()==PackedStringArray(["--boss"]))
  if live_run:
   for s in swords:s.obj.get_child(0).position.z+=.56
   vitals.begin(self,true)
   showers=preload("res://runtime/showers.gd").new()
   add_child(showers)
   sky_clock.bind(sun,env,vitals.clock_hour)
   satchel=preload("res://runtime/satchel.gd").new()
   add_child(satchel)
   satchel.setup(self)
  for old_ui in [ui,meter,bar,status]:old_ui.modulate.a=0.
 if "--field-client" in OS.get_cmdline_user_args() and not film:
  field_link=preload("res://runtime/field_link.gd").new()
  field_link.name="FieldNet"
  add_child(field_link)
  if field_link.open(false,prairie)!=OK:
   push_error("Field connection failed")
   get_tree().quit(2)
   return
  for foe in pack:foe.node.hide()
 if live_run or field_link:
  pause_ui.setup(self,true,field_link!=null)
  if live_run and not field_link:devbench.setup(self,true)
 if film:record()
func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and conduct:
  conduct.stop(self)
  fighter.cancel()
  jumping.pending=0.
  conduct.consumed_mouse=false
  if field_link:field_link.cancel_fire()
func _input(e):
 if pause_ui.is_inside_tree() and pause_ui.handle(e):return
 if field_link:
  if e is InputEventKey and e.pressed and e.keycode==KEY_ALT:
   var instant=axes()
   field_link.desired=Vector2(instant.x,-instant.z)
   field_link.look=Vector2(-sin(yaw),cos(yaw))
  if field_link.fire_event(e):return
 if live_run and (satchel.panel.visible or lingli_ui.is_modal_open()):
  conduct.stop(self)
 if live_run and e is InputEventKey and not e.pressed:
  conduct.end(self,e.keycode)
 if live_run and conduct.live and conduct.id=="metal" and e is InputEventKey and e.pressed and conduct.rack.key(self,e.keycode):return
 if live_run and e is InputEventMouseButton and conduct.mouse(self,e):return
 if e is InputEventKey and not e.pressed:weave.release(e.keycode)
 if film:return
 if satchel and not lingli_ui.is_modal_open() and satchel.handle(e):
  get_viewport().set_input_as_handled()
  return
 if lingli_ui and lingli_ui.handle_input(e):
  get_viewport().set_input_as_handled()
  return
 if lingli_ui and lingli_ui.is_modal_open():return
 if e.is_action_pressed("ui_cancel"):
  conduct.stop(self)
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
  var motion=pause_ui.mouse(e)
  yaw-=motion.x*.003
  pitch=clamp(pitch+motion.y*.003,-.35,1.09)
 if e is InputEventMouseButton and e.pressed:
  if lingli_ui and lingli_ui.is_point_on_hud(e.position):return
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  if e.button_index==2:recall()
  if e.button_index==1 and live_run and not field_link and not satchel.panel.visible and not conduct.consumed_mouse and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
   fighter.press()
 if e is InputEventKey and e.pressed and not e.echo:
  if field_link:return
  if live_run and e.keycode==KEY_N:
   inform(sky_clock.skip())
   vitals.clock_hour=sky_clock.time
  if e.keycode==KEY_3:travel_to(-285,907)
  if e.keycode==KEY_4:travel_to(264,1130)
  if e.keycode in [KEY_6,KEY_7,KEY_8]:
   var grove=prairie.FORESTS[e.keycode-KEY_6]
   travel_to(grove.x+prairie.winding(-76.),grove.y-76.)
   pitch=.08
  if e.keycode==KEY_5:travel_to(-92,1430)
  if live_run and e.keycode==KEY_F2:
   if conduct.id!="" or weave.kind!="" or hurt>0 or dodge>0 or cast>0 or arts.cooldown>0:inform("动作结束后再切换")
   else:vitals.cycle()
  if live_run and e.keycode in [KEY_Q,KEY_E]:
   conduct.begin(self,lingli_ui._state.slots[0 if e.keycode==KEY_Q else 1],e.keycode)
  if e.keycode==KEY_R:
   conduct.stop(self)
   recall()
  if e.keycode==KEY_SPACE and not touring and not devbench.world.flying:jumping.request()
  if e.keycode==KEY_ALT:evade()
  if e.keycode==KEY_H:
   get_tree().change_scene_to_file("res://Main.tscn")
   return
  if e.keycode==KEY_B:travel_to(0,125)
  if e.keycode==KEY_1:travel_to(-405,363);pitch=.12
  if e.keycode==KEY_2:travel_to(405,363);pitch=.12
func axes():
 return Basis(Vector3.UP,yaw)*Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),0,float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).normalized()
func evade():
 if lock>0 or hurt>.22 or jumping.flight:return
 if live_run and not vitals.evade():
  inform("体力不足")
  return
 if live_run:preload("res://runtime/bloom.gd").new().spawn(self,"dash",player.position,.45)
 dash=Motion.direction(axes(),stride,yaw)
 dodge=.38
 lock=1.05
func recall():
 for s in swords:
  if s.mode!=0:s.mode=3
func volley():
 if conduct.id!="" or conduct.consumed_mouse or weave.kind!="" or weave.brace>0:return
 if cast>0 or hurt>.22:return
 if live_run:
  blade_count=arts.blades(vitals)
  if blade_count==0 or (vitals.spirit<3 and not vitals.test_has_spirit()):
   if aim and aim.node.position.distance_to(player.position)<3.3 and clear_line(player.position+Vector3.UP,aim.node.position+Vector3.UP):
    cast=.49
    arts.last_spell=""
    gesture=.34
    hit_target(aim,roundi(vitals.stats.attack*.48))
    spark(aim.node.position+Vector3.UP,Color("fff2c9"))
   else:inform("靠近至三米内可近击")
   return
 if not aim:return
 if live_run and not clear_line(player.position+Vector3.UP,aim.node.position+Vector3.UP):
  inform("前方有遮挡")
  return
 var ready_count=0
 for blade in swords.slice(0,blade_count):
  if blade.mode==0:ready_count+=1
 if ready_count==0:return
 if live_run and not vitals.test_has_spirit():ready_count=mini(ready_count,int(vitals.spirit/3))
 if live_run and not vitals.fire(ready_count):
  inform("灵力不足" if vitals.metal else "御剑需要御灵基础与金属性")
  return
 if live_run:
  gesture=.52
  arts.last_spell="metal"
 else:ring(player.position+Vector3.UP*.09,1.47,Color("ffcf56"),.43)
 for i in blade_count:
  var s=swords[i]
  if s.mode==0 and ready_count>0:
   ready_count-=1
   s.mode=1;s.wait=i*.063;s.target=aim
 cast=.91
func stroke(a,b,w,color,life):
 if a.distance_to(b)<.005:return
 var o=MeshInstance3D.new()
 add_child(o)
 o.mesh=BoxMesh.new()
 o.mesh.size=Vector3(w,w,a.distance_to(b))
 o.position=(a+b)*.5
 o.look_at(b,Vector3.RIGHT if abs((b-a).normalized().y)>.98 else Vector3.UP)
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color=color
 mat.emission_enabled=true
 mat.emission=color*3
 o.material_override=mat
 var t=create_tween()
 t.tween_property(o,"scale",Vector3(.01,.01,.92),life)
 t.tween_callback(o.queue_free)
func ring(center,r,color,life):
 var last=center+Vector3.RIGHT*r
 for j in range(1,37):
  var q=center+Vector3(cos(j*TAU/36),0,sin(j*TAU/36))*r
  stroke(last,q,.048,color,life)
  last=q
func spark(center,color):
 for i in 13:
  var dir=Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)).normalized()
  stroke(center+dir*.13,center+dir*randf_range(.38,1.26),.033,color,.17)
func gate_point(i):
 var side=1. if i%2==0 else -1.
 var base=player.position+Vector3.UP*1.49
 var offset=Basis(Vector3.UP,yaw)*Vector3(side*(.96+.34*floori(i/2.)),.46*floori(i/2.),-.6-.21*(i%2))
 if not live_run:return base+offset
 if not conduct.rack.free_at(self,base):return base
 return conduct.rack.sweep(self,base,base+offset)

func ripple(pos):
 var rim=MeshInstance3D.new()
 var mesh=TorusMesh.new()
 mesh.inner_radius=.19
 mesh.outer_radius=.204
 mesh.rings=32
 mesh.ring_segments=6
 rim.mesh=mesh
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color=Color(2.4,1.34,.38)
 rim.material_override=mat
 add_child(rim)
 rim.position=pos
 rim.rotation=Vector3(PI*.5,yaw,0)
 rim.scale=Vector3.ONE*.08
 var tw=rim.create_tween()
 tw.tween_property(rim,"scale",Vector3(1.,1.,1.4),.073)
 tw.tween_property(rim,"scale",Vector3(.01,.01,.01),.16)
 tw.tween_callback(rim.queue_free)

func manifest(s,i):
 var p=gate_point(i)
 if live_run and not conduct.rack.free_at(self,p):return false
 s.obj.position=p
 s.placed=true
 s.return_age=0.
 s.obstructed=false
 s.vertical=false
 s.trail.clear()
 s.erase("via")
 ripple(p)
 return true

func store_sword(s):
 if s.get("placed",false) and not s.get("obstructed",false):ripple(s.obj.position)
 s.obj.hide()
 s.placed=false
 s.target=null
 s.trail.clear()
 s.vertical=false
 s.erase("via")

func fly(dt):
 for i in 5:
  var s=swords[i]
  var o=s.obj
  var k=i-(blade_count-1)*.5
  if s.mode==0 or s.mode==4:continue
  if s.mode==1:
   s.wait-=dt
   if s.wait>0:continue
   if not manifest(s,i):
    s.mode=0
    continue
   o.basis=Basis(Vector3.UP,yaw)
   s.mode=2
   continue
  if not s.get("placed",false):
   s.mode=0
   continue
  var home=gate_point(i)
  var start=o.position
  var dest=home
  if s.mode==2:
   var e=s.target
   dest=e.node.position+Vector3(0,1.95 if e.boss else 1.,0)
   if e.hp<=0 or dest.distance_to(player.position)>42 or (live_run and not clear_line(start,start.move_toward(dest,dt*32.))):s.mode=3
   else:
    var d=start.distance_to(dest)
    dest+=Basis(Vector3.UP,yaw)*Vector3(k*.19,.24+.13*abs(k),0)*min(1.,d*.18)
    if d<1.13 and (not live_run or (s.get("placed",false) and not s.get("obstructed",false) and not s.get("vertical",false) and clear_line(start,e.node.position+Vector3.UP))):
     s.mode=3
     hit_target(e,(vitals.strike() if live_run else 28)+(10 if arts.created>0 else 0))
     stroke(dest-Vector3(1.3,1.3,.1),dest+Vector3(1.3,1.3,.1),.04,Color("fff7ae"),.18)
     flash=.09
     spark(dest,Color("ffb637"))
  if s.mode==3:dest=home
  if start.distance_to(dest)>.005:o.look_at(dest,Vector3.UP if abs((dest-start).normalized().y)<.98 else Vector3.RIGHT)
  if live_run:conduct.rack.move(self,s,dest,dt*(32 if s.mode==2 else 39),s.mode==3)
  else:o.position=start.move_toward(dest,dt*(32 if s.mode==2 else 39))
  stroke(start,o.position,.074,Color("ffc331") if s.mode==2 else Color("42edff"),.14)
  if s.mode==3:s.return_age=s.get("return_age",0.)+dt
  if s.mode==3 and (o.position.distance_to(home)<.09 or s.return_age>1.65):
   store_sword(s)
   s.mode=0
const Hunt=preload("res://runtime/depth/hunt.gd")
const Roaming=preload("res://runtime/roaming.gd")
func wolves(dt):
 var roam=live_run and not touring and not field_link
 var closest=41. if arts.focus>0 else 35.
 aim=null
 for e in pack:
  var n=e.node
  var delta=player.position-n.position
  delta.y=0
  var d=delta.length()
  e.cd-=dt
  if e.hp<=0:
   if e.cd<=0 and not e.boss and player.position.distance_to(e.home)>15:
    n.position=e.home;n.show();e.hp=e.full;e.phase=0
   continue
  if e.get("burn",0)>0:
   e.ember-=dt
   if e.ember<=0:
    var rain=0.
    if live_run and not touring:
     rain=showers.strength(sky_clock.time,n.position)
     if rain>.01 and showers.under_roof(player,n.position):rain=0.
    e.burn=maxi(0,e.burn-(2 if rain>.45 else 1))
    e.ember+=.5
    hit_target(e,roundi(8.-4.*rain))
    spark(n.position+Vector3.UP,Color("ff7026"))
    if e.hp<=0:continue
  var facing=delta.normalized().dot(Basis(Vector3.UP,yaw).z)
  if d<closest and (facing>.33 or d<4):
   aim=e;closest=d
  if e.get("dev_dummy",false):
   n.position=e.home
   e.root_time=maxf(0,e.get("root_time",0)-dt)
   e.stun=maxf(0,e.stun-dt)
   continue
  var chase=d<(34 if e.boss or e.hp<e.full else 18) and player.position.distance_to(e.home)<65
  if roam and chase:e.returning=true
  e.root_time=maxf(0,e.get("root_time",0)-dt)
  e.slow_time=maxf(0,e.get("slow_time",0)-dt)
  var speed=0.
  if e.get("punch_push",Vector3.ZERO).length_squared()>.00001:
   var push=e.punch_push.limit_length(dt*3.5)
   var dest=n.position+push
   if clear_line(n.position+Vector3.UP*.65,dest+Vector3.UP*.65) and not conduct.cover.blocks(n.position,dest,.58) and absf(prairie.surface(dest.x,-dest.z)-prairie.surface(n.position.x,-n.position.z))<.2:
    n.position=dest
    e.punch_push-=push
   else:e.punch_push=Vector3.ZERO
  if e.root_time>0:
   e.phase=0
   n.position.y=e.home.y
  elif e.phase==0:
   var goal=player.position if chase else e.home
   if roam and not chase:goal=Roaming.goal(e,sky_clock.time,dt)
   if roam and chase and not e.boss and not e.get("dev_spawned",false):goal=Hunt.steer(self,e,Hunt.flank(self,e))
   var diff=goal-n.position
   diff.y=0
   if diff.length()>.08:n.look_at(n.position+diff)
   if chase and d< (9.5 if e.boss else 5.) and e.cd<=0 and (not roam or clear_line(n.position+Vector3.UP,player.position+Vector3.UP)):
    e.phase=1;e.cd=.84;e.dir=delta.normalized();e.hit=false
    ring(player.position+Vector3.UP*.055,2.6 if e.boss else 1.45,Color("ff4217"),.92)
   elif diff.length()>(2.8 if chase and goal==player.position else .09):
    speed=5.1 if chase else 3.
    if roam and not chase and not e.get("returning",false):speed=1.55
    if e.slow_time>0:speed*=.4
    var dest=n.position+(diff.limit_length(speed*dt) if roam and not chase and not e.boss else diff.normalized()*speed*dt)
    if conduct.cover.blocks(n.position,dest,1. if e.boss else .58):speed=0.
    elif roam and not chase and not e.boss and not clear_line(n.position+Vector3.UP*.6,dest+Vector3.UP*.6):
     e.returning=true
     speed=0.
    else:n.position=dest
  elif e.phase==1:
   if e.cd<=0:e.phase=2;e.cd=.48
  elif e.phase==2:
   var step_to=n.position+e.dir*dt*(19 if e.boss else 11)
   if conduct.cover.blocks(n.position,step_to,1. if e.boss else .58) or (roam and not Hunt.clear(self,n.position,step_to)):
    e.hit=true
    e.phase=0
    e.cd=.85
    e.stun=.22
    n.position.y=prairie.surface(n.position.x,-n.position.z)
    spark(n.position+Vector3.UP,Color("f2bb76"))
    continue
   if e.dir.dot(delta)>1.93 or not e.hit:n.position=step_to
   n.position.y=.82*sin(clampf(e.cd/.48,0,1)*PI)
   if d<(3.25 if e.boss else 1.84) and not e.hit and (not roam or clear_line(n.position+Vector3.UP,player.position+Vector3.UP)) and not conduct.cover.blocks(n.position,player.position,0.):
    e.hit=true
    take_hit(24 if e.boss else 11,e.dir,e)
   if e.cd<=0:
    e.phase=0;e.cd=1.4;n.position.y=0.
    ring(n.position+Vector3.UP*.09,2.5,Color("ff8429"),.34)
  if roam and (not e.boss or e.get("dev_spawned",false)):
   var jump=.82*sin(clampf(e.cd/.48,0,1)*PI) if e.phase==2 else 0.
   n.position.y=prairie.surface(n.position.x,-n.position.z)+jump
  e.stun-=dt
  e.gait+=speed*dt*2.63
  n.rotation.x=-.16 if e.phase==1 else .29*sin(PI*clampf(e.stun/.13,0.,1.))
  for limb in n.get_children():
   if limb.name.begins_with("Leg"):
    limb.rotation.x=sin(e.gait)*.55*(1 if limb.name in ["Leg0L","Leg1R"] else -1) if speed>0 else (.71 if e.phase==2 else 0.)
   if limb.name=="Plume":limb.rotation.y=.26*sin(time*5)
   if limb.name=="Skull":limb.rotation.x=.06*sin(time*4)
var lens_ball=SphereShape3D.new()
var reach=1.
var gesture=0.
var cast_weight=Vector3.ZERO
var shoulder_turn=0.
var step_y=INF
var lift=0.

var canopy=0.
var slope_light=0.
func _physics_process(dt):
 time+=dt
 gesture=maxf(0,gesture-dt)
 arts.update(dt)
 if live_run:blade_count=arts.blades(vitals)
 var was_dodging=dodge>0
 lock-=dt;dodge-=dt;cast-=dt;hurt-=dt;flash-=dt
 var modal_open=lingli_ui!=null and (lingli_ui.is_modal_open() or (satchel and satchel.panel.visible)) and not touring
 if live_run:
  conduct.rack.record(player.position)
  conduct.tick(self,dt,modal_open)
  weave.tick(self,dt,modal_open)
 notice_time-=dt
 var input=axes() if not film and not modal_open and not pause_ui.opened else Vector3.ZERO
 if film:
  var target=actor.node.position-player.position
  yaw=lerp_angle(yaw,atan2(-target.x,-target.z)+.24,dt*6.)
  if actor.phase==1 and actor.cd<.18 and time>3 and lock<=0:evade()
  if time>1.15 and time<1.21:recall()
  if actor.hp>0 and target.length()<6.4 and dodge<=0:input=Basis(Vector3.UP,yaw)*Vector3(.24,0,.66)
  if time>1 and time>step:
   volley();step=time+1.15
 elif live_run:
  fighter.tick(self,dt,modal_open or touring)
 elif not field_link and not modal_open and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:volley()
 if hp<=0:
  hp=100;player.position=Vector3(0,0,-15);recall()
 var speed=17 if Input.is_key_pressed(KEY_SHIFT) else 7
 if live_run and not touring:
  var sprint=Input.is_key_pressed(KEY_SHIFT) and input.length_squared()>.01 and dodge<=0
  var fast=vitals.tick(dt,sprint) if not modal_open else false
  speed=(17. if fast else 7.)*clampf(vitals.stats.speed/23.,.82,1.2)
 if live_run and Input.is_key_pressed(KEY_CTRL) and not Input.is_key_pressed(KEY_SHIFT):speed=2.45
 var vel=survey_input*7. if touring else input*speed
 if live_run and not touring:
  if weave.kind=="fire":vel*=.45
  elif weave.kind=="earth":vel*=.15
  if fighter.active:vel*=.47
  stride=Motion.accelerate(stride,vel,dt)
  vel=stride
  if hurt>0:
   vel=vel*(1.-smoothstep(.1,.35,hurt))+recoil*5.*pow(hurt/.38,2)
 if was_dodging:
  vel=dash*Motion.speed(dodge,dt)
  stride=Vector3.ZERO
  # Dodge is conveyed by body lean and trailing garments.
 if field_link:vel=field_link.drive(self,vel,dt)
 player.velocity=Vector3(vel.x,player.velocity.y,vel.z)
 prairie.stream_ground(player.position)
 if not devbench.tick(dt,modal_open):jumping.move(player,dt,modal_open or was_dodging or hurt>0 or hp<=0)
 if dodge>0 and player.is_on_wall() and player.get_wall_normal().dot(dash)<-.35:
  dodge=0.
  stride=Vector3.ZERO
 prairie.wake(player.position,dt)
 player.position.x=clamp(player.position.x,-2500.,2500.)
 player.position.z=clamp(player.position.z,-3298.,1702.)
 if DisplayServer.get_name()!="headless":
  var t_start=Time.get_ticks_usec()
  prairie.follow(player.position)
  if touring:grass_times.append((Time.get_ticks_usec()-t_start)*.001)
 var actual=player.get_real_velocity()
 actual.y=0
 var run=clampf(actual.length()/7.,0.,1.)
 pace=lerpf(pace,run,1.-exp(-dt*13.))
 moving+=dt*minf(17.,actual.length()*1.56)
 var roll=sin(PI*clampf(dodge/.38,0,1))
 if field_link and field_link.synced:
  roll=sin(PI*field_link.avatar[multiplayer.get_unique_id()].roll/21.)
 var flinch=smoothstep(0.,.32,hurt)
 var local=Basis(Vector3.UP,-yaw)*actual
 var side=clampf(local.x/10.,-1,1)
 hero.rotation.y=lerp_angle(hero.rotation.y,yaw-.38*side,1.-exp(-dt*18.))
 var hit_axis=Motion.lean(recoil,yaw)
 var dodge_axis=Motion.lean(actual.normalized() if field_link else dash,yaw)
 var phase=clampf(1.-gesture/.52,0.,1.)
 var action=smoothstep(0.,.17,conduct.elapsed) if conduct.live else smoothstep(0.,.23,phase)*(1.-smoothstep(.46,.92,phase))
 action*=(1.-roll)*(1.-flinch)
 var twist=0.
 var dip=0.
 var lean=0.
 if live_run and action>.001:
  match arts.last_spell:
   "earth":
    dip=action*(.21 if conduct.live else .32)
    lean=action*(.22 if conduct.live else .5)
   "fire","metal":
    twist=action*(.34 if not conduct.focus else .09)
    lean=action*(.22 if conduct.focus else .12)
   "water":
    var sweep=conduct.elapsed*3.35 if conduct.live else phase*4.6
    twist=action*(.38*cos(sweep)-.12)*(.38 if conduct.focus else 1.)
    dip=action*(.07+.04*cos(sweep*2.))
    lean=action*(-.044-.069*cos(sweep))
   "wood":
    twist=action*.43*sin(conduct.elapsed*3.7+phase)
    dip=action*.095
   "life","guard","creation":lean=-action*.14
   "space":lean=.48*action
 cast_weight=cast_weight.lerp(Vector3(lean,twist,dip),1.-exp(-dt*(16. if action>.1 else 10.)))
 lean=cast_weight.x
 dip=cast_weight.z
 shoulder_turn=lerpf(shoulder_turn,cast_weight.y,1.-exp(-dt*12.))
 hero.rotation.y+=cast_weight.y*(1.-exp(-dt*18.))
 hero.rotation.x=lerpf(hero.rotation.x,-.32*lean-.034*pace+.24*dodge_axis.x*roll+.39*hit_axis.x*flinch,1.-exp(-dt*22.))
 hero.rotation.z=lerpf(hero.rotation.z,-side*.10+.36*dodge_axis.y*roll+hit_axis.y*flinch*.33,1.-exp(-dt*18.))
 hero.position.y=-.08*dip+.009*pace*abs(sin(moving))-.01*roll+.008*sin(time*2.6)
 var poses=[]
 for sign_side in [1,-1]:
  var spell=Motion.cast_pose(arts.last_spell,sign_side,phase,conduct.live,conduct.elapsed,conduct.focus,conduct.id=="metal" and conduct.rack.guarding) if gesture>0 else Vector2.ZERO
  if conduct.live:
   spell.x+=.1*sin(conduct.elapsed*4.+sign_side)+.16*float(conduct.focus)
  if field_link and field_link.effects.has(multiplayer.get_unique_id()):spell=Vector2(1.17,.21*sign_side)
  poses.append(spell*(1.-roll)*(1.-flinch))
 fighter.airborne=jumping.air
 fighter.landing=jumping.compression()
 fighter.rise=clampf(player.velocity.y/7.7,-1.,1.)
 fighter.drive(local,yaw,dt,dip,arts.last_spell)
 fighter.animate(dt,pace,moving,roll,flinch,poses,conduct.live and conduct.id=="metal" and conduct.rack.guarding)
 if not field_link:wolves(dt)
 fly(dt)
 if not is_finite(step_y) or absf(step_y-player.position.y)>.72:step_y=player.position.y
 step_y=lerpf(step_y,player.position.y,1.-exp(-dt*15.))
 lift=lerpf(lift,clampf(player.get_real_velocity().y*.08,-.22,.22),1.-exp(-dt*8.))
 var pivot=Vector3(player.position.x,step_y+1.4,player.position.z)
 var offset=Basis(Vector3.UP,yaw)*Vector3(.7,6.15*sin(pitch),6.15*cos(pitch))
 var interior=0.
 for city in districts:interior=maxf(interior,city.near_room(player.position))
 var mill_distance=Vector2(player.position.x-1343.,player.position.z+1141.).length()
 interior=maxf(interior,1.-smoothstep(6.4,12.,mill_distance))
 offset*=1.-interior*.59
 var in_street=maxf(absf(absf(player.position.x)-405.),absf(player.position.z+432.))<77.
 if in_street:offset.y+=.45*(1.-interior)-.45*interior
 for blade in swords:
  if live_run and blade.get("vertical",false):blade.obj.basis=Basis(Vector3.RIGHT,PI*.5)
  if field_link or blade.mode==0 or not blade.get("placed",false):blade.obj.visible=false
  elif live_run and (blade.get("obstructed",false) or swords.find(blade)>=blade_count or not blade.get("placed",false)):blade.obj.visible=false
  elif in_street:blade.obj.visible=blade.mode!=0
  elif not touring or hero.visible:blade.obj.visible=true
 var shade=0.
 for c in prairie.FORESTS:
  var w=1.-smoothstep(85.,124.,Vector2(player.position.x,-player.position.z).distance_to(c))
  shade=maxf(shade,w)
  offset*=1.-.25*w
  offset.y+=.46*w
 canopy=move_toward(canopy,shade,dt*2.)
 var env=camera.environment
 if env.ssao_enabled!=in_street:env.ssao_enabled=in_street
 env.volumetric_fog_enabled=canopy>.001
 env.volumetric_fog_density=.008*canopy
 env.volumetric_fog_length=52.
 # On an exposed downhill slope the longer illuminated path washes out the trail.
 var ahead=player.position-Basis(Vector3.UP,yaw).z*15.
 var descent=smoothstep(1.5,7.,player.position.y-prairie.surface(ahead.x,-ahead.z))
 slope_light=lerpf(slope_light,descent,1.-exp(-dt*4.))
 env.volumetric_fog_anisotropy=.38-.24*slope_light
 env.volumetric_fog_albedo=Color.WHITE.lerp(Color(.68,.75,.8),slope_light)
 env.volumetric_fog_ambient_inject=.14
 env.volumetric_fog_sky_affect=.0
 camera.fov=55.+12.*canopy+(8. if in_street else 0.)+16.*interior
 env.ambient_light_energy=.42-.13*canopy+.055*interior
 if live_run and not touring:
  sky_clock.update(dt,player.position.y,player.position)
  showers.follow(player,sky_clock.rain,dt,interior>.78)
  vitals.clock_hour=sky_clock.time
  env.ambient_light_energy*=1.-.27*sky_clock.night
 for mat in prairie.woods_mats.values():mat.set_shader_parameter("focus",pivot)
 offset.x-=Basis(Vector3.UP,yaw).x.x*interior*.22
 offset.z-=Basis(Vector3.UP,yaw).x.z*interior*.22
 offset.y-=lift*interior
 lens_ball.radius=lerpf(.31,.21,interior)
 var check=PhysicsShapeQueryParameters3D.new()
 check.shape=lens_ball
 check.transform=Transform3D(Basis.IDENTITY,pivot)
 check.margin=.025
 check.motion=offset
 check.exclude=[player.get_rid()]
 check.collision_mask=1
 var safe=get_world_3d().direct_space_state.cast_motion(check)[0]
 if safe<1.:safe=maxf(0,safe-.04/offset.length())
 var ray=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pivot,pivot+offset,1,[player.get_rid()]))
 if not ray.is_empty():safe=minf(safe,maxf(0,(pivot.distance_to(ray.position)-.32)/offset.length()))
 reach=minf(safe,lerpf(reach,safe,1.-exp(-dt*6.)))
 var distance_to_lens=offset.length()*reach
 var target_fade=(1.-smoothstep(.96,1.93,distance_to_lens))
 var fade=lerpf(close_fade,target_fade,1.-exp(-dt*(18. if target_fade>close_fade else 10.)))
 fade=maxf(fade,(1.-smoothstep(.52,.96,distance_to_lens)))
 if absf(fade-target_fade)<.004:fade=target_fade
 if fade!=close_fade:
  for mesh in hero.find_children("*","GeometryInstance3D",true,false):
   mesh.transparency=fade
  close_fade=fade
 camera.position=pivot+offset*reach
 camera.look_at(pivot-Basis(Vector3.UP,yaw).z*3.7)
 if pause_ui.prefs.shake and fighter.impact>0:
  var kick=sin(fighter.impact*72.)*fighter.impact*.092
  camera.rotate_object_local(Vector3.UP,kick*(-1 if fighter.stage==2 else 1))
  camera.rotate_object_local(Vector3.RIGHT,-absf(kick)*.7)
 if pause_ui.prefs.shake and (hurt>.22 or flash>0):camera.rotate_object_local(Vector3.RIGHT,sin(time*65.)*(.016*flinch+.085*maxf(0,flash)))
 red.color=Color(1,.1,.02,max(0.,hurt*.57))
 var loc="风禾原"
 if player.position.z< -720:loc="长风丘"
 for idx in 3:
  if Vector2(player.position.x,-player.position.z).distance_to(prairie.CENTERS[idx])<125:loc=["青芒甸","日照坪","回风泽"][idx]
 if player.position.distance_to(Vector3(-405,0,-432))<105:loc="青松城"
 if player.position.distance_to(Vector3(405,0,-432))<105:loc="赤沙城"
 for grove_id in 3:
  if Vector2(player.position.x,-player.position.z).distance_to(prairie.FORESTS[grove_id])<103:loc=prairie.TITLES[grove_id]
 ui.text=loc+"     生命 "+str(hp)+"   /   100    "+("御剑 · 五锋" if not won else "狼王已击败")+"\n左键  剑击    R  收剑    空格  跳跃    Alt  闪避    Shift  疾行\n1  青松城    2  赤沙城    3–5 草场   6–8 林地    B  狼王    H  溪谷"
 if film:ui.text="风禾原    /    金系御剑     ·     生命   "+str(hp)
 var mid=get_viewport().get_visible_rect().size.x*.5
 status.position=Vector2(mid-64,get_viewport().get_visible_rect().size.y-67)
 status.text="狼王已击败" if won else ("闪避" if dodge>0 else ("受击" if hurt>0 else ("御剑齐发" if cast>.63 else ("收剑" if swords.any(func(s):return s.mode==3) else ""))))
 meter.visible=aim!=null
 bar.visible=meter.visible
 if aim:
  meter.text=("训练靶" if aim.get("dev_dummy",false) else ("霜鬃狼王" if aim.boss else "荒原狼"))+"    "+str(aim.hp)+" / "+str(aim.full)
  meter.position=Vector2(mid-91,32)
  bar.position=Vector2(mid-177,67)
  bar.size=Vector2(354.*aim.hp/aim.full,5)
 if live_run and not touring:
  vitals.sync(dt)
  satchel.refresh()
  if notice_time>0:status.text=notice
 if field_link and lingli_ui:field_link.draw_status(self,dt)
 elif lingli_ui:lingli_ui.sync_march(self,dt)
func record():
 for i in 402:
  await RenderingServer.frame_post_draw
  if "--movie" in OS.get_cmdline_user_args():get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../../work/take/%04d.jpg"%i),.95)
  if i in [8,38,51,55,90,142,199,293,360]:
   get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../Fight"+str(i)+".png"))
   print(i," ",hp," ",actor.hp)
 print("final ",hp," ",actor.hp)
 for j in 2:
  player.position=Vector3(-405 if j==0 else 405,0,-365)
  camera.position=player.position+Vector3(13,26,19)
  camera.look_at(player.position+Vector3(0,6,-57))
  set_physics_process(false)
  ui.hide();meter.hide();bar.hide();status.hide()
  for k in 4:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../Town%d.png"%j))
 get_tree().quit()






























