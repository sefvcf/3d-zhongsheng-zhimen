extends RefCounted
# Remember a clear shoulder of the obstacle instead of oscillating between sides.
static func clear(g,p,q):
	var d=q-p
	d.y=0
	var side=d.normalized().cross(Vector3.UP)*.35
	var h=g.prairie.surface(q.x,-q.z)
	if absf(h-g.prairie.surface(p.x,-p.z))>maxf(.38,d.length()*.65):return false
	q.y=h
	if g.conduct.cover.blocks(p,q,.52):return false
	for v in [Vector3.ZERO,side,-side]:
		if not g.clear_line(p+v+Vector3.UP*.72,q+v+Vector3.UP*.72):return false
	return true

static func steer(g,e,goal):
	var p=e.node.position
	var delta=goal-p
	delta.y=0
	if delta.length()<.15:return goal
	var reach=delta.limit_length(2.15)
	if clear(g,p,p+reach):return goal
	var side=e.get("side",1)
	if g.time>e.get("turn_until",0.):side=1 if e.home.x<0 else -1
	for angle in [.63,1.1,1.58,2.12]:
		for sign_side in [side,-side]:
			var q=p+reach.rotated(Vector3.UP,angle*sign_side)
			if clear(g,p,q):
				e.side=sign_side
				e.turn_until=g.time+1.2
				return q
	return p

static func flank(g,e):
	var target=g.player.position
	var p=e.node.position
	var gap=p.distance_to(target)
	if gap<5:return target
	for mate in g.pack:
		if mate==e or mate.hp<=0 or mate.boss or mate.get("dev_spawned",false):continue
		if mate.node.position.distance_to(target)>=gap or mate.node.position.distance_to(p)>14.:continue
		var side=(target-p).normalized().cross(Vector3.UP)
		return target+side*(3.4 if e.home.x<0 else -3.4)
	return target
