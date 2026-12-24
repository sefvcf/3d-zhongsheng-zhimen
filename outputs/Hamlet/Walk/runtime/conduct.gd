extends RefCounted
# Tap casts the existing technique. Holding continuously controls one material.
const DELAY=.18
const TIPS={"metal":"数字选剑 F停 G绕 R收 左攻右挡","wood":"引藤缠敌 · 左键向落点牵引","water":"控流推敌 · 左键凝冰定身","fire":"中键束流/扇焰 · 左键聚火","earth":"搬岩 · 中键筑障 · 左键抛出"}
const DRAIN={"metal":6.,"wood":5.,"water":6.,"fire":9.,"earth":5.}
var flame=preload("res://runtime/flame.gd").new()
var cover=preload("res://runtime/earth_cover.gd").new()
var nature=preload("res://runtime/river_root.gd").new()
var id=""
var button=0
var elapsed=0.
var live=false
var focus=false
var distance=6.
var reach=12.
var center=Vector3.ZERO
var origin=Vector3.ZERO
var forward=Vector3.FORWARD
var visual
var lockouts={}
var caught={}
var projectile={}
var consumed_mouse=false
var level=0
var rack=preload("res://runtime/blade_path.gd").new()
var rock_shape=SphereShape3D.new()

func begin(g,element,code):
	if id!="" or g.weave.kind!="":return
	if not TIPS.has(element) or (element=="metal" and g.swords.any(func(s):return s.mode in [1,2])):
		g.weave.press(g,element,code)
		return
	if g.cast>0 or g.dodge>0 or g.hurt>0 or g.weave.brace>0:return
	level=g.arts.rank(g.vitals,element)
	if level<=0:
		g.inform("当前修行未开放该属性")
		return
	if g.arts.cooldown>0 and element!="metal":
		g.inform("调息中")
		return
	if element=="fire" and flame.locked:
		g.inform("余热未散")
		return
	id=element
	button=code
	elapsed=0.
	focus=false
	reach=9.+level*3.
	distance=minf(6.,reach)
	if g.weave.reachable(g,g.aim):distance=clampf(g.player.position.distance_to(g.aim.node.position),2.,reach)

func end(g,code):
	if id=="" or code!=button:return
	var tap=not live and g.hurt<=0 and g.dodge<=0 and g.hp>0
	var element=id
	stop(g)
	if tap:
		g.weave.press(g,element,code)
		g.weave.release(code)

func stop(g):
	if id=="fire":
		flame.paths.clear()
		flame.axis=Vector3.ZERO
	if nature.engaged:nature.finish(g)
	if live:
		if id=="metal":g.recall()
		if is_instance_valid(visual):visual.queue_free()
		g.gesture=0.
		g.arts.cooldown=maxf(g.arts.cooldown,.32)
	live=false
	id=""
	focus=false
	lockouts.clear()
	caught={}

func reset(g):
	flame.sample=0.
	cover.clear()
	nature.clear_ice()
	stop(g)
	if not projectile.is_empty():projectile.node.queue_free()
	projectile={}
	consumed_mouse=false

func mouse(g,event):
	if event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
		focus=false
		consumed_mouse=false
		return false
	if id=="":return false
	if event.button_index==MOUSE_BUTTON_RIGHT:
		if id=="metal":rack.guarding=event.pressed
		else:stop(g)
		return true
	if not event.pressed:return false
	if event.button_index==MOUSE_BUTTON_MIDDLE and live:
		if id=="metal":rack.selected=(rack.selected+2)%(rack.units.size()+1)-1
		elif id=="fire":flame.toggle(g)
		elif id=="earth":cover.plant(g,self)
		else:nature.cycle(g,self)
		return true
	if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		distance=clampf(distance+(1. if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1.),2.,reach)
		return true
	if event.button_index==MOUSE_BUTTON_LEFT:
		consumed_mouse=true
		focus=true
		return true
	return false

func clip(g,a,b):
	if a.distance_squared_to(b)<.00001:return a
	var ray=PhysicsRayQueryParameters3D.create(a,b,1,[g.player.get_rid()])
	var wall=g.get_world_3d().direct_space_state.intersect_ray(ray)
	if wall.is_empty():return b
	return a.move_toward(b,maxf(0.,a.distance_to(wall.position)-.22))

