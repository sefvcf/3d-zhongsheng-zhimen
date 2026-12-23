extends RefCounted
const DURATION=.38
const DISTANCE=DURATION*(5.+40./PI)

static func direction(input:Vector3,momentum:Vector3,yaw:float)->Vector3:
	if input.length_squared()>.01:return input.normalized()
	if momentum.length_squared()>2.25:return momentum.normalized()
	return Basis(Vector3.UP,yaw)*Vector3.BACK

# Integrate the velocity curve over this physics tick, including the last partial tick.
static func travel(remaining:float)->float:
	var t=clampf(1.-remaining/DURATION,0.,1.)
	return DISTANCE*(t-sin(TAU*t)/TAU)

static func speed(remaining:float,dt:float)->float:
	return (travel(remaining)-travel(remaining+dt))/dt if dt>0 else 0.

static func accelerate(v:Vector3,target:Vector3,dt:float)->Vector3:
	if target.is_zero_approx():return v.move_toward(Vector3.ZERO,dt*78.)
	var axis=target.normalized()
	var along=v.dot(axis)
	var lateral=v-axis*along
	return lateral.move_toward(Vector3.ZERO,dt*85.)+axis*move_toward(along,target.length(),dt*(104. if along<0. else 61.))

# Pitch and roll in character space. A blow from the left pushes the torso to the right.
static func lean(direction_world:Vector3,yaw:float)->Vector2:
	var d=Basis(Vector3.UP,-yaw)*direction_world
	return Vector2(d.z,-d.x)

static func cast_pose(kind:String,side:int,progress:float,hold=false,age=0.,focus=false,guarding=false)->Vector2:
	var u=clampf(progress,0.,1.)
	var delay=.025 if side>0 else .115
	var arc=smoothstep(delay,.33+delay,u)*(1.-smoothstep(.48+delay,.99,u))
	var lead=side>0
	var beat=sin(age*5.+side*.77)
	var lift=smoothstep(delay,.24+delay,age) if hold else arc
	var reach=1. if hold else smoothstep(.12,.48,u)
	var pose=Vector2(1.42,.42*side)
	match kind:
		"fire":pose=Vector2((1.63 if lead or focus else .76)+beat*.086,side*(.14 if focus else .65-.41*reach))
		"wood":pose=Vector2(.67+reach*.97+beat*.25,side*(.85 if focus else .4)+beat*.33)
		"water":
			var circle=age*3.35+side*1.23 if hold else u*4.6+side*.62
			pose=Vector2(1.06+.54*sin(circle)+.22*reach,side*(.64+.39*cos(circle)))
			if focus:pose=Vector2(1.36+.06*beat,.14*side)
		"earth":pose=Vector2(.6+1.69*(1.-smoothstep(.22,.76,u)) if not hold else 1.76+.15*beat,.62*side)
		"guard":pose=Vector2(1.82,-side*.41)
		"metal":pose=Vector2(1.88 if guarding else (1.55+.33*beat if lead else .8+.42*beat),side*(-.38 if guarding else .65-.46*float(focus)))
		"spirit":pose=Vector2(.63+u*.58,side*(1.-u)*1.2)
		"life":pose=Vector2(1.76,-.48*side)
		"mind":pose=Vector2(2.22 if lead else .7,side*.44)
		"creation":pose=Vector2(1.15+u,side*.97)
		"space":pose=Vector2(1.93 if lead else -.9,side*.21)
	return pose*lift

