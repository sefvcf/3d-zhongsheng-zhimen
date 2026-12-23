extends Node
# Local transport prototype. Only the host integrates velocities and positions.
const BARRIER=Rect2(-1.5,16,3,1)
const WALL=Rect2(-1.85,15.65,3.7,1.7)
var land=preload("res://runtime/territory.gd").new()
var west=preload("res://runtime/territory.gd").new(Vector2(-6,12))
var duel=false
var avatar={}
const PUBLIC_FIELDS=["guardian","uid","wolf","energy","down","help","roll","hurt","swing","team","spar","duel_end","red","hostile","offer","until","kind","offline","air_ticks"]
func snapshot_actions():
	var packed={}
	for id in avatar:
		var a=avatar[id]
		var row=PackedInt32Array()
		for key in PUBLIC_FIELDS:row.append(int(a[key]))
		packed[id]=[a.face,row]
	return packed

var serial=0
var team_serial=0
var tickets={}
var sleepers={}
var ticket=""
var look=Vector2.UP
var aid=false
var health={}
var ready_at={}
var positions={}
var wishes={}
var last_seen={}
var sequence={}
var frame_id=0
var received=0
var last_frame=-1
var server=false
var connected=false
var desired=Vector2.ZERO
var peer=ENetMultiplayerPeer.new()

func start(is_host:bool,port:int):
	server=is_host
	var err
	if server:
		multiplayer.server_relay=false
		peer.set_bind_ip("127.0.0.1")
		err=peer.create_server(port,8)
	else:
		err=peer.create_client("127.0.0.1",port)
	if err!=OK:return err
	multiplayer.peer_connected.connect(join)
	multiplayer.peer_disconnected.connect(leave)
	multiplayer.connected_to_server.connect(func():
		connected=true
		if duel:resume.rpc_id(1,ticket)
	)
	multiplayer.server_disconnected.connect(func():connected=false;positions.clear())
	multiplayer.multiplayer_peer=peer
	return OK

func join(id):
	if server:
		var slot=0
		while positions.values().has(Vector2(-1+slot*2,12)):slot+=1
		positions[id]=Vector2(-1+slot*2,12) if duel else Vector2(0,12)
		serial+=1
		avatar[id]={"guardian":0,"next_role":0,"trade":0,"deadline":0,"ore":2,"herb":2,"wolf":false,"uid":serial,"team":0,"spar":0,"duel_end":0,"offer":0,"kind":0,"until":0,"red":0,"hostile":0,"combat":0,"defend":{},"killer":0,"offline":false,"face":Vector2.UP,"energy":100.0,"roll":0,"dash":Vector2.ZERO,"hurt":0,"push":Vector2.ZERO,"lock":0,"down":0,"help":0,"aid":false,"swing":0,"air_ticks":0}
		health[id]=100
		ready_at[id]=0
		wishes[id]=Vector2.ZERO
		last_seen[id]=frame_id
		sequence[id]=-1

func leave(id):
	if server and tickets.has(id):
		var a=avatar[id]
		var ghost=-a.uid
		finish_role(id)
		cancel_trade(id)
		a.offline=true
		a.aid=false
		a.offer=0
		sleepers[tickets[id]]=[maxi(frame_id+1800,a.red),ghost]
		for store in [positions,health,avatar,ready_at,last_seen,sequence]:store[ghost]=store[id]
		wishes[ghost]=Vector2.ZERO
		tickets.erase(id)
	for store in [avatar,positions,wishes,last_seen,sequence,health,ready_at]:store.erase(id)

@rpc("any_peer","call_remote","unreliable_ordered")
func move_input(seq:int,axis:Vector2,face:Vector2,helping:bool):
	var id=multiplayer.get_remote_sender_id()
	if not server or not positions.has(id) or seq<=sequence[id] or not axis.is_finite():return
	sequence[id]=seq
	last_seen[id]=frame_id
	wishes[id]=axis.limit_length(1.)
	if face.is_finite() and face.length_squared()>.1:avatar[id].face=face.normalized()
	avatar[id].aid=helping

@rpc("authority","call_remote","unreliable_ordered")
func snapshot(tick:int,state:Dictionary,hp:Dictionary,actions:Dictionary,zone:PackedInt32Array,inventory:PackedInt32Array):
	if tick<=last_frame:return
	last_frame=tick
	land.unpack(zone)
	west.unpack(zone.slice(5))
	positions=state
	health=hp
	avatar={}
	for id in actions:
		var row=actions[id]
		var a={"face":row[0]}
		for i in PUBLIC_FIELDS.size():a[PUBLIC_FIELDS[i]]=row[1][i]
		avatar[id]=a
	var me=multiplayer.get_unique_id()
	if avatar.has(me):
		var own=avatar[me]
		own.ore=inventory[0]
		own.herb=inventory[1]
		own.trade=inventory[2]
		own.deadline=inventory[3]
		for other in avatar.values():
			if other.uid==inventory[4]:other.trade=own.uid
	received+=1

