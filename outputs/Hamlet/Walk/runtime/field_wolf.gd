extends RefCounted
# Local field training encounter. All combat changes run on the host.
const DEN=Vector2(0,18)
var pos=DEN
var hp=134
var target=0
var burn=0
var ember=0.
var respawn=0.
var cooldown={}
var face=Vector2(0,-1)
var stagger=0.
var bite=0.
var windup=0.
var hits=0
var dots=0
var bites=0

func packet(tick):
	return {"tick":tick,"pos":pos,"face":face,"hp":hp,"burn":burn,"hits":hits,"dots":dots,"bites":bites,"windup":windup,"stagger":stagger}

func clear_ground(net,a,b):
	if net.blocked(a,b):return false
	var n=ceili(a.distance_to(b)*4.)
	for i in range(1,n):
		var p=a.lerp(b,float(i)/n)
		if net.terrain.surface(p.x,-p.z)+.06>=p.y:return false
	return true

func touches(net,origin,body,f):
	if not f.live or f.axis.length_squared()<.001 or origin.distance_to(body)>12.66:return false
	var wide=f.wide and not f.focus
	var count=17 if wide else 5
	var width=.42 if f.focus else (.46 if wide else .65)
	for i in count:
		var angle=(2.*i/(count-1)-1.)*(.59 if wide else (.029 if f.focus else .087))
		var end=origin+f.axis.rotated(Vector3.UP,angle)
		var p=Geometry3D.get_closest_point_to_segment(body,origin,end)
		if p.distance_to(body)<=width and clear_ground(net,origin,p) and clear_ground(net,origin,body):return true
	return false

func forget(id):
	cooldown.erase(id)
	if target==id:
		target=0
		windup=0.

func step(net,dt):
	if hp<=0:
		respawn-=dt
		if respawn<=0:
			hp=134
			pos=DEN
			cooldown.clear()
		return
	stagger=maxf(0.,stagger-dt)
	bite=maxf(0.,bite-dt)
	var body=net.world_pos(pos)+Vector3.UP
	for id in net.fires:
		var f=net.fires[id]
		if not f.live or net.frame_id<cooldown.get(id,0):continue
		var source=net.world_pos(net.positions[id])+Vector3.UP*1.17
		if not touches(net,source,body,f):continue
		cooldown[id]=net.frame_id+26
		hits+=1
		hp=maxi(0,hp-(19 if f.focus else (8 if f.wide else 11)))
		if burn==0:ember=.5
		burn=3
		stagger=.11
		if windup<=0.:target=id
		if hp==0:break
	if burn>0 and hp>0:
		ember-=dt
		if ember<=0:
			hp=maxi(0,hp-8)
			dots+=1
			burn-=1
			ember+=.5
	if hp==0:
		respawn=6.
		target=0
		windup=0.
		burn=0
		return
	if not net.positions.has(target) or net.positions[target].distance_to(DEN)>20.:
		target=0
		windup=0.
	var goal=net.positions.get(target,DEN)
	var d=goal-pos
	if windup>0.:
		windup=maxf(0.,windup-dt)
		if windup<=0.:
			if net.avatar[target].roll==0 and d.length()<2.1 and face.dot(d.normalized())>.5 and clear_ground(net,body,net.world_pos(goal)+Vector3.UP):
				# Nonlethal training bite. Interrupt fire via the host hurt timer.
				net.health[target]=maxi(1,net.health[target]-11)
				net.avatar[target].hurt=18
				bites+=1
			bite=1.25
		return
	if not d.is_zero_approx():face=d.normalized()
	if stagger>0:return
	if target!=0 and d.length()<1.55:
		if bite<=0.:windup=.52
	elif d.length()>.05:pos=net.world_step(pos,d.limit_length(dt*3.25))

var previous={}
func render(g,state):
	var e=g.pack[0]
	var n=e.node
	if state.is_empty() or state.hp<=0:
		n.hide()
		g.aim=null
		previous=state
		return
	n.show()
	var at=g.field_link.world_pos(state.pos)
	var moving=n.position.distance_to(at)>.025
	n.position=at
	n.rotation.y=atan2(-state.face.x,state.face.y)
	n.rotation.x=-state.windup*.48+state.stagger*1.5
	for part in n.get_children():
		if part.name.begins_with("Leg"):
			part.rotation.x=sin(g.time*14.)*.54*(1 if part.name in ["Leg0L","Leg1R"] else -1) if moving else 0.
	if not previous.is_empty() and state.hp<previous.hp:g.spark(at+Vector3.UP,Color("ff8727"))
	if state.windup>0 and previous.get("windup",0.)<=0:g.ring(at+Vector3.UP*.1,2.1,Color("ff5329"),.52)
	e.hp=state.hp
	g.aim=e if at.distance_to(g.player.position)<22. else null
	previous=state

