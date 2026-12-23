extends Node3D
const Link=preload("res://runtime/movement_server.gd")
var net
var actors={}
var marker:Node3D
var west_marker
var chart
var cam:Camera3D
var yaw=0.
var pitch=.3
var bag=false
var mode=""
var server=false
var retry=0.
var elapsed=0.
var stage=0
var start_time=0
var count=0
var prev_us=0
var hit=false
var high_roll=false
var seen_leave=false
var max_depth=0.
var frame_times=[]

func _ready():
	var args=OS.get_cmdline_user_args()
	server="--host" in args
	mode=OS.get_environment("NET5_TEST")
	if not server:build()
	connect_local()
	start_time=Time.get_ticks_msec()

func connect_local():
	var previous=net.ticket if net else ""
	if net:
		multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
		net.queue_free()
		remove_child(net)
	net=Link.new()
	net.ticket=previous
	net.duel=true
	net.name="Authority"
	add_child(net)
	if net.start(server,31787)!=OK:
		push_error("Unable to start local session")
		get_tree().quit(1)
	retry=0.

func build():
	if DisplayServer.get_name()=="headless":
		cam=Camera3D.new()
		add_child(cam)
		return
	var world=preload("res://March.tscn").instantiate()
	world.network_preview=true
	world.process_mode=Node.PROCESS_MODE_DISABLED
	add_child(world)
	world.player.hide()
	world.lingli_ui.hide()
	world.ui.hide()
	world.red.hide()
	for sword in world.swords:sword.obj.hide()
	for i in 45:world.prairie.follow(Vector3(0,0,-12))
	cam=Camera3D.new()
	add_child(cam)
	cam.environment=world.camera.environment
	cam.current=true
	cam.fov=58
	var barrier=MeshInstance3D.new()
	barrier.mesh=BoxMesh.new()
	barrier.mesh.size=Vector3(Link.BARRIER.size.x,1.35,Link.BARRIER.size.y)
	barrier.position=Vector3(0,.675,-16.5)
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("916850")
	barrier.material_override=mat
	add_child(barrier)
	marker=preload("res://runtime/zone_marker.gd").new()
	add_child(marker)
	west_marker=preload("res://runtime/zone_marker.gd").new()
	west_marker.west=true
	add_child(west_marker)
	var layer=CanvasLayer.new()
	layer.layer=50
	add_child(layer)
	chart=preload("res://runtime/land_chart.gd").new()
	layer.add_child(chart)
	chart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chart.hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if mode=="" else Input.MOUSE_MODE_VISIBLE

func _input(ev):
	if server:return
	if chart and ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode==KEY_M or (chart.visible and ev.keycode==KEY_ESCAPE):
			chart.visible=not chart.visible
			return
	if chart and chart.visible:return
	if ev is InputEventKey and ev.pressed and not ev.echo and net.connected:
		if ev.keycode==KEY_F4 or ev.keycode==KEY_F5:net.volunteer.rpc_id(1,ev.keycode==KEY_F4)
		if ev.keycode==KEY_I:bag=not bag
		if ev.keycode in [KEY_G,KEY_H,KEY_J]:
			var self_id=multiplayer.get_unique_id()
			if not net.avatar.has(self_id):return
			var partner=0
			var distance=3.5
			for k in net.positions:
				if k==self_id or net.avatar[k].offline:continue
				if ev.keycode==KEY_H and net.avatar[k].get("trade",0)!=net.avatar[self_id].uid:continue
				var d=net.positions[k].distance_to(net.positions[self_id])
				if d<=distance:
					partner=k
					distance=d
			net.bargain.rpc_id(1,partner,{KEY_G:1,KEY_H:2,KEY_J:0}[ev.keycode])
			bag=true
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_F3 and net.connected:
		net.change_form.rpc_id(1)
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_SPACE and net.connected:
		net.request_jump.rpc_id(1)
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_ALT and net.connected:
		net.dodge.rpc_id(1,net.desired if net.desired.length()>.1 else net.look)
	if ev is InputEventKey and ev.pressed and not ev.echo and net.connected and ev.keycode in [KEY_T,KEY_Y,KEY_U]:
		var me=multiplayer.get_unique_id()
		if not net.positions.has(me):return
		var kind={KEY_T:1,KEY_Y:2,KEY_U:0}[ev.keycode]
		var selected=0
		var best=-2.
		for id in net.positions:
			if id==me or net.avatar[id].offline:continue
			var diff=net.positions[id]-net.positions[me]
			if diff.length()>8:continue
			var score=diff.normalized().dot(net.look)-diff.length()*.04
			var a=net.avatar[id]
			if a.offer==net.avatar[me].uid and a.until>net.last_frame and a.kind==kind:score+=3
			if score>best:
				best=score
				selected=id
		net.propose.rpc_id(1,selected,kind)
	if ev.is_action_pressed("ui_cancel"):Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if ev is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		yaw-=ev.relative.x*.003
		pitch=clampf(pitch+ev.relative.y*.003,.12,.89)
	if ev is InputEventMouseButton and ev.pressed and ev.button_index==1:
		if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and net.connected:net.strike.rpc_id(1,net.look)
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func spawn(id,p):
	var wolf=bool(net.avatar[id].wolf)
	var actor=preload("res://Wolf.glb").instantiate() if wolf else preload("res://Qingshan.scn").instantiate()
	if not wolf:
		var motion=preload("res://runtime/qingshan.gd").new()
		motion.bind(actor)
		actor.set_meta("motion",motion)
	actor.set_meta("wolf",wolf)
	actor.set_meta("guardian",bool(net.avatar[id].guardian))
	if net.avatar[id].guardian:
		actor.scale=Vector3.ONE*1.42
		var halo=MeshInstance3D.new()
		halo.mesh=TorusMesh.new()
		halo.mesh.inner_radius=.73
		halo.mesh.outer_radius=.77
		halo.position.y=.09
		var gold=StandardMaterial3D.new()
		gold.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		gold.albedo_color=Color("ffd56b")
		halo.material_override=gold
		actor.add_child(halo)
	add_child(actor)
	actor.position=p
	var nameplate=Label3D.new()
	actor.add_child(nameplate)
	nameplate.name="Vital"
	nameplate.position.y=2.2
	nameplate.font=preload("res://ui/lingli_data.gd").get_font(550)
	nameplate.font_size=36
	nameplate.outline_size=9
	nameplate.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	nameplate.modulate=Color("ffdb8d") if id==multiplayer.get_unique_id() else Color("95ffd3")
	actors[id]=actor

