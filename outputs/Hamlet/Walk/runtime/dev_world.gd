extends RefCounted
# Local, transient development sandbox. No networking, save writes or scene loading.
const LIMIT=12
var g
var field=false
var enabled=false
var flying=false
var flight_wanted=false
var message=""
var body:CharacterBody3D
var motion=CharacterBody3D.MOTION_MODE_GROUNDED
var snap=.65
var home=Vector3.ZERO
var queue=[]
var spawned=[]
var serial=0
var original_pack=[]
var original_won=false
var drive_override=Vector3.ZERO # Explicitly provided by isolated QA, normally zero.

func setup(host,is_field):
 g=host
 field=is_field
 body=g.player if field else g.p

func allowed()->bool:
 return is_instance_valid(g) and is_instance_valid(body) and not (field and (g.field_link!=null or g.network_preview or g.touring or g.film)) and (g.multiplayer.multiplayer_peer==null or g.multiplayer.multiplayer_peer is OfflineMultiplayerPeer)

func activate()->bool:
 if not allowed():message="仅支持本地单机。";return false
 if enabled:return true
 enabled=true
 home=body.position
 motion=body.motion_mode
 snap=body.floor_snap_length
 if field:
  original_won=g.won
  original_pack.clear()
  for e in g.pack:
   var limb_transforms=[]
   for limb in e.node.get_children():
    if limb is Node3D:limb_transforms.append([limb,limb.transform])
   original_pack.append([e,e.duplicate(true),e.node.transform,e.node.visible,limb_transforms])
 message="单机世界工具已开启。"
 return true

func deactivate():
 queue.clear()
 flight_wanted=false
 if is_instance_valid(body) and flying:
  body.motion_mode=motion
  body.floor_snap_length=snap
  body.velocity=Vector3.ZERO
  g.jumping.reset(body)
 flying=false
 if is_instance_valid(g) and field:
  if spawned.is_empty():_cancel_combat()
  _clear()
  for entry in original_pack:
   var e=entry[0];var original=entry[1]
   if not is_instance_valid(original.node):continue
   e.clear()
   e.merge(original,true)
   original.node.transform=entry[2]
   original.node.visible=entry[3]
   for limb in entry[4]:
    if is_instance_valid(limb[0]):limb[0].transform=limb[1]
   if not g.pack.has(e):g.pack.append(e)
  g.won=original_won
  g.aim=null
  original_pack.clear()
 enabled=false
 message="单机世界工具已关闭。"

func request_flight(on:bool)->bool:
 if not enabled or not allowed():return false
 flight_wanted=on
 queue.append(["flight",on])
 return true

func points()->Array:
 if not field:return []
 return [["青松城",-405.,363.],["赤沙城",405.,363.],["青芒甸",-285.,907.],["日照坪",264.,1130.],["回风泽",-92.,1430.],["湿地栈桥",-1042.19,-874.5],["风车磨坊",1318.,1141.],["北部雪山",-281.12,2783.51],["西岭谷地",-1860.,1200.],["东部田野",1060.,1100.]]

func request_travel(x:float,d:float)->bool:
 if not enabled or not allowed() or not field:
  message="地图传送仅限单机原野。";return false
 if not is_finite(x) or not is_finite(d) or absf(x)>2492. or d< -1694. or d>3290.:
  message="坐标超出可游玩地图。";return false
 queue.append(["travel_prepare",x,d])
 return true

func request_spawn(kind:String)->bool:
 if not enabled or not allowed() or not field:
  message="刷怪与训练靶仅限单机原野。";return false
 if not kind in ["wolf","boss","dummy"]:
  message="未知测试目标。";return false
 if spawned.size()>=LIMIT:
  message="测试生成已达上限，请先清除。";return false
 queue.append(["spawn",kind])
 return true

func request_clear()->bool:
 if not enabled or not allowed() or not field:return false
 queue.append(["clear"])
 return true

func _bounds(p:Vector3)->bool:
 if field:return absf(p.x)<2498. and p.z> -3296. and p.z<1700.
 return absf(p.x)<125. and p.z> -145. and p.z<145.

