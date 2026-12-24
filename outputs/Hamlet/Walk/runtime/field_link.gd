extends "res://runtime/movement_server.gd"
const PORT=31816
var encounter=preload("res://runtime/field_wolf.gd").new()
var wolf_state={}
var terrain
var actors={}
var last_air=0
var synced=false
var last_packet_ms=0
var last_count=-1
var ranger

func open(host,ground=null):
	terrain=ground
	if host:
		terrain=preload("res://commons.gd").new()
		add_child(terrain)
		terrain.set_process(false)
		terrain.heights.resize(841*841)
		for i in terrain.heights.size():terrain.heights[i]=terrain.atlas[i*4]
		terrain.shape_snow_pass()
		terrain.crags(null,null,null,true)
	elif ground:
		ranger=load("res://Qingshan.scn")
		multiplayer.connection_failed.connect(func():DisplayServer.window_set_title("青岚溪谷 · 未连接到本地野外服务器"))
		multiplayer.server_disconnected.connect(func():DisplayServer.window_set_title("青岚溪谷 · 野外连接已断开"))
		DisplayServer.window_set_title("青岚溪谷 · 正在连接本地野外")
	if not host:
		multiplayer.server_disconnected.connect(reset_preview)
		multiplayer.connection_failed.connect(reset_preview)
	return start(host,PORT)

func reset_preview():
	connected=false
	synced=false
	last_air=0
	last_frame=-1
	last_count=-1
	desired=Vector2.ZERO
	fire_stamp=0
	release_seq=0
	fan=false
	reach=6.
	elevation=0.
	look=Vector2.UP
	clear_actors()
	for data in [positions,avatar,health,fires,wolf_state]:data.clear()

func reconnect():
	if server or connected or peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTING:return false
	reset_preview()
	peer.close()
	multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
	peer=ENetMultiplayerPeer.new()
	if peer.create_client("127.0.0.1",PORT)!=OK:return false
	multiplayer.multiplayer_peer=peer
	return true

func join(id):
	super.join(id)
	if server:
		var slot=0
		var at=Vector2(-1,12)
		while positions.values().any(func(other):return other.distance_to(at)<.9):
			slot+=1
			at=Vector2(-1+2*slot,12)
		positions[id]=at

func blocked(a:Vector3,b:Vector3):
	if a.is_equal_approx(b):return false
	var ray=PhysicsRayQueryParameters3D.create(a,b)
	ray.hit_from_inside=true
	return not terrain.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

# Match the grounded duel.gd player. Only prop colliders live in the host space.
var sweep:PhysicsShapeQueryParameters3D
func prop_stops(start:Vector3,finish:Vector3):
	if sweep==null:
		sweep=PhysicsShapeQueryParameters3D.new()
		var capsule=CapsuleShape3D.new()
		capsule.height=1.81
		capsule.radius=.31
		sweep.shape=capsule
	sweep.transform=Transform3D(Basis.IDENTITY,start+Vector3.UP*.91)
	sweep.motion=finish-start
	var fractions=terrain.get_world_3d().direct_space_state.cast_motion(sweep)
	return fractions.size()!=2 or fractions[0]<1.

func world_step(p,step):
	# Same surface triangles and pass relief as the streamed March mesh.
	var h=terrain.surface(p.x,p.y)
	for axis in [Vector2(step.x,0),Vector2(0,step.y)]:
		if axis.is_zero_approx():continue
		var q=super.world_step(p,axis)
		var y=terrain.surface(q.x,q.y)
		if absf(y-h)<=axis.length()*1.0+.001:
			if prop_stops(Vector3(p.x,h,-p.y),Vector3(q.x,y,-q.y)):continue
			p=q
			h=y
	return p

func world_pos(p):
	return Vector3(p.x,terrain.surface(p.x,p.y),-p.y)