func _process(dt):
	if server:
		if not multiplayer.get_peers().is_empty() or (mode=="" and not net.positions.is_empty()):
			stage=1
			retry=0.
		elif stage>0:
			retry+=dt
			if retry>9.:get_tree().quit()
		return
	if not net.connected:
		retry+=dt
		if retry>4:connect_local()
		return
	if marker:
		marker.refresh(net.land)
		west_marker.refresh(net.west)
		chart.net=net
		if chart.visible:chart.queue_redraw()
	var axis=Input.get_vector("ui_left","ui_right","ui_down","ui_up")
	axis+=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S)))
	net.look=Vector2.DOWN.rotated(yaw)
	net.aid=Input.is_key_pressed(KEY_E)
	net.desired=axis.limit_length().rotated(yaw)
	if chart and chart.visible:
		net.desired=Vector2.ZERO
		net.aid=false
	var me=multiplayer.get_unique_id()
	for id in actors.keys():
		if not net.positions.has(id):
			actors[id].queue_free()
			actors.erase(id)
	for id in net.positions:
		var p=net.positions[id]
		var target=Vector3(p.x,0,-p.y)
		if actors.has(id) and (actors[id].get_meta("wolf")!=bool(net.avatar[id].wolf) or actors[id].get_meta("guardian")!=bool(net.avatar[id].guardian)):
			actors[id].queue_free()
			actors.erase(id)
		if not actors.has(id):spawn(id,target)
		var body=actors[id]
		var delta=target-body.position
		delta.y=0.
		body.position=body.position.lerp(target,1.-exp(-dt*16.))
		if delta.length()>.025:body.rotation.y=lerp_angle(body.rotation.y,atan2(-delta.x,-delta.z),1.-exp(-dt*17.))
		var a=net.avatar[id]
		var tick=net.last_frame
		if delta.length()<=.025:body.rotation.y=lerp_angle(body.rotation.y,atan2(-a.face.x,a.face.y),1.-exp(-dt*16.))
		body.rotation.x=lerpf(body.rotation.x,-1.45 if a.down else (-.58 if a.roll>tick else (.35 if a.hurt>tick else 0.)),1.-exp(-dt*24.))
		body.position.y=.23 if a.down else net.altitude(a)
		if body.has_meta("motion"):body.get_meta("motion").airborne=clampf(net.altitude(a)*3.,0.,1.)
		if body.has_meta("motion"):
			body.get_meta("motion").animate(dt,minf(1.,delta.length()*2.),Time.get_ticks_msec()*.012,float(a.roll>tick),float(a.hurt>tick),[Vector2.ZERO,Vector2(1.35*float(a.swing>tick),0.)])
		for limb in body.get_children():
			if limb.name.begins_with("Leg"):
				limb.rotation.x=sin(Time.get_ticks_msec()*.016)*minf(delta.length(),.56)*(1 if limb.name in ["Leg0L","Leg1R"] else -1)
			if limb.name.begins_with("Arm") or limb.name.begins_with("Boot"):
				limb.rotation.x=sin(Time.get_ticks_msec()*.012)*minf(delta.length(),.6)*(1 if limb.name in ["Arm0","Boot2"] else -1)
				if limb.name=="Arm0" and a.swing>tick:limb.rotation.x=1.4
		var extra="  %d%%"%int(a.help*100/120.) if a.down else "  |  %d"%int(a.energy)
		if a.guardian:extra+="  守护者 %d秒"%ceili((a.guardian-tick)/60.)
		if me==id and bag:
			extra+="\n矿石 %d  草药 %d   G  以矿换药"%[a.ore,a.herb]
			if a.trade:extra+="\nP%d  J  撤销"%a.trade
		if net.avatar.has(me) and a.get("trade",0)==net.avatar[me].uid:extra+="\nH  交出草药换矿石"
		if id==me and Time.get_ticks_msec()<net.trade_until:extra+="\n"+net.trade_message
		if a.offline:extra+="  离线"
		if a.down:extra+="  E 救援"
		if a.team:extra+="  T"+str(a.team)
		if a.offer and a.until>tick and net.avatar.has(me) and a.offer==net.avatar[me].uid:extra+="  [T]" if a.kind==1 else "  [Y]"
		if net.avatar.has(me) and net.sparring(me,id) and a.duel_end>tick:extra+="  切磋"
		var plate=body.get_node("Vital")
		plate.modulate=Color("ff5757") if a.red>tick else (Color("ffab50") if a.hostile>tick else (Color("ffdb8d") if id==me else Color("95ffd3")))
		plate.text=("我" if me==id else "P"+str(a.uid))+"   "+str(net.health[id])+extra
	if actors.has(me):
		var pivot=actors[me].position+Vector3.UP*1.25
		cam.position=pivot+Basis(Vector3.UP,yaw)*Vector3(.25,7.*sin(pitch),7.*cos(pitch))
		cam.look_at(pivot)
		if mode=="alpha" and stage<2:
			cam.position=Vector3(2.5,4.,-2.5)
			cam.look_at(Vector3(2.5,1.,-12))
	if mode!="":verify(dt,me)

