extends RefCounted
var heat=0.
var locked=false
var fan=false
var paths=[]
var width=.5
var wet=0.
var sample=0.
var axis=Vector3.ZERO

func toggle(g):
	fan=not fan
	g.inform("扇焰 · 左键收束" if fan else "束流 · 左键聚火")

func climate(g,c,dt):
	if heat<=0 and c.id!="fire":return
	sample-=dt
	if sample<=0:
		sample=.18
		var p=g.player.position
		wet=g.showers.strength(g.sky_clock.time,p)
		if wet>.01 and g.showers.under_roof(g.player,p):wet=0.
		var h=c.nature.surface_at(g.prairie,p)
		if is_finite(h) and absf(p.y-h)<.45:wet=1.
	if not (c.live and c.id=="fire"):
		heat=maxf(0.,heat-dt*(.2+.26*wet))
		if locked and heat<=.38:
			locked=false
			g.inform("余热已散 · 可再控火")

func cast(g,c,goal,dt):
	var before=heat
	heat=minf(1.,heat+dt*(.29 if c.focus else (.20 if fan else .16))*(1.-wet*.42))
	if heat>=1.:
		locked=true
		g.spark(c.origin,Color("ff792e"))
		c.stop(g)
		g.inform("过热熄火 · 待余热消散")
		return false
	if before<.72 and heat>=.72:g.inform("火势过盛 · 松手散热")
	axis=axis.move_toward(goal-c.origin,dt*32.)
	var spread=fan and not c.focus
	var count=17 if spread else 5
	width=.42 if c.focus else (.46 if spread else .65)
	paths.clear()
	for i in count:
		var lane=i*2./(count-1)-1.
		var angle=lane*(.59 if spread else (.029 if c.focus else .087))
		var p=c.origin+axis.rotated(Vector3.UP,angle)
		paths.append(c.clip(g,c.origin,p))
	c.center=paths[count>>1]
	return true

func contact(start,pos):
	var best=width*width
	var result=Vector3.INF
	for p in paths:
		if p.distance_squared_to(start)<.001:continue
		var point=Geometry3D.get_closest_point_to_segment(pos,start,p)
		var gap=point.distance_squared_to(pos)
		if gap<best:
			best=gap
			result=point
	return result