func drive(g,velocity,dt):
	if received!=last_count:
		last_count=received
		last_packet_ms=Time.get_ticks_msec()
	if not connected or Time.get_ticks_msec()-last_packet_ms>650:
		desired=Vector2.ZERO
		synced=false
		encounter.render(g,{})
		clear_actors()
		return Vector3.ZERO
	var me=multiplayer.get_unique_id()
	if not positions.has(me):return Vector3.ZERO
	if not synced:
		g.travel_to(positions[me].x,positions[me].y)
		DisplayServer.window_set_title("青岚溪谷 · 本地野外同行")
		synced=true
	var here=g.player.position
	var target=world_pos(positions[me])
	desired=Vector2(velocity.x,-velocity.z).limit_length(7.)/7.
	look=Vector2(-sin(g.yaw),cos(g.yaw))
	var delta=target-here
	delta.y=0
	# Stop sending forward pressure when local scene geometry blocks the body.
	if delta.length()>1.1 and g.player.is_on_wall():desired=Vector2.ZERO
	for id in actors.keys():
		if not positions.has(id):
			actors[id].queue_free()
			actors.erase(id)
	for id in positions:
		if id==me:continue
		var at=world_pos(positions[id])
		if not actors.has(id):
			var model=ranger.instantiate()
			add_child(model)
			model.position=at
			var motion=preload("res://runtime/qingshan.gd").new()
			motion.bind(model)
			model.set_meta("motion",motion)
			actors[id]=model
		var actor=actors[id]
		var before=actor.position
		actor.position=before.lerp(at,1.-exp(-dt*16.))
		actor.position.y=terrain.surface(actor.position.x,-actor.position.z)
		var face=avatar[id].face
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-face.x,face.y),1.-exp(-dt*15.))
		var phase=sin(PI*avatar[id].roll/21.)
		actor.rotation.x=-.53*phase+.36*avatar[id].hurt/18.
		actor.position.y+=altitude(avatar[id])-phase*.16
		actor.get_meta("motion").airborne=clampf(altitude(avatar[id])*3.,0.,1.)
		var lift=1.12 if effects.has(id) else 0.
		actor.get_meta("motion").animate(dt,minf(1.,before.distance_to(actor.position)/(dt*7.)),frame_id*.19,phase,avatar[id].hurt/18.,[Vector2(lift,.15),Vector2(lift,-.15)])
	elevation=(.19-g.pitch)*reach
	paint_fire(g,me,dt)
	encounter.render(g,wolf_state if Time.get_ticks_msec()-fire_stamp<360 else {})
	if health.has(me):
		if avatar[me].air_ticks>last_air and avatar[me].air_ticks>=33:g.jumping.request()
		last_air=avatar[me].air_ticks
		g.hp=health[me]
		g.hurt=avatar[me].hurt/60.
	return delta.limit_length(dt*(20. if avatar[me].roll else 10.))/dt

func clear_actors():
	cancel_fire()
	for c in effects.values():c.visual.queue_free()
	effects.clear()
	for a in actors.values():a.queue_free()
	actors.clear()

func _exit_tree():
	if multiplayer and multiplayer.multiplayer_peer==peer:
		peer.close()
		multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()

# Local field preview. Only input intent crosses from client to host.
var fires={}
var effects={}
var release_seq:int=0
var held=false
var fan=false
var focused=false
var reach=6.
var elevation=0.
var fire_stamp=0

func cancel_fire():
	if held:release_seq+=1
	held=false
	focused=false

func evade(id,direction):
	if not server or not positions.has(id) or not direction.is_finite() or direction.length_squared()<.01 or direction.length_squared()>4.:return
	var a=avatar[id]
	if frame_id-last_seen[id]>15 or a.down or a.hurt or a.roll or a.get("air_ticks",0) or a.energy<22 or a.lock>frame_id:return
	a.dash=direction.normalized()
	a.roll=21
	a.lock=frame_id+63
	a.energy-=22

