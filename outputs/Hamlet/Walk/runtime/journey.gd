extends "res://runtime/vitals.gd"

const FILE := "user://journey_v3.json"
const Bag=preload("res://runtime/satchel.gd")
var bag=Bag.fresh()
var clock_hour=9.0
var field := false
var timer := 0.0
var host
var body: CharacterBody3D
var active_build: Dictionary
var saved_at := Vector3.ZERO
var saved_angle := 0.0
var valid_point := false
var enabled := false
var test_snapshot: Dictionary = {}

# Enabling testing isolates role writes and takes a full in-memory role snapshot.
# The scene also gates its local panel; a network field never begins a session.
func begin_test_session() -> bool:
	if test_session:return true
	if not enabled or not is_instance_valid(host) or not is_instance_valid(body):return false
	if field and host.get("field_link")!=null:return false
	test_snapshot = {
		"profile":profile, "stats":stats.duplicate(true), "training":training.duplicate(true),
		"metal":metal,"build":active_build.duplicate(true),"bag":bag.duplicate(true),
		"health":health_now(),"stamina":stamina,"spirit":spirit,
		"stamina_delay":stamina_delay,"spirit_delay":spirit_delay,"exhausted":exhausted,
		"saved_at":saved_at,"saved_angle":saved_angle,"valid_point":valid_point,
		"transform":body.transform,"velocity":body.velocity,
		"yaw":host.yaw if field else body.rotation.y,
		"clock":clock_hour,"timer":timer,
		"ui":host.lingli_ui._state.duplicate(true)
	}
	test_session=true
	Data.developer_save_block=true
	return true

func end_test_session() -> bool:
	if not test_session:return true
	if test_snapshot.is_empty():return false
	var s=test_snapshot
	if field:
		host.conduct.reset(host)
		host.conduct.flame.heat=0.0
		host.conduct.flame.locked=false
		host.weave.cancel(host)
		for shot in host.weave.active:
			if shot.has("plume") and is_instance_valid(shot.plume):shot.plume.queue_free()
		host.weave.active.clear()
		host.recall()
		host.yaw=s.yaw
		host.hp=s.health
		host.arts.cooldown=0.0
		host.arts.ward=0.0
		host.arts.focus=0.0
		host.arts.created=0.0
		host.lock=0.0
		host.cast=0.0
		host.dodge=0.0
		host.hurt=0.0
	else:host.wild.hp=s.health
	profile=s.profile
	stats=s.stats
	training=s.training
	metal=s.metal
	active_build=s.build
	bag.clear()
	bag.merge(s.bag,true)
	stamina=s.stamina
	spirit=s.spirit
	stamina_delay=s.stamina_delay
	spirit_delay=s.spirit_delay
	exhausted=s.exhausted
	saved_at=s.saved_at
	saved_angle=s.saved_angle
	valid_point=s.valid_point
	clock_hour=s.clock
	if host.get("sky_clock")!=null:
		host.sky_clock.time=clock_hour
		host.sky_clock.delay=0.0
	timer=s.timer
	body.transform=s.transform
	body.velocity=s.velocity
	host.jumping.reset(body)
	if field:host.prairie.follow(body.position)
	var ui_state=host.lingli_ui._state
	ui_state.clear()
	ui_state.merge(s.ui,true)
	host.lingli_ui._build_modal._profile_id=profile
	host.lingli_ui._refresh_quick_slots()
	test_snapshot={}
	test_invulnerable=false
	test_spirit=false
	test_stamina=false
	test_unlock=false
	test_session=false
	Data.developer_save_block=false
	publish()
	return true

func discard_test_session_on_exit():
	# A scene closing with an active test must not serialize its state.
	if test_session:
		test_snapshot={}
		test_session=false
		test_invulnerable=false
		test_spirit=false
		test_stamina=false
		test_unlock=false
		Data.developer_save_block=false

func refill_test_resources() -> bool:
	if not test_session:return false
	if field:host.hp=100
	else:host.wild.hp=100
	stamina=100.0
	spirit=100.0
	exhausted=false
	stamina_delay=0.0
	spirit_delay=0.0
	publish()
	return true

func reset_test_cooldowns() -> bool:
	if not test_session:return false
	stamina_delay=0.0
	spirit_delay=0.0
	if field:
		host.conduct.reset(host)
		host.conduct.flame.heat=0.0
		host.conduct.flame.locked=false
		host.weave.cancel(host)
		for shot in host.weave.active:
			if shot.has("plume") and is_instance_valid(shot.plume):shot.plume.queue_free()
		host.weave.active.clear()
		host.fighter.cancel()
		host.recall()
		host.arts.cooldown=0.0
		host.weave.brace=0.0
		host.lock=0.0
		host.dodge=0.0
		host.cast=0.0
		host.hurt=0.0
		host.gesture=0.0
	else:
		host.wild.delay=0.0
		host.wild.safe=0.0
	return true

static func read_slot(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not parser.data is Dictionary: return {}
	var r: Dictionary = parser.data
	if r.get("version") != 1 or not r.get("field") is bool or not r.get("ground") is bool: return {}
	for k in ["hp","spirit","stamina","x","y","z","angle","sd","md"]:
		if typeof(r.get(k)) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(r[k])): return {}
	for k in ["hp","spirit","stamina"]:
		if r[k]<0 or r[k]>100: return {}
	if not r.get("profile") is String or not Data.PROFILES.has(r.profile): return {}
	var b = r.get("build")
	if not b is Dictionary or b.get("profileId")!=r.profile or not b.get("training") is Dictionary or not b.get("branches") is Dictionary: return {}
	if not b.branches.get("yuling") is Array or not b.get("secondarySystem") is String: return {}
	for item in Data.SYSTEMS:
		var v=b.training.get(item[0])
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or v<0 or v>24 or int(v)!=v:return {}
	if not Data.preview_build(r.profile,b,Data.initial_build(r.profile)).valid: return {}
	if typeof(r.get("clock",9.)) not in [TYPE_INT,TYPE_FLOAT] or r.get("clock",9.)<0 or r.get("clock",9.)>=24:return {}
	if r.has("bag") and not Bag.valid(r.bag):return {}
	return r

