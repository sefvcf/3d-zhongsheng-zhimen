extends RefCounted
var selected=-1
var guarding=false
var units=[]
var shape=SphereShape3D.new()
var q=PhysicsShapeQueryParameters3D.new()
func _init():
	# Jian bounds centered on local Z=-.56, max corner radius 1.11.
	shape.radius=1.13
	q.shape=shape
	q.collision_mask=1

func sweep(g,a,b):
	q.exclude=[g.player.get_rid()]
	q.transform=Transform3D(Basis.IDENTITY,a)
	q.motion=b-a
	if q.motion.length_squared()<.000001:return b
	var f=g.get_world_3d().direct_space_state.cast_motion(q)[0]
	return b if f>=1. else a.move_toward(b,maxf(0.,a.distance_to(b)*f-.015))

func free_at(g,a):
	q.exclude=[g.player.get_rid()]
	q.transform=Transform3D(Basis.IDENTITY,a)
	q.motion=Vector3.ZERO
	return g.get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()

# A vertical Jian fits through narrower openings than its turning sphere.
var upright=CylinderShape3D.new()
var breadcrumbs=[]
func record(p):
	p+=Vector3.UP*1.18
	if breadcrumbs.is_empty() or breadcrumbs.back().distance_to(p)>.33:
		breadcrumbs.append(p)
		if breadcrumbs.size()>96:breadcrumbs.pop_front()

func corridor(g,s,a,dest,step):
	upright.radius=.27
	upright.height=2.20
	q.shape=upright
	var result=follow(g,s,a,dest,step)
	q.shape=shape
	return result

func follow(g,s,a,dest,step):
	if not free_at(g,a):return false
	var target=a
	if sweep(g,a,dest)==dest and free_at(g,dest):
		target=dest
	else:
		var p=g.player.position+Vector3.UP*1.18
		if sweep(g,a,p)==p and free_at(g,p):
			target=p
		else:
			# Skip straight sections. Re-check every leg against new obstacles.
			var best=INF
			for i in range(breadcrumbs.size()-1,-1,-1):
				var mark=breadcrumbs[i]
				var d=a.distance_to(mark)
				if d<.08:break
				if d>best+.6 or d>18.:continue
				best=minf(best,d)
				if sweep(g,a,mark)==mark and free_at(g,mark):
					if i==0 or mark.distance_to(p)>=a.distance_to(p)+1.5:break
					target=mark
					break
	if target==a:return false
	s.obj.position=a.move_toward(target,step)
	s.vertical=true
	s.erase("via")
	return true



func move(g,s,dest,step,back):
	var a=s.obj.position
	if not s.get("placed",false):
		s.trail.clear()
		var spawn=g.player.position+Vector3.UP*1.55
		if not free_at(g,spawn):return
		a=spawn
		s.placed=true
	dest.y=maxf(dest.y,g.prairie.surface(dest.x,-dest.z)+1.21)
	s.obstructed=false
	if not free_at(g,a):
		if s.get("vertical",false):
			if corridor(g,s,a,dest if back else g.player.position+Vector3.UP*1.18,step):return
			q.shape=upright
			s.obstructed=not free_at(g,a)
			q.shape=shape
		else:s.obstructed=true
		s.trail.clear()
		return
	s.vertical=false
	var b=sweep(g,a,dest)
	if back and b!=dest and corridor(g,s,a,dest,step):return
	if back and b!=dest:
		var via=s.get("via",a)
		if a.distance_to(via)<.08 or sweep(g,a,via)!=via:
			via=a
			if g.time>=s.get("retry",0.):
				s.retry=g.time+.23
				var side=(dest-a).cross(Vector3.UP).normalized()
				for r in [1.6,3.,5.,8.,12.]:
					for axis in [side,-side,Vector3.UP]:
						var p=a.lerp(dest,.5)+axis*r
						if sweep(g,a,p)==p and free_at(g,p) and sweep(g,p,dest)==dest:
							via=p
							break
					if via!=a:break
				s.via=via
		if via!=a:b=via
	else:s.erase("via")
	s.obj.position=a.move_toward(b,step)
	if not back and b!=dest and s.mode==2 and s.obj.position.distance_to(b)<.03:s.mode=3

func start(g,c):
	units.clear()
	selected=-1
	guarding=false
	for s in g.swords.slice(0,g.blade_count):
		s.mode=4
		s.trail.clear()
		units.append({"order":"orbit","anchor":c.center,"ready":false,"strike":false,"trail":s.trail,"cool":0.})