func rock_clip(g,a,b):
	if a.distance_squared_to(b)<.00001:return a
	var query=PhysicsShapeQueryParameters3D.new()
	rock_shape.radius=.92
	query.shape=rock_shape
	query.transform=Transform3D(Basis.IDENTITY,a)
	query.collision_mask=1
	query.exclude=[g.player.get_rid()]
	query.motion=b-a
	var sweep=g.get_world_3d().direct_space_state.cast_motion(query)
	return a.lerp(b,sweep[0])

func tick(g,dt,modal):
	flame.climate(g,self,dt)
	cover.tick(g,dt)
	nature.maintain(g,dt)
	if not projectile.is_empty():flight(g,dt)
	if id=="":return
	if modal or g.hurt>0 or g.dodge>0 or g.hp<=0 or g.arts.rank(g.vitals,id)!=level:
		stop(g)
		return
	elapsed+=dt
	if elapsed<DELAY:return
	origin=g.player.position+Vector3.UP*1.17
	forward=-Basis(Vector3.UP,g.yaw).z
	if not live:
		if (g.vitals.spirit<6. and not g.vitals.test_has_spirit()) or (id=="earth" and not projectile.is_empty()):
			g.inform("灵力不足或岩石仍在飞行")
			stop(g)
			return
		if not g.vitals.test_has_spirit():g.vitals.spirit-=5.
		else:g.vitals.apply_test_limits()
		live=true
		center=origin
		g.arts.last_spell=id
		g.inform(TIPS[id]+" · 滚轮调距")
		visual=preload("res://runtime/conduct_view.gd").new()
		g.add_child(visual)
		visual.setup(id)
		if id in ["wood","water"]:nature.start(g,self)
		if id=="metal":
			rack.start(g,self)
	var cost=DRAIN[id]*(1.5 if focus else 1.)*dt
	if not g.vitals.test_has_spirit():
		g.vitals.spirit_delay=.65
		if g.vitals.spirit<=cost:
			g.vitals.spirit=0.
			stop(g)
			g.inform("灵力耗尽")
			return
		g.vitals.spirit-=cost
	else:g.vitals.apply_test_limits()
	g.gesture=.27+.045*sin(elapsed*5.)
	var goal=origin+forward*distance
	if id in ["metal","fire","earth"]:
		goal.y+=clampf((.19-g.pitch)*distance,-.6,4.)
	else:
		goal.y=g.prairie.surface(goal.x,-goal.z)+.83
	if id=="water" and nature.engaged:
		var h=nature.surface_at(g.prairie,goal)
		if is_finite(h):goal.y=h+.54
		if not focus:goal.y+=clampf((.19-g.pitch)*distance,-.38,4.)
	if id=="fire" and focus:goal+=forward*minf(4.,reach-distance)
	if id=="fire":
		if not flame.cast(g,self,goal,dt):return
	else:goal=clip(g,origin,goal)
	var speed=11. if id=="earth" else (18. if id=="wood" else 32.)
	var toward=center.move_toward(goal,speed*dt)
	if id=="earth":
		toward.y=maxf(toward.y,g.prairie.surface(toward.x,-toward.z)+1.)
		center=rock_clip(g,origin,rock_clip(g,center,toward))
		# A held boulder meets the front of a body instead of occupying its torso.
		for enemy in g.pack:
			if enemy.hp<=0:continue
			var body=enemy.node.position+Vector3.UP
			if center.distance_to(body)<1.45:
				var from_body=center-body
				if from_body.is_zero_approx():from_body=-forward
				var contact=body+from_body.normalized()*1.45
				if contact.distance_to(origin)<center.distance_to(origin):center=rock_clip(g,origin,contact)
	elif id!="fire":center=clip(g,origin,clip(g,center,toward))
	if id=="earth" and focus and center.distance_to(origin)>=1.:
		visual.paint(self)
		launch(g)
		return
	if id=="metal":rack.update(g,self,dt)
	if nature.engaged:
		visual.visible=false
		nature.flow(g,self,dt)
		if not live:return
	else:
		visual.visible=true
		visual.paint(self)
	for e in g.pack:
		if e.hp<=0:continue
		affect(g,e,dt)