func _safe_floor(x:float,z:float,high:float,low:float)->Vector3:
 var q=Vector3(x,high,z)
 if not _bounds(q):return Vector3.INF
 var space=g.get_world_3d().direct_space_state
 var ray=PhysicsRayQueryParameters3D.create(q,Vector3(x,low,z),1,[body.get_rid()])
 var hit=space.intersect_ray(ray)
 if hit.is_empty() or hit.normal.y<.72:return Vector3.INF
 var pt=hit.position+Vector3.UP*.10
 var shape=CapsuleShape3D.new()
 shape.height=1.81
 shape.radius=.32
 var query=PhysicsShapeQueryParameters3D.new()
 query.shape=shape
 query.transform=Transform3D(Basis.IDENTITY,pt+Vector3.UP*.95)
 query.exclude=[body.get_rid()]
 query.collision_mask=1
 if not space.intersect_shape(query,1).is_empty():return Vector3.INF
 return pt

func _field_floor(x:float,z:float)->Vector3:
 var y=g.prairie.surface(x,-z)
 var cx=clampi(roundi((x+2520.)/6.),0,840)
 var cd=clampi(roundi((-z+1722.)/6.),0,840)
 if g.prairie.atlas[(cd*841+cx)*4+3]<0. and y<3.04:return Vector3.INF
 if g.prairie.pool_depth(x,-z)>.15 or (g.prairie.bed(x,-z)<0. and y<-.025):return Vector3.INF
 return _safe_floor(x,z,y+3.,y-1.25)

func _pick(x:float,z:float,near_y:float,spread:float=12.)->Vector3:
 var offsets=[Vector2.ZERO]
 for rad in [2.,4.,7.,12.]:
  if rad>spread:continue
  for j in 8:
   offsets.append(Vector2.from_angle(j*TAU/8.)*rad)
 for off in offsets:
  var here=Vector3(x+off.x,0,z+off.y)
  if not _bounds(here):continue
  var p=Vector3.INF
  if field:
   p=_field_floor(here.x,here.z)

  else:
   p=_safe_floor(here.x,here.z,minf(60.,near_y+.3),-3.)
  if p.is_finite():return p
 return Vector3.INF

func _notice(msg:String):
 message=msg
 if field:g.inform(msg)

func _reset_motion():
 g.jumping.reset(body)
 body.velocity=Vector3.ZERO
 if field:
  g.stride=Vector3.ZERO
  g.dodge=0.
  g.hurt=0.
  g.fighter.cancel()
  g.conduct.stop(g)
  g.weave.cancel(g)
 else:g.walking=Vector3.ZERO

func _flight(on:bool):
 if on==flying:return
 if on:
  _reset_motion()
  flying=true
  body.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
  body.floor_snap_length=0.
  _notice("自由飞行：WASD / 空格升 / Ctrl 降 / Shift 加速")
  return
 var land=_pick(body.position.x,body.position.z,body.position.y)
 if not land.is_finite():
  flight_wanted=true
  _notice("当前下方没有安全落脚点，请移动至开阔地再关闭飞行。")
  return
 _reset_motion()
 body.motion_mode=motion
 body.floor_snap_length=snap
 body.position=land
 flying=false
 _notice("已安全落地，恢复正常移动。")

func _travel(x:float,d:float,previous:Vector3):
 var p=_pick(x,-d,0.)
 if not p.is_finite():
  body.position=previous
  body.velocity=Vector3.ZERO
  g.prairie.stream_ground(previous)
  _notice("附近没有安全落点，未移动。");return
 g.travel_to(p.x,-p.z)
 body.position=p
 body.velocity=Vector3.ZERO
 if flying:
  body.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
  body.floor_snap_length=0.
 _notice("已到达 %.1f / %.1f"%[p.x,-p.z])