func field_step(id,step,dt):
	var a=avatar[id]
	if a.roll>0:
		var speed=18. if a.roll>9 else 8.
		a.roll-=1
		return a.dash*speed*dt
	if a.hurt>0:return Vector2.ZERO
	if a.lock-frame_id<24:a.energy=minf(100.,a.energy+19.*dt)
	return step

func fire_event(e):
	if e is InputEventKey:
		if e.keycode==KEY_F9:
			if e.pressed and not e.echo:reconnect()
			return true
		if e.keycode==KEY_SPACE:
			if connected and synced and e.pressed and not e.echo:request_jump.rpc_id(1)
			return true
		if e.keycode==KEY_ALT:
			if connected and synced and e.pressed and not e.echo:
				dodge.rpc_id(1,desired.normalized() if desired.length()>.08 else look)
			return true
		if e.keycode==KEY_Q:
			if not e.echo:
				if e.pressed and connected and synced:held=true
				else:cancel_fire()
			return true
		if e.keycode==KEY_ESCAPE:cancel_fire()
	if e is InputEventMouseButton and held:
		match e.button_index:
			MOUSE_BUTTON_LEFT:focused=e.pressed
			MOUSE_BUTTON_RIGHT:cancel_fire()
			MOUSE_BUTTON_MIDDLE:
				if e.pressed:fan=not fan
			MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
				if e.pressed:reach=clampf(reach+(1 if e.button_index==4 else -1),2.,12.)
		return true
	return false

func leave(id):
	super.leave(id)
	fires.erase(id)
	encounter.forget(id)

@rpc("any_peer","call_remote","unreliable_ordered",1)
func fire_input(on:bool,wide:bool,focus:bool,dist:float,tilt:float,seq:int=0):
	var id=multiplayer.get_remote_sender_id()
	if not server or not fires.has(id) or not is_finite(dist) or not is_finite(tilt):return
	var f=fires[id]
	# Carry the last release across lost packets and same-frame re-presses.
	if seq<f.get("seq",0):return
	if seq!=f.get("seq",0):
		f.seq=seq
		f.release=false
		f.warm=0.
		if f.live:f.delay=.65
		f.live=false
		f.axis=Vector3.ZERO
	f.stamp=frame_id
	f.want=on
	f.wide=wide
	f.focus=focus
	f.range=clampf(dist,2.,12.)
	f.tilt=clampf(tilt,-.6,4.)
	if not on:f.release=false

@rpc("authority","call_remote","unreliable_ordered",2)
func fire_state(data:Dictionary,wolf:Dictionary):
	wolf_state=wolf
	fires=data
	fire_stamp=Time.get_ticks_msec()

