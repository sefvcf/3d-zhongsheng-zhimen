extends RefCounted
const Bloom=preload("res://runtime/bloom.gd")
const PREP={"fire":.21,"water":.16,"wood":.24,"earth":.31}
const HINT={"fire":"按住蓄火 · 松开沿准星方向发射","water":"移动决定潮心 · 波峰推开近敌","wood":"锁定缠根 · 按住牵引，松开定身","earth":"朝移动方向震地 · 打断冲锋"}
var kind=""
var key=0
var held=false
var age=0.
var target
var start=Vector3.ZERO
var active=[]
var tether={}
var brace=0.

func cancel(g):
	if kind!="":g.gesture=0.
	kind=""
	held=false
	target=null
	tether={}

func press(g,id,button):
	if id=="metal" and g.swords.any(func(s):return s.mode in [1,2]):
		g.recall()
		return
	if kind!="" or brace>0 or g.cast>0 or g.dodge>0 or g.hurt>0:return
	if not PREP.has(id):
		g.arts.use(g,id)
		return
	if g.arts.rank(g.vitals,id)==0:
		g.inform("当前修行未开放该属性")
		return
	if g.arts.cooldown>0 or (g.vitals.spirit<12 and not g.vitals.test_has_spirit()):
		g.inform("灵力不足" if g.vitals.spirit<12 else "调息中")
		return
	if id=="wood" and not reachable(g,g.aim):
		g.inform("木缚需要视线内的目标")
		return
	kind=id
	target=g.aim
	key=button
	start=g.player.position
	age=0.
	held=true
	g.arts.last_spell=id
	g.gesture=.52
	g.inform(HINT[id])

func release(button):
	if button==key:held=false

func reachable(g,e):
	return e!=null and e.hp>0 and is_instance_valid(e.node) and g.player.position.distance_to(e.node.position)<=28. and g.clear_line(g.player.position+Vector3.UP,e.node.position+Vector3.UP)

func displace(g,e,dir,amount):
	var p=e.node.position
	var q=p+dir*amount*(.22 if e.boss else 1.)
	q.y=g.prairie.surface(q.x,-q.z)
	if absf(q.y-p.y)<.55 and g.clear_line(p+Vector3.UP*.64,q+Vector3.UP*.64):e.node.position=q

func tick(g,dt,modal):
	brace=maxf(0.,brace-dt)
	if modal or g.hurt>0 or g.dodge>0 or g.hp<=0 or (kind!="" and start.distance_to(g.player.position)>8.):cancel(g)
	if kind!="":
		age+=dt
		if kind=="fire" and held and age<1.12:
			g.gesture=maxf(.32,g.gesture)
			if int(age*12)!=int((age-dt)*12):
				var hand=g.player.position+Basis(Vector3.UP,g.yaw)*Vector3(.45,1.3,-.54)
				g.ring(hand,.12+.36*age,Color("ff9c37"),.16)
		elif age>=PREP[kind]:commit(g)
	if not tether.is_empty():
		var e=tether.enemy
		if not is_instance_valid(tether.fx) or not held or not reachable(g,e) or e.root_time<=0:tether={}
		else:
			var delta=g.player.position-e.node.position
			delta.y=0
			if delta.length()>3.:displace(g,e,delta.normalized(),dt*3.6)
			tether.fx.position=e.node.position
			if Engine.get_physics_frames()%3==0:g.stroke(g.player.position+Vector3.UP,e.node.position+Vector3.UP,.032,Color("8ad667"),.08)
	for shot in active.duplicate():
		if advance(g,shot,dt):active.erase(shot)