func _spawn(kind:String):
 if spawned.size()>=LIMIT:
  _notice("测试生成已达上限，请先清除。");return
 var p=Vector3.INF
 var forward=-Basis(Vector3.UP,g.yaw).z
 for n in [6.,9.,12.,15.]:
  for k in [0.,.55,-.55,1.,-1.]:
   var look=forward.rotated(Vector3.UP,k)
   var pos=body.position+look*n
   var cand=_field_floor(pos.x,pos.z)
   if not cand.is_finite() or cand.distance_to(body.position)<4.5:continue

   var clear=true
   for other in g.pack:
    if is_instance_valid(other.node) and other.node.position.distance_to(cand)<4.:
     clear=false;break
   if clear:
    p=cand
    break
  if p.is_finite():break
 if not p.is_finite():
  _notice("附近地形拥挤，未刷怪。请移到平地。");return
 var b=kind=="boss"
 var dummy=kind=="dummy"
 var n:Node3D
 if dummy:
  n=Node3D.new()
  var post=MeshInstance3D.new()
  var post_mesh=CylinderMesh.new()
  post_mesh.top_radius=.22;post_mesh.bottom_radius=.32;post_mesh.height=1.85
  post.mesh=post_mesh;post.position.y=.94
  var mat=StandardMaterial3D.new();mat.albedo_color=Color("a27745");post.material_override=mat
  n.add_child(post)
  var disk=MeshInstance3D.new();var face=SphereMesh.new()
  face.radius=.52;face.height=1.04;disk.mesh=face;disk.position.y=1.38;disk.scale=Vector3(1.,1.,.52)
  var bright=StandardMaterial3D.new();bright.albedo_color=Color("e0b356");disk.material_override=bright;n.add_child(disk)
  var title=Label3D.new();title.text="训练靶";title.position.y=2.45;title.billboard=BaseMaterial3D.BILLBOARD_ENABLED;title.font_size=32;title.pixel_size=.006;n.add_child(title)
 else:
  n=load("res://King.glb" if b else "res://Wolf.glb").instantiate()
  n.rotation.y=PI
  n.scale=Vector3.ONE*(1.91 if b else .96)
 serial+=1
 n.name="LocalTestTarget%d"%serial
 g.add_child(n)
 n.position=p
 var life=9999 if dummy else (1260 if b else 134)
 var e={"node":n,"home":p,"hp":life,"full":life,"boss":b,"phase":0,"cd":0.,"dir":Vector3.ZERO,"stun":0.,"gait":0.,"hit":false,"warn":null,"dev_spawned":true,"dev_dummy":dummy}
 spawned.append(e)
 g.pack.append(e)
 _notice("已生成 "+("训练靶" if dummy else ("狼王" if b else "荒原狼"))+"（%d/%d）"%[spawned.size(),LIMIT])

func _cancel_combat():
 g.conduct.reset(g)
 g.weave.cancel(g)
 for shot in g.weave.active:
  if shot.has("plume") and is_instance_valid(shot.plume):shot.plume.queue_free()
 g.weave.active.clear()
 g.fighter.cancel()
 for s in g.swords:
  g.store_sword(s)
  s.mode=0
func _clear():
 if spawned.is_empty():return
 _cancel_combat()
 if g.aim!=null and g.aim.get("dev_spawned",false):g.aim=null
 for e in spawned:
  g.pack.erase(e)
  if is_instance_valid(e.node):
   e.node.hide()
   e.node.queue_free()
 spawned.clear()
 _notice("已清除本次测试生成的目标，原地图怪物未动。")

func tick(dt:float,modal_open)->bool:
 if not enabled:return false
 if not allowed():deactivate();return false
 if not queue.is_empty():
  var q=queue.pop_front()
  match q[0]:
   "flight":_flight(q[1])
   "travel_prepare":
    var previous=body.position
    g.prairie.stream_ground(Vector3(q[1],0,-q[2]))
    body.position=Vector3(q[1],g.prairie.surface(q[1],q[2])+5.,-q[2])
    body.velocity=Vector3.ZERO
    queue.push_front(["travel",q[1],q[2],previous])
    return true
   "travel":_travel(q[1],q[2],q[3])
   "spawn":_spawn(q[1])
   "clear":_clear()
 if not flying:return false
 var vector=Vector3.ZERO
 if not modal_open:
  var rot=Basis(Vector3.UP,g.yaw) if field else body.basis
  vector=rot*Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0.,float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
  vector.y=float(Input.is_physical_key_pressed(KEY_SPACE))-float(Input.is_physical_key_pressed(KEY_CTRL))
  if drive_override.length_squared()>.0001:vector=drive_override
 body.velocity=vector.normalized()*(42. if Input.is_physical_key_pressed(KEY_SHIFT) else 14.)
 body.move_and_slide()
 if field:
  body.position.x=clampf(body.position.x,-2498.,2498.)
  body.position.z=clampf(body.position.z,-3296.,1700.)
  body.position.y=clampf(body.position.y,g.prairie.surface(body.position.x,-body.position.z)+.1,500.)
  g.stride=Vector3.ZERO
 else:
  body.position.x=clampf(body.position.x,-125.,125.)
  body.position.z=clampf(body.position.z,-145.,145.)
  body.position.y=clampf(body.position.y,-2.5,120.)
  g.walking=Vector3.ZERO
 g.jumping.air=1.
 g.jumping.flight=false
 return true