func field_step(_id,step,_dt):return step

func world_step(p,step):
	return (p+step).clamp(Vector2(-2500,-1702),Vector2(2500,3298))

func _physics_process(dt):
	frame_id+=1
	if server:
		if frame_id%60==0:
			for a in avatar.values():
				for uid in a.defend.keys():
					if frame_id>=a.defend[uid]:a.defend.erase(uid)
				if a.until<=frame_id:a.offer=0
				if a.duel_end<=frame_id:a.spar=0
			for key in sleepers.keys():
				var ghost=sleepers[key][1]
				if sleepers[key][0]<frame_id and avatar[ghost].combat<=frame_id and avatar[ghost].red<=frame_id:
					leave(ghost)
					sleepers.erase(key)
		for id in positions:
			if frame_id-last_seen[id]>15:wishes[id]=Vector2.ZERO
			avatar[id].air_ticks=maxi(0,avatar[id].air_ticks-1)
			var p=positions[id]
			var step=wishes[id]*7.*dt
			if duel:
				step=advance(id,step,dt)
				p=positions[id]
				for axis in [Vector2(step.x,0),Vector2(0,step.y)]:
					var q=(p+axis).clamp(Vector2(-12,5),Vector2(12,28))
					if not WALL.has_point(q):p=q
				positions[id]=p
			else:
				positions[id]=world_step(p,field_step(id,step,dt))
		if duel:
			land.update(self)
			west.update(self)
		if frame_id%3==0:
			var state=snapshot_actions()
			var senders=trade_senders()
			var zones=land.packet()+west.packet()
			for id in multiplayer.get_peers():
				var link=peer.get_peer(id)
				if avatar.has(id) and link and link.get_state()==ENetPacketPeer.STATE_CONNECTED:
					snapshot.rpc_id(id,frame_id,positions,health,state,zones,private_items(id,senders))
	elif connected and frame_id%2==0:
		move_input.rpc_id(1,frame_id,desired,look,aid)



@rpc("any_peer","call_remote","reliable")
func strike(face:Vector2):
	attack(multiplayer.get_remote_sender_id(),face)

func blocked(a,b):
	var c=BARRIER.position
	var e=BARRIER.end
	var corners=[c,Vector2(e.x,c.y),e,Vector2(c.x,e.y)]
	for i in 4:
		if Geometry2D.segment_intersects_segment(a,b,corners[i],corners[(i+1)%4])!=null:return true
	return false

func attack(id,face):
	if not server or not duel or not positions.has(id) or frame_id<ready_at[id]:return
	var actor=avatar[id]
	if actor.down or actor.roll>frame_id or not face.is_finite() or face.length()<.1:return
	actor.face=face.normalized()
	actor.swing=frame_id+16
	ready_at[id]=frame_id+36
	actor.offer=0
	var a=positions[id]
	var empowered=actor.guardian>frame_id and actor.energy>=12
	var nearest=4.2 if empowered else 3.25
	var target=0
	for other in positions:
		if actor.wolf and avatar[other].wolf:continue
		if allied(id,other) and not sparring(id,other):continue
		if id==other or avatar[other].down or avatar[other].roll>frame_id:continue
		var b=positions[other]
		var d=a.distance_to(b)
		if d>nearest or (d>.05 and actor.face.dot((b-a).normalized())<.4) or blocked(a,b):continue
		nearest=d
		target=other
	if target:
		var victim=avatar[target]
		var friendly=sparring(id,target)
		var legal=actor.guardian>frame_id or victim.guardian>frame_id or friendly or victim.red>frame_id or actor.defend.get(victim.uid,0)>frame_id
		if not friendly:
			actor.combat=frame_id+1800
			victim.combat=frame_id+1800
			if not legal:
				actor.hostile=frame_id+900
				victim.defend[actor.uid]=frame_id+900
				for member in avatar:
					if allied(member,target):avatar[member].defend[actor.uid]=frame_id+900
		if friendly and health[target]<=17:
			actor.spar=0
			victim.spar=0
			health[target]=1
			return
		cancel_trade(id)
		cancel_trade(target)
		var loss=17
		if empowered:
			actor.energy-=12
			actor.lock=maxi(actor.lock,frame_id+45)
			loss=28
		if victim.guardian>frame_id:loss=11
		if victim.wolf and not friendly:
			var mate=pack_mate(target)
			if mate:
				var shared=mini(8,health[mate]-1)
				health[mate]-=shared
				loss-=shared
				avatar[mate].combat=frame_id+1800
				if not legal:avatar[mate].defend[actor.uid]=frame_id+900
		health[target]=maxi(0,health[target]-loss)
		victim.hurt=frame_id+12
		victim.push=(positions[target]-a).normalized()
		if health[target]==0:
			finish_role(target)
			victim.killer=0 if legal else actor.uid
			victim.down=frame_id+900
			victim.help=0