func affect(g,e,dt):
	var pos=e.node.position+Vector3.UP
	var gap=pos.distance_to(center)
	var point=center
	if id=="metal":
		gap=INF
		for i in rack.units.size():
			if not rack.units[i].strike:continue
			var blade=g.swords[i]
			var d=blade.obj.position.distance_to(pos)
			if d<gap:
				gap=d
				point=blade.obj.position
	elif nature.engaged:
		point=nature.closest(pos)
		if not point.is_finite():return
		gap=point.distance_to(pos)
	elif id=="fire":
		point=flame.contact(origin,pos)
		if not point.is_finite():return
		gap=point.distance_to(pos)
	elif id=="water":
		point=Geometry3D.get_closest_point_to_segment(pos,origin,center) if origin.distance_squared_to(center)>.00001 else center
		gap=point.distance_to(pos)
	var radius={"metal":1.15,"wood":1.8,"water":1.1,"fire":flame.width,"earth":1.64}[id]
	if nature.engaged:
		if id=="water":radius=[.95,1.84,1.47][nature.shape]
		elif pos.distance_to(nature.path[-1])>1.5:radius=.77
	if id=="wood" and not caught.is_empty():
		if caught.hp<=0 or not is_instance_valid(caught.node) or not g.pack.has(caught):
			caught={}
		elif caught==e and gap>(6. if focus else radius):
			caught={}
	var pulling=id=="wood" and focus and caught==e
	if gap>radius and not pulling:return
	if not g.clear_line(origin,pos) or not g.clear_line(point,pos):
		if id=="wood" and caught==e:caught={}
		return
	var ready=lockouts.get(e.node,0.)<=elapsed
	var power=.33
	match id:
		"wood":
			if caught.is_empty() or caught.hp<=0:caught=e
			if gap>6.:
				caught={}
				return
			e.root_time=.52
			e.phase=0
			if focus and caught==e:
				var pull=(nature.path[-1] if nature.engaged else center)-pos
				pull.y=0
				if pull.length()>.38:g.weave.displace(g,e,pull.normalized(),dt*5.)
			power=.16
		"water":
			e.burn=0
			e.slow_time=2.5
			if focus:
				e.root_time=.4
				e.phase=0
			else:
				var dir=forward
				if nature.engaged:
					if nature.shape==2:dir=(pos-nature.path[-1]).normalized()
					elif not nature.tangent.is_zero_approx():dir=nature.tangent
				dir.y=0.
				g.weave.displace(g,e,dir.normalized(),dt*4.5)
			power=.21
		"fire":
			e.burn=2+level
			if e.get("ember",0.)<=0:e.ember=.5
			power=.56 if focus else (.24 if flame.fan else .33)
		"earth":
			e.phase=0
			e.cd=.45
			e.root_time=.2
			g.weave.displace(g,e,forward,dt*5.)
			return
		"metal":power=.58 if focus else .4
	if ready:
		lockouts[e.node]=elapsed+.42
		g.hit_target(e,maxi(1,roundi(g.vitals.stats.attack*power)))
		if id=="metal":g.spark(pos,Color("ffd580"))

func launch(g):
	if center.distance_to(origin)<.9:
		stop(g)
		return
	projectile={"node":visual,"pos":center,"velocity":(center-origin).normalized()*22.+Vector3.UP*3.,"life":1.5,"attack":g.vitals.stats.attack}
	visual=null
	stop(g)

func flight(g,dt):
	var s=projectile
	s.velocity.y-=15.*dt
	s.life-=dt
	var end=s.pos+s.velocity*dt
	var p=rock_clip(g,s.pos,end)
	var hit=p.distance_squared_to(end)>.0001 or s.life<=0
	for e in g.pack:
		if e.hp<=0:continue
		var body=e.node.position+Vector3.UP
		if Geometry3D.get_closest_point_to_segment(body,s.pos,p).distance_to(body)<1.52 and g.clear_line(s.pos,body):
			e.phase=0
			e.root_time=.65
			g.hit_target(e,roundi(s.attack*1.1))
			hit=true
			break
	s.pos=p
	s.node.position=p
	s.node.rotate_x(dt*4.)
	if hit:
		g.spark(p,Color("dbb97c"))
		var burst=preload("res://runtime/bloom.gd").new()
		burst.quake_length=1.84
		burst.spawn(g,"earth",p-Vector3.UP,.79)
		g.flash=.18
		s.node.queue_free()
		projectile={}
