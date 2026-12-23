extends RefCounted
const Data=preload("res://ui/lingli_data.gd")
const KEYS={"metal":"jin","wood":"mu","water":"shui","fire":"huo","earth":"tu"}
const SYSTEM={"spirit":"yuling","space":"kongjian","life":"shengling","mind":"xinling","guard":"suoyu","creation":"zaowu"}
const TINT={"wood":"98ec85","water":"73dfff","earth":"f2c97e","fire":"ff8156","space":"b2a6ff","mind":"edbdda","life":"88ffbf","guard":"ffdf8f","creation":"f1bf91","spirit":"a3e3dd"}
var cooldown=0.
var last_spell=""
var ward=0.
var focus=0.
var created=0.

func update(dt):
	cooldown=maxf(0,cooldown-dt)
	ward=maxf(0,ward-dt)
	focus=maxf(0,focus-dt)
	created=maxf(0,created-dt)

func rank(v,id):
	var key=SYSTEM.get(id,"yuling")
	if not KEYS.has(id) and not SYSTEM.has(id):return 0
	if v.test_all_abilities():return 4
	var profile=Data.PROFILES.get(v.profile,{})
	if not key in profile.get("allowedSystems",[]):return 0
	if KEYS.has(id) and not KEYS[id] in profile.allowedElements:return 0
	if KEYS.has(id) and not KEYS[id] in v.active_build.branches.yuling:return 0
	if id=="space" and (not "kongjian" in Data.PROFILES[v.profile].allowedSystems or not "transfer" in v.active_build.branches.get("kongjian",[])):return 0
	if id in ["creation","guard"] and v.training.get("yuling",0)<4:return 0
	var n=int(v.training.get(key,0))
	return int(n>=4)+int(n>=10)+int(n>=18)+int(n>=24)

func blades(v):
	var level=rank(v,"metal")
	return 0 if level==0 else mini(5,2+level)

func use(g,id):
	var v=g.vitals
	var n=rank(v,id)
	if n==0:
		g.inform("未修习此能力 · K 查看修行")
		return
	if id=="metal":
		g.volley()
		return
	if cooldown>0 or g.dodge>0 or g.hurt>.23:return
	var cost=18 if id in ["space","life"] else 12
	if v.spirit<cost and not v.test_has_spirit():
		g.inform("灵力不足")
		return
	var at=g.player.position
	var color=Color(TINT[id])
	if id=="space":
		var dir=g.axes()
		if dir.is_zero_approx():dir=-Basis(Vector3.UP,g.yaw).z
		var hit=KinematicCollision3D.new()
		var delta=dir*(3.+n*1.5)
		if g.player.test_move(g.player.global_transform,delta,hit):
			delta=dir*maxf(0,hit.get_travel().dot(dir)-.2)
		var end=at+delta
		var query=PhysicsRayQueryParameters3D.create(end+Vector3.UP*.6,end-Vector3.UP*1.2,1,[g.player.get_rid()])
		var floor_hit=g.get_world_3d().direct_space_state.intersect_ray(query)
		if delta.length()<.65 or floor_hit.is_empty() or floor_hit.normal.y<.72 or floor_hit.position.y>at.y+.06:
			g.inform("前方没有安全落点")
			return
		g.player.position=end
		g.stroke(at+Vector3.UP,end+Vector3.UP,.13,color,.25)
	elif id=="life":
		if g.hp>=100:
			g.inform("气血已满")
			return
		g.hp=mini(100,g.hp+8+n*5)
	elif id=="mind":focus=3+n
	elif id=="creation":created=3+n
	elif id=="guard":
		ward=1.5+n*.6
		preload("res://runtime/bloom.gd").new().spawn(g.player,id,Vector3.ZERO,ward)
	elif id=="earth":
		preload("res://runtime/bloom.gd").new().spawn(g,id,at,.95)
		for foe in g.pack:
			if foe.hp<=0 or foe.node.position.distance_to(at)>4+n or not g.clear_line(at+Vector3.UP,foe.node.position+Vector3.UP):continue
			foe.phase=0
			foe.cd=1.3
			foe.root_time=.6
			foe.node.position.y=foe.home.y
			g.hit_target(foe,roundi(v.stats.attack*.68))

	elif id=="spirit":
		if v.stamina>=100:return
		v.stamina=minf(100,v.stamina+15+6*n)
		v.exhausted=false
	else:
		var e=g.aim
		if not e or e.hp<=0 or e.node.position.distance_to(at)>28:
			g.inform("需要附近的目标")
			return
		var point=e.node.position+Vector3.UP
		if not g.clear_line(at+Vector3.UP,point):
			g.inform("前方有遮挡")
			return
		var fx=preload("res://runtime/bloom.gd").new()
		var origin=e.node.position
		if id=="wood":
			e.root_time=1.+n*.35
			e.phase=0
			e.cd=e.root_time+.4
			fx.spawn(g,id,origin,e.root_time)
			g.hit_target(e,roundi(v.stats.attack*.8))
		else:
			fx.spawn(g,id,origin,1.25 if id=="water" else .9)
			for foe in g.pack:
				if foe.hp<=0 or origin.distance_to(foe.node.position)>(5. if id=="water" else 3.2):continue
				if foe!=e and not g.clear_line(point,foe.node.position+Vector3.UP):continue
				if id=="water":
					foe.slow_time=2.+n
					foe.burn=0
					g.hit_target(foe,roundi(v.stats.attack*.7))
				else:
					foe.burn=2+n
					foe.ember=.5
					g.hit_target(foe,roundi(v.stats.attack*1.25))
	last_spell=id
	g.gesture=.52
	if not v.test_has_spirit():
		v.spirit-=cost
		v.spirit_delay=.65
	else:v.apply_test_limits()
	cooldown=1.3
	if not id in ["wood","water","fire","earth","guard"]:
		preload("res://runtime/bloom.gd").new().spawn(g,id,g.player.position,.98)
		if id=="space":preload("res://runtime/bloom.gd").new().spawn(g,id,at,.65)
	g.inform(Data.RUNE_DATA[id].name+"  ·  灵力 −"+str(cost))