@rpc("any_peer","call_remote","reliable")
func request_jump():
	var id=multiplayer.get_remote_sender_id()
	if not server or not positions.has(id) or frame_id-last_seen[id]>15:return
	var a=avatar[id]
	var now=frame_id if duel else 0
	if a.down or a.offline or a.air_ticks or a.roll>now or a.hurt>now:return
	a.air_ticks=43

func altitude(a):
	var t=(43-a.air_ticks)/60.
	return maxf(0.,7.7*t-11.*t*t)

@rpc("any_peer","call_remote","reliable")
func dodge(direction:Vector2):
	evade(multiplayer.get_remote_sender_id(),direction)

func evade(id,direction):
	if not server or not duel or not avatar.has(id) or not direction.is_finite() or direction.length()<.1:return
	var a=avatar[id]
	if a.down or a.air_ticks or a.energy<22 or a.lock>frame_id or a.hurt>frame_id:return
	a.energy-=22
	a.lock=frame_id+63
	a.roll=frame_id+21
	a.dash=direction.normalized()

func advance(id,step,dt):
	var a=avatar[id]
	if a.guardian and (a.guardian<=frame_id or positions[id].distance_to(Vector2(0,12))>9):finish_role(id)
	if a.trade and a.deadline<=frame_id:cancel_trade(id)
	if a.down:
		if frame_id>=a.down:
			for other in avatar.values():
				if other.uid==a.killer:other.red=frame_id+7200
			a.killer=0
			a.defend.clear()
			health[id]=100
			a.down=0
			a.help=0
			positions[id]=Vector2(0,8)
			return Vector2.ZERO
		var assisted=false
		for k in positions:
			var helper=avatar[k]
			if k==id or not helper.aid or helper.down or helper.roll>frame_id or helper.hurt>frame_id or helper.swing>frame_id or frame_id-last_seen[k]>15:continue
			if positions[k].distance_to(positions[id])<=2.6 and not blocked(positions[id],positions[k]):
				if a.killer and helper.uid!=a.killer:
					helper.defend[a.killer]=frame_id+900
				assisted=true
				break
		a.help=a.help+1 if assisted else 0
		if a.help>=120:
			a.killer=0
			health[id]=35
			a.down=0
			a.help=0
		return Vector2.ZERO
	if a.lock-frame_id<24:a.energy=minf(100,a.energy+19*dt)
	if a.roll>frame_id:return a.dash*dt*14
	if a.hurt>frame_id:return a.push*dt*(a.hurt-frame_id)*.27
	return step

@rpc("any_peer","call_remote","reliable")
func resume(key:String):
	var id=multiplayer.get_remote_sender_id()
	if not server or not duel or not avatar.has(id) or tickets.has(id):return
	if key!="":
		if not sleepers.has(key):
			peer.disconnect_peer(id)
			return
		var ghost=sleepers[key][1]
		for store in [positions,health,avatar,ready_at]:store[id]=store[ghost]
		avatar[id].offline=false
		leave(ghost)
		sleepers.erase(key)
	var tag=Crypto.new().generate_random_bytes(16).hex_encode()
	tickets[id]=tag
	assigned.rpc_id(id,tag)

@rpc("authority","call_remote","reliable")
func assigned(tag:String):
	ticket=tag

func allied(a,b):
	return avatar[a].team!=0 and avatar[a].team==avatar[b].team

func sparring(a,b):
	var x=avatar[a]
	var y=avatar[b]
	return x.spar==y.uid and y.spar==x.uid and mini(x.duel_end,y.duel_end)>frame_id

@rpc("any_peer","call_remote","reliable")
func propose(other:int,kind:int):
	negotiate(multiplayer.get_remote_sender_id(),other,kind)

func negotiate(id,other,kind):
	if not server or not duel or not avatar.has(id):return
	var a=avatar[id]
	if a.guardian or a.down or a.combat>frame_id or a.offline:return
	if kind==0:
		a.team=0
		a.spar=0
		a.offer=0
		return
	if kind not in [1,2] or id==other or not avatar.has(other):return
	var b=avatar[other]
	if b.guardian or b.offline or b.down or b.combat>frame_id or positions[id].distance_to(positions[other])>8 or blocked(positions[id],positions[other]):return
	if kind==1 and a.team and b.team:return
	if b.offer==a.uid and b.kind==kind and b.until>frame_id:
		if kind==1:
			if not a.team and not b.team:
				team_serial+=1
				a.team=team_serial
			a.team=maxi(a.team,b.team)
			b.team=a.team
		else:
			a.spar=b.uid
			b.spar=a.uid
			a.duel_end=frame_id+3600
			b.duel_end=a.duel_end
		a.offer=0
		b.offer=0
	else:
		a.offer=b.uid
		a.kind=kind
		a.until=frame_id+600



