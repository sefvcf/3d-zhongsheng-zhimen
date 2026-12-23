extends RefCounted
# Independent patrol pauses. After pursuit, visit home before choosing another waypoint.
static func goal(e,hour,dt):
	if e.boss:return e.home
	var night=hour>=18. or hour<6.
	var home=e.home
	var pos=e.node.position
	pos.y=home.y
	if e.get("returning",false) or e.get("night",night)!=night:
		e.night=night
		e.returning=true
		e.rest=2.
		e.waypoint=home
		if pos.distance_to(home)<.4:e.returning=false
		return home
	e.night=night
	if not e.has("waypoint"):
		e.waypoint=home
		e.rest=fposmod(home.x*1.7,4.)
	if pos.distance_to(e.waypoint)<.4:
		e.rest-=dt
		if e.rest<=0.:
			e.route=e.get("route",0)+1
			var angle=home.x*.81+home.z*.27+e.route*2.39996
			var radius=(12. if night else 5.)*(.68+.32*sin(angle*3.))
			e.waypoint=home+Vector3(cos(angle),0,sin(angle))*radius
			e.rest=(1. if night else 4.)+fposmod(angle,3.)
	return e.waypoint