func _physics_process(dt):
	super._physics_process(dt)
	if not server:
		if connected and frame_id%2==0:fire_input.rpc_id(1,held,fan,focused,reach,elevation,release_seq)
		return
	var updates={}
	for id in positions:
		if not fires.has(id):
			fires[id]={"stamp":-100,"want":false,"wide":false,"focus":false,"range":6.,"tilt":0.,"spirit":100.,"heat":0.,"live":false,"locked":false,"release":false,"warm":0.,"delay":0.,"axis":Vector3.ZERO}
		var f=fires[id]
		var a=avatar[id]
		a.hurt=maxi(0,a.hurt-1)
		f.delay=maxf(0.,f.delay-dt)
		var valid=f.want and frame_id-f.stamp<=15 and frame_id-last_seen[id]<=15 and health[id]>0 and a.down==0 and a.hurt==0 and a.roll==0
		if not valid or f.locked or f.release:
			if f.live:f.delay=.65
			f.live=false
			f.warm=0.
		elif f.delay<=.33:
			f.warm+=dt
			if not f.live and f.warm>=.18:
				if f.spirit>=6.:
					f.spirit-=5.
					f.live=true
				else:f.release=true
		if f.live:
			f.spirit=maxf(0.,f.spirit-dt*(13.5 if f.focus else 9.))
			f.heat=minf(1.,f.heat+dt*(.29 if f.focus else (.20 if f.wide else .16)))
			if f.heat>=1. or f.spirit<=0.:
				f.live=false
				f.release=true
				f.locked=f.heat>=1.
				f.warm=0.
				f.delay=.65
		else:
			f.heat=maxf(0.,f.heat-dt*.2)
			if f.heat<=.38:f.locked=false
			if f.delay<=0.:f.spirit=minf(100.,f.spirit+dt*6.)
		if f.live:
			var length=minf(12.,f.range+(4. if f.focus else 0.))
			var goal=Vector3(a.face.x*length,f.tilt,-a.face.y*length).limit_length(12.)
			f.axis=f.axis.move_toward(goal,32.*dt)
		else:f.axis=Vector3.ZERO
		if frame_id%3==0:
			updates[id]={"axis":f.axis,"live":f.live,"fan":f.wide,"focus":f.focus,"heat":f.heat,"spirit":f.spirit,"locked":f.locked,"release":f.release}
	encounter.step(self,dt)
	for id in updates:
		if avatar[id].hurt:
			if fires[id].live:fires[id].delay=.65
			fires[id].live=false
			fires[id].warm=0.
			updates[id].live=false
	if frame_id%3==0 and not updates.is_empty():
		var state=encounter.packet(frame_id)
		for id in multiplayer.get_peers():
			var remote=peer.get_peer(id)
			if remote and remote.get_state()==ENetPacketPeer.STATE_CONNECTED:
				fire_state.rpc_id(id,updates,state)

func paint_fire(g,me,dt):
	var stale=Time.get_ticks_msec()-fire_stamp>360
	for id in effects.keys():
		if stale or not fires.has(id) or not positions.has(id) or not fires[id].live:
			effects[id].visual.queue_free()
			effects.erase(id)
	if stale:return
	for id in fires:
		var f=fires[id]
		if not f.live or not positions.has(id) or (id!=me and not actors.has(id)):continue
		if not effects.has(id):
			var effect=preload("res://runtime/conduct.gd").new()
			effect.id="fire"
			effect.visual=preload("res://runtime/conduct_view.gd").new()
			add_child(effect.visual)
			effect.visual.setup("fire")
			effects[id]=effect
		var c=effects[id]
		c.elapsed+=dt
		c.origin=(g.player.position if id==me else actors[id].position)+Vector3.UP*1.17
		c.forward=Vector3(f.axis.x,0,f.axis.z).normalized()
		c.focus=f.focus
		c.flame.fan=f.fan
		c.flame.heat=f.heat
		c.flame.axis=c.flame.axis.move_toward(f.axis,dt*32.)
		c.flame.cast(g,c,c.origin+c.flame.axis,0.)
		c.visual.paint(c)



# Temporary HUD projection. Do not persist network vitals in the local atlas.
func draw_status(g,dt):
	var panel=g.lingli_ui
	var original=panel._state.status
	var id=multiplayer.get_unique_id() if connected else 0
	var fresh=connected and synced and avatar.has(id) and health.has(id) and fires.has(id) and Time.get_ticks_msec()-fire_stamp<360
	var prior=g.hp
	if fresh:
		var f=fires[id]
		var a=avatar[id]
		g.hp=health[id]
		panel._state.status={"spirit":int(f.spirit),"stamina":int(a.energy)}
		var state=("过热 · 松开 Q" if f.release else "过热 · 冷却中") if f.locked else ("受击中断" if a.hurt else ("闪避中" if a.roll else ("控焰" if f.live else "待机")))
		if not f.locked and f.get("release",false):state="松开 Q 再控焰"
		g.status.text="野外同行    %s    热量 %d%%"%[state,roundi(f.heat*100.)]
	else:
		panel._state.status={"spirit":0,"stamina":0}
		g.hp=0
		g.status.text="等待服务器同步 · 数值暂不可用" if connected else "未连接 · F9 重新加入"
	panel.sync_march(g,dt)
	panel._state.status=original
	g.hp=prior