static func latest() -> Dictionary:
	for suffix in ["",".new",".bak"]:
		var slot := read_slot(FILE+suffix)
		if not slot.is_empty(): return slot
	return {}

func begin(scene, outside: bool):
	host=scene
	field=outside
	body=host.player if field else host.p
	enabled=true
	var state=host.lingli_ui._state
	var r=latest()
	var health=100
	if r.is_empty():
		health=restore(state)
		active_build=state.builds.get(profile,{}).duplicate(true)
		if not apply_build(profile,active_build):
			active_build=Data.initial_build(profile)
			apply_build(profile,active_build)
	else:
		clock_hour=r.get("clock",9.)
		bag=r.get("bag",Bag.fresh())
		active_build=r.build
		apply_build(r.profile,active_build)
		state.builds[profile]=active_build.duplicate(true)
		health=clampi(int(r.hp),1,100)
		spirit=r.spirit
		stamina=r.stamina
		stamina_delay=clampf(r.sd,0,.85)
		spirit_delay=clampf(r.md,0,.65)
		exhausted=stamina<1 or (stamina<20 and r.get("tired",false)==true)
		if r.field==field and r.ground and not (field and host.arena):
			var pos=Vector3(r.x,r.y,r.z)
			var safe=pos.is_finite() and pos.y> -5 and pos.y<600
			if field:
				safe=safe and abs(pos.x)<=2500 and pos.z>=-3298 and pos.z<=1702
				if safe: safe=abs(pos.y-host.prairie.surface(pos.x,-pos.z))<40
			else:
				safe=safe and abs(pos.x)<130 and abs(pos.z)<150 and pos.y<60
			if safe:
				body.position=pos+Vector3.UP*.04
				if field:host.yaw=r.angle
				else:body.rotation.y=r.angle
				saved_at=pos
				saved_angle=r.angle
				valid_point=true
	if field:host.hp=health
	else:host.wild.hp=health
	host.lingli_ui._build_modal._profile_id=profile
	host.lingli_ui._build_modal.build_saved.connect(equip)
	host.lingli_ui._atlas_panel.state_changed.connect(reconcile)
	publish()

func equip(pid,_rev):
	var b=host.lingli_ui._state.builds[pid]
	if apply_build(pid,b):
		active_build=b.duplicate(true)
		checkpoint()
		host.lingli_ui._build_modal._profile_id=profile
		if field:
			host.recall()
			host.arts.ward=0.0
			host.arts.focus=0.0
			host.arts.created=0.0
			host.inform(Data.PROFILES[profile].name+" · 已应用")

func cycle():
	var next=(Data.PROFILE_ORDER.find(profile)+1)%Data.PROFILE_ORDER.size()
	equip(Data.PROFILE_ORDER[next],0)

func health_now():
	return host.hp if field else host.wild.hp

func reconcile():
	var shown=int(host.lingli_ui._state.status.spirit)
	if shown<int(spirit):spirit=maxi(0,shown)
	publish()

func publish():
	var s=host.lingli_ui._state.status
	s.health=health_now()
	s.stamina=int(stamina)
	s.spirit=int(spirit)

func sync(dt):
	if not enabled:return
	apply_test_limits()
	publish()
	if body.is_on_floor() and body.position.y> -5:
		saved_at=body.position
		saved_angle=host.yaw if field else body.rotation.y
		valid_point=true
	timer+=dt
	if timer>=30:checkpoint()

func checkpoint() -> bool:
	if not enabled:return false
	if test_session:return true
	timer=0
	var row={"clock":clock_hour,"bag":bag,"version":1,"profile":profile,"build":active_build,"hp":clampi(health_now(),1,100),"stamina":stamina,"spirit":spirit,"sd":stamina_delay,"md":spirit_delay,"tired":exhausted,"ground":valid_point,"field":field,"x":saved_at.x,"y":saved_at.y,"z":saved_at.z,"angle":saved_angle}
	var tmp=FILE+".new"
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:
		push_error("角色存档写入失败")
		return false
	f.store_string(JSON.stringify(row,"",false,true))
	f.close()
	if read_slot(tmp).is_empty():
		push_error("角色存档校验失败")
		return false
	var dir=DirAccess.open("user://")
	if not read_slot(FILE).is_empty():
		if dir.rename(FILE,FILE+".bak")!=OK:
			push_error("角色备份失败")
			return false
	if dir.rename(tmp,FILE)!=OK:
		push_error("角色存档替换失败")
		return false
	return true

func wearing(i):
	return bag.has("trail") and i in bag.trail.wear

func evade() -> bool:
	if not wearing(3) or test_has_stamina():return super.evade()
	if stamina<17 or exhausted:return false
	stamina-=17
	stamina_delay=.85
	exhausted=stamina<1
	return true

func tick(dt:float,sprint:bool)->bool:
	var before=stamina
	var fast=super.tick(dt,sprint)
	if fast and wearing(2) and not test_has_stamina():
		stamina=maxf(0,before-12*dt)
		exhausted=stamina<=0
	if wearing(4) and spirit_delay<=0:spirit=minf(100,spirit+3*dt)
	return fast