func commit(g):
	var id=kind
	var n=g.arts.rank(g.vitals,id)
	if n==0 or (g.vitals.spirit<12 and not g.vitals.test_has_spirit()) or g.arts.cooldown>0 or (id=="wood" and not reachable(g,target)):
		cancel(g)
		return
	kind=""
	if not g.vitals.test_has_spirit():
		g.vitals.spirit-=12
		g.vitals.spirit_delay=.65
	else:g.vitals.apply_test_limits()
	g.arts.cooldown=1.3
	brace=.18
	g.gesture=.27
	var dir=-Basis(Vector3.UP,g.yaw).z
	var p=g.player.position
	var power=g.vitals.stats.attack
	if id=="wood":
		target.phase=0
		target.root_time=1.+n*.35
		target.cd=target.root_time+.4
		var fx=Bloom.new()
		fx.spawn(g,id,target.node.position,target.root_time)
		tether={"enemy":target,"fx":fx}
		g.hit_target(target,roundi(power*.8))
		return
	if id=="earth" and not g.axes().is_zero_approx():dir=g.axes()
	if id=="fire" and reachable(g,g.aim):
		var to=g.aim.node.position-p
		if dir.dot(to.normalized())>.83:dir=to.normalized()
	var charge=clampf((age-.21)/.91,0.,1.)
	var data={"kind":id,"pos":p,"dir":dir,"n":n,"power":power,"radius":1.45+1.75*charge,"dist":0.,"hits":[]}
	if id=="fire":
		data.pos+=Vector3.UP*1.1
		data.plume=preload("res://runtime/plume.gd").new()
		g.add_child(data.plume)
		data.plume.setup()
	if id=="water":Bloom.new().spawn(g,id,p,1.25)
	if id=="earth":
		var quake=Bloom.new()
		quake.quake_sector=true
		quake.quake_length=4.+n
		quake.rotation.y=atan2(-dir.x,-dir.z)
		quake.spawn(g,id,p,1.12)
		g.gesture=.43
		g.flash=.17
	active.append(data)

func advance(g,s,dt):
	if s.kind=="fire":
		var next=s.pos+s.dir*dt*27.
		var ray=PhysicsRayQueryParameters3D.create(s.pos,next,1,[g.player.get_rid()])
		var wall=g.get_world_3d().direct_space_state.intersect_ray(ray)
		if not wall.is_empty():next=wall.position-s.dir*.035
		var stop=not wall.is_empty()
		for e in g.pack:
			if e.hp<=0:continue
			var center=e.node.position+Vector3.UP
			var near=Geometry3D.get_closest_point_to_segment(center,s.pos,next)
			if near.distance_to(center)<(.97 if e.boss else .7):
				next=near
				stop=true
		s.plume.begin(s.dist*.05)
		s.plume.lamp.position=next
		for i in 11:
			var u=i*.09
			var p=next-s.dir*u*minf(2.,s.dist)+Vector3.UP*(.18*u+.14*sin(i+s.dist))
			s.plume.puff(p,.44-.24*u,.51-.23*u,i,1.-u,s.dir*.24,1.-u)
		s.plume.geo.surface_end()
		s.pos=next
		s.dist+=dt*27.
		if not stop and s.dist<28.:return false
		s.plume.queue_free()
		var fx=Bloom.new()
		fx.spawn(g,"fire",next-Vector3.UP*.96,.9)
		fx.scale=Vector3.ONE*s.radius/3.2
		for e in g.pack:
			var center=e.node.position+Vector3.UP
			if e.hp>0 and center.distance_to(next)<=s.radius and g.clear_line(next,center):
				e.burn=2+s.n
				e.ember=.5
				g.hit_target(e,roundi(s.power*1.25))
		return true
	var water=s.kind=="water"
	var reach=5. if water else 4.+s.n
	s.dist+=dt*(7. if water else 16.)
	var front=.14+4.86*(1.-pow(1.-minf(s.dist/6.65,1.),2.)) if water else s.dist
	for e in g.pack:
		if e.hp<=0 or e.node in s.hits:continue
		var delta=e.node.position-s.pos
		if delta.length()>reach or delta.length()>front+.18:continue
		delta.y=0
		if not water and delta.length()>1.3 and delta.normalized().dot(s.dir)<.58:continue
		if not g.clear_line(s.pos+Vector3.UP,e.node.position+Vector3.UP):continue
		s.hits.append(e.node)
		if water:
			e.slow_time=2.+s.n
			e.burn=0
			displace(g,e,delta.normalized(),.84)
		else:
			e.phase=0
			e.cd=1.3
			e.root_time=.6
			g.spark(e.node.position+Vector3.UP*.35,Color("f7b763"))
		g.hit_target(e,roundi(s.power*(.7 if water else .68)))
	return s.dist>=(6.65 if water else reach)