func pack_mate(id):
	var result=0
	var nearest=10.
	for other in avatar:
		var a=avatar[other]
		if other==id or not a.wolf or a.offline or a.down or health[other]<=1:continue
		var d=positions[id].distance_to(positions[other])
		if d>nearest or blocked(positions[id],positions[other]):continue
		if d==nearest and result and a.uid>avatar[result].uid:continue
		nearest=d
		result=other
	return result

@rpc("any_peer","call_remote","reliable")
func change_form():
	choose_form(multiplayer.get_remote_sender_id())

func choose_form(id):
	if not server or not duel or not avatar.has(id):return
	var a=avatar[id]
	if a.guardian or a.down or a.offline or a.combat>frame_id or a.lock>frame_id or a.duel_end>frame_id or a.red>frame_id:return
	if positions[id].distance_squared_to(Vector2(0,12))>10.:return
	a.wolf=not a.wolf
	a.lock=frame_id+60

func finish_role(id):
	var a=avatar[id]
	if a.guardian:
		a.guardian=0
		a.next_role=frame_id+3600

@rpc("any_peer","call_remote","reliable")
func volunteer(accept:bool):
	role(multiplayer.get_remote_sender_id(),accept)

func role(id,accept):
	if not server or not duel or not avatar.has(id):return
	var a=avatar[id]
	if not accept:
		finish_role(id)
		return
	if a.wolf or a.team or a.down or a.offline or a.energy<25 or a.red>frame_id:return
	if a.combat>frame_id or a.duel_end>frame_id or a.next_role>frame_id:return
	if positions[id].distance_to(Vector2(0,12))>3:return
	for other in avatar.values():
		if other.guardian>frame_id:return
	cancel_trade(id)
	a.offer=0
	a.energy-=25
	a.guardian=frame_id+2700

func cancel_trade(id):
	var a=avatar[id]
	a.trade=0
	a.deadline=0
	for b in avatar.values():
		if b.trade==a.uid:
			b.trade=0
			b.deadline=0

var trade_message=""
var trade_until=0

func trade_senders():
	var senders={}
	for b in avatar.values():
		if b.trade and b.deadline>frame_id:senders[b.trade]=b.uid
	return senders

func private_items(id,senders=null):
	var a=avatar[id]
	if senders==null:senders=trade_senders()
	var sender=senders.get(a.uid,0)
	
	return PackedInt32Array([a.ore,a.herb,a.trade,a.deadline,sender])

@rpc("authority","call_remote","reliable")
func receipt(text:String):
	trade_message=text
	trade_until=Time.get_ticks_msec()+2600

func tell(id,text):
	if is_inside_tree() and id>1 and id in multiplayer.get_peers():receipt.rpc_id(id,text)

@rpc("any_peer","call_remote","reliable")
func bargain(other:int,action:int):
	var id=multiplayer.get_remote_sender_id()
	var result=exchange(id,other,action)
	if result:tell(id,result)

func exchange(id,other,action):
	if not server or not duel or not avatar.has(id):return ""
	var a=avatar[id]
	if action==0:
		for peer_id in avatar:
			var x=avatar[peer_id]
			if x.trade==a.uid or x.uid==a.trade:tell(peer_id,"对方已取消交易")
		cancel_trade(id)
		return "已取消交易"
	if id==other or not avatar.has(other):return "附近没有可交易对象"
	var b=avatar[other]
	for x in [a,b]:
		if x.down or x.offline or x.guardian or x.combat>frame_id:return "离线、战斗或特殊状态无法交易"
	if positions[id].distance_to(positions[other])>3.5 or blocked(positions[id],positions[other]):return "距离太远或存在遮挡"
	if action==1:
		if a.ore<=0:return "矿石不足"
		if b.trade or a.trade:return "请先处理当前交易"
		for offer in avatar.values():
			if offer.trade in [a.uid,b.uid] and offer.deadline>frame_id:return "已有待确认交易"
		a.trade=b.uid
		a.deadline=frame_id+600
		tell(other,"收到交易请求，H 接受，J 拒绝")
		return "已发出，等待确认"
	if action==2:
		if b.trade!=a.uid or b.deadline<=frame_id:return "交易已结束"
		if b.ore<=0 or a.herb<=0:return "物资不足"
		b.ore-=1
		a.ore+=1
		b.herb+=1
		a.herb-=1
		cancel_trade(id)
		cancel_trade(other)
		tell(other,"成交  矿石 −1  草药 +1")
		return "成交  草药 −1  矿石 +1"
	return ""