func key(down):
	var k=InputEventKey.new()
	k.keycode=KEY_W
	k.pressed=down
	Input.parse_input_event(k)

func verify(dt,me):
	if actors.size()<2:
		if stage==2 and mode=="beta":seen_leave=true
		return
	if mode=="beta" and net.avatar.values().any(func(a):return a.offline):
		seen_leave=true
		return
	count+=1
	var now=Time.get_ticks_usec()
	if count>6 and stage<3:frame_times.append((now-prev_us)*.001)
	prev_us=now
	elapsed+=dt
	var face=Vector2.RIGHT if net.positions[me].x<0 else Vector2.LEFT
	if mode=="alpha" and chart and elapsed>.22 and elapsed<.79:
		chart.show()
	elif mode=="alpha" and chart and chart.visible:
		get_viewport().get_texture().get_image().save_jpg("res://../../World25/Net10/regions.jpg",.95)
		chart.hide()
	if stage==0 and mode=="alpha" and count==1:
		net.volunteer.rpc_id(1,true)
		bag=true
	if stage==0 and mode=="beta" and count==1 and not net.avatar[me].wolf:net.change_form.rpc_id(1)
	if stage==0 and elapsed>.4:
		net.strike.rpc_id(1,face)
		net.strike.rpc_id(1,face)
		stage=1
	if stage==1 and elapsed>1.15:
		hit=net.health[me]==(89 if mode=="alpha" else 72)
		if DisplayServer.get_name()!="headless":get_viewport().get_texture().get_image().save_jpg("res://../../World25/Net10/"+mode+".jpg",.94)
		key(true)
		net.dodge.rpc_id(1,Vector2.DOWN)
		stage=2
	if stage==2:
		if net.avatar[me].energy<99:high_roll=true
		max_depth=maxf(max_depth,net.positions[me].y)
		if elapsed>2.9 and mode=="alpha":
			key(false)
			stage=3
			net.peer.close()
			net.connected=false
			retry=3.0
		elif elapsed>3.3 and mode=="beta" and seen_leave:stage=3
	if stage==3 and not frame_times.is_empty():
		key(false)
		frame_times.sort()
		var ok=net.avatar.values().any(func(a):return bool(a.wolf)) and high_roll and net.health[me]==(89 if mode=="alpha" else 72) and hit and max_depth>15.4 and max_depth<=15.65 and actors.size()==2
		print("RESULT ",mode," ok=",ok," hit=",hit," depth=",max_depth," peers=",actors.size()," leave=",seen_leave," frames=",count," p50/p95 ms=",frame_times[int(frame_times.size()*.5)],"/",frame_times[int(frame_times.size()*.95)])
		stage=4
		await get_tree().create_timer(1.2).timeout
		get_tree().quit(0 if ok else 1)