func chosen(i):
	return selected<0 or selected==i

func key(g,k):
	if k>=KEY_0 and k<=KEY_5:
		if k-KEY_0<=units.size():selected=k-KEY_0-1
		else:g.inform("当前可控 "+str(units.size())+" 把剑")
		return true
	if not k in [KEY_F,KEY_G,KEY_R]:return false
	if k==KEY_R:g.conduct.focus=false
	for i in units.size():
		if chosen(i):
			var u=units[i]
			u.order={KEY_F:"hold",KEY_G:"orbit",KEY_R:"home"}[k]
			u.anchor=g.swords[i].obj.position if g.swords[i].get("placed",false) else g.gate_point(i)
	return true

func update(g,c,dt):
	var side=c.forward.cross(Vector3.UP)
	for i in units.size():
		var s=g.swords[i]
		var u=units[i]
		var a=c.elapsed*3.+TAU*i/units.size()
		var k=i-(units.size()-1)*.5
		var block=guarding and chosen(i)
		if chosen(i) and not block:
			if c.focus:u.order="attack"
			elif u.order=="attack":u.order="orbit"
			if u.order=="orbit":u.anchor=c.center
		elif u.order=="attack":u.order="hold";u.anchor=s.obj.position
		if u.order=="hold" and u.anchor.distance_to(c.origin)>c.reach+3.:u.order="home"
		if u.order=="home" and not block and not s.get("placed",false):
			u.ready=false
			u.strike=false
			continue
		var goal=u.anchor
		var dir=c.forward
		var back=false
		if block:
			goal=c.origin+c.forward*1.42+Vector3.UP*.32
			if selected<0:goal+=side*k*.48
			dir=(side*(1 if i%2==0 else -1)+Vector3.UP*1.5).normalized()
			back=true
		elif u.order=="home":
			goal=g.gate_point(i)
			dir=Vector3(.01,1,0).normalized()
			back=true
		elif u.order=="orbit":
			goal+=Vector3(1.55*cos(a),.53+.49*sin(a*2.),1.55*sin(a))
			dir=Vector3(-sin(a),.63*cos(a*2.),cos(a))
		elif u.order=="attack":
			goal=c.center+side*k*.16+c.forward*.48*sin(c.elapsed*16.)
		if not s.get("placed",false):
			u.ready=false
			u.strike=false
			if (u.order=="home" and not block) or not g.manifest(s,i):continue
		move(g,s,goal,dt*(49. if back or u.order=="attack" else 32.),back)
		var o=s.obj
		s.return_age=s.get("return_age",0.)+dt if not block and u.order=="home" else 0.
		if not block and u.order=="home" and (o.position.distance_to(goal)<.09 or s.return_age>1.65):
			g.store_sword(s)
			u.ready=false
			u.strike=false
			continue
		if block or u.order!="hold":o.look_at(o.position+dir,Vector3.RIGHT if absf(dir.y)>.97 else Vector3.UP)
		u.ready=block and not s.get("vertical",false) and not s.get("obstructed",false) and s.get("placed",false) and o.position.distance_to(goal)<.24
		u.strike=not s.get("vertical",false) and not s.get("obstructed",false) and not block and u.order in ["attack","orbit"] and s.get("placed",false)
		if not s.get("placed",false):s.trail.clear()
		s.trail.push_front(o.position)
		if s.trail.size()>10:s.trail.pop_back()

func intercept(g,c,dir,source,damage):
	if not guarding or -dir.normalized().dot(c.forward)<.65:return false
	var cost=18. if damage>=20 else 10.
	if g.vitals.stamina<cost:return false
	var delta=source-c.origin
	delta.y=0.
	if delta.normalized().dot(c.forward)<.65:return false
	for i in units.size():
		var u=units[i]
		if not chosen(i) or not u.ready or u.cool>g.time:continue
		var p=g.swords[i].obj.position
		if not g.clear_line(c.origin,p) or not g.clear_line(p,source):continue
		if Geometry3D.get_closest_point_to_segment(p,c.origin,source).distance_to(p)>1.12:continue
		g.vitals.stamina-=cost
		g.vitals.stamina_delay=.75
		u.cool=g.time+.4
		g.spark(p,Color("fff395"))
		g.inform("御剑格挡")
		return true
	return false

