extends RefCounted
var rig:Skeleton3D
var bones={}
var clock=0.
var hand=0.
var stage=0
var age=0.
var duration=0.
var buffer=0.
var window=0.
var landed=false
var facing=Vector3.FORWARD
var active=false

func bind(body):
 rig=body.get_node("Rig")
 for i in rig.get_bone_count():bones[rig.get_bone_name(i)]=i

func cancel():
 if active or edge.holding>0:edge.stop()
 freeze=0.
 active=false
 window=0.
 buffer=0.
 stage=0

func press():
 buffer=.25

func tick(g,dt,blocked):
 impact=maxf(0.,impact-dt)
 if blocked or g.hp<=0 or g.hurt>0 or g.dodge>0 or g.conduct.id!="" or g.weave.kind!="" or g.weave.brace>0:
  cancel()
  return
 if freeze>0:
  freeze=maxf(0.,freeze-dt)
  return
 window=maxf(0.,window-dt)
 if buffer>0 and not active and g.cast<=0:
  stage=stage%3+1 if window>0 else 1
  duration=[0.,.36,.41,.57][stage]
  age=0.
  active=true
  buffer=0.
  landed=false
  g.arts.last_spell=""
  g.gesture=0.
 buffer=maxf(0.,buffer-dt)
 if not active:return
 age+=dt
 if not landed and age>=duration*.42:
  landed=true
  facing=Basis(Vector3.UP,g.hero.rotation.y)*Vector3.FORWARD
  var candidate=null
  var best=100.
  for enemy in g.pack:
   if enemy.hp<=0 or not enemy.node.visible:continue
   var d=enemy.node.position-g.player.position
   if absf(d.y)>1.35:continue
   d.y=0
   var dist=d.length()
   var alignment=facing.dot(d.normalized())
   if alignment<(.63 if stage==3 else .28) or dist>(3.02 if enemy.boss else 2.5)+(.22 if stage==3 else 0.):continue
   var score=dist+1.5*(1.-alignment)
   if score>=best or not g.clear_line(g.player.position+Vector3.UP,enemy.node.position+Vector3.UP):continue
   best=score
   candidate=enemy
  if candidate:
   var amount=maxi(1,roundi(g.vitals.stats.attack*[0.,.48,.54,.79][stage]))
   g.hit_target(candidate,amount)
   freeze=.075 if stage==3 else .039
   impact=.145 if stage==3 else .086
   if edge.model:edge.voice[2 if stage==3 else 1].play()
   if stage==3 and not candidate.boss and candidate.hp>0:
    candidate.phase=0
    candidate.cd=maxf(.52,candidate.cd)
    candidate.root_time=maxf(.18,candidate.root_time)
    candidate.punch_push=facing*.75
   g.spark(candidate.node.position+Vector3.UP*1.24-facing*.69,Color("ffdda0"))
 if age>=duration:
  active=false
  window=.39

func rot(name,x,y,z,t):
 var i=bones[name]
 var target=Quaternion.from_euler(Vector3(x,y,z))
 rig.set_bone_pose_rotation(i,rig.get_bone_pose_rotation(i).slerp(target,t))

var edge=preload("res://runtime/edge30.gd").new()
var freeze=0.
var impact=0.
var velocity=Vector3.ZERO
var turn_rate=0.
var last_yaw=0.
var cloth=Vector3.ZERO
var cloth_speed=Vector3.ZERO
var airborne=0.
var rise=0.
var landing=0.
var gait=0.
var drop=0.
var spell_type=""
var yaw_sampled=false
var local_motion=false

func drive(local,yaw,dt,cast_dip,kind):
 if not edge.model:edge.setup(rig.get_parent())
 local_motion=true
 velocity=velocity.lerp(local,1.-exp(-dt*15.))
 if yaw_sampled:turn_rate=lerpf(turn_rate,clampf(angle_difference(last_yaw,yaw)/dt,-6.,6.),1.-exp(-dt*12.))
 last_yaw=yaw
 yaw_sampled=true
 drop=cast_dip
 spell_type=kind

func animate(dt,pace,moving,roll,flinch,special,guard=false):
 clock+=dt
 var v=velocity if local_motion else Vector3.FORWARD*pace*7.
 var speed=v.length()
 var walk=smoothstep(.06,2.6,speed)*(1.-roll)*(1.-airborne)
 var run=smoothstep(4.,14.,speed)
 var stride_rate=lerpf(7.7,15.7,smoothstep(2.2,17.,speed))
 gait=fmod(gait+dt*stride_rate*minf(1.,speed/1.8),TAU)
 var axis=v.normalized()
 var fw=-axis.z
 var lateral=axis.x
 var sway=sin(gait)*walk
 var bob=cos(gait*2.)*walk
 var t=1.-exp(-dt*24.)
 var u=clampf(age/maxf(duration,.01),0.,1.) if active else 0.
 var a=1.-exp(-dt*(48. if active else 23.))
 var wind=smoothstep(0.,.20,u)
 var cut=smoothstep(.20,.60,u)
 var recover=smoothstep(.63,1.,u)
 var weight=wind*(1.-recover)
 var signum=-1. if stage==2 else 1.
 var sweep=(cut*2.-1.)*signum
 var heavy=stage==3
 var twist=(.42 if heavy else .82)*sweep*weight
 var crouch=landing*.79+airborne*.32+roll*.72+drop*1.7+(.29 if heavy else .16)*weight+.18*flinch
 var casting=minf(1.,(special[0].length()+special[1].length())*.65)
 var pelvis=rig.get_bone_rest(bones.pelvis).origin
 pelvis.x+=.035*sway-.075*twist
 pelvis.y+=bob*(.022+.024*run)-.235*crouch-.038*walk-.056*sway*sway*(1.-run*.48)+.005*sin(clock*2.8)
 pelvis.z+=.044*sway*lateral-.18*cut*weight+.07*(1.-cut)*weight-.12*roll
 rig.set_bone_pose_position(bones.pelvis,rig.get_bone_pose_position(bones.pelvis).lerp(pelvis,t))
 rot("pelvis",0.,twist*.26-.14*sway*fw,.053*sway,t)
 rot("spine",-.21*run*walk-.40*roll-.16*landing-.14*airborne*rise+.16*flinch-.09*casting,twist*.39+.14*sway*fw,-.12*lateral*walk,t)
 rot("chest",.024*sin(clock*2.9)-.06*walk-.36*weight*cut,twist*.35+.16*sway*fw,-.08*sway-.21*twist,t)
 rot("neck",.08*run*walk+.15*roll,-twist*.28,-.045*sway,t)
 rot("head",.07*walk+.09*casting,-twist*.52-.14*sway*fw-.032*turn_rate,.06*sway,t)
 # A damped follower for the loose hair, waist ties and robe hem.
 var wanted=Vector3(-.41*walk*(.55+run*.54)*fw-.24*roll-.17*weight-.26*airborne+.15*landing+.06*bob,.105*turn_rate+.36*twist,.19*sway-.42*lateral*walk)
 cloth_speed+=((wanted-cloth)*103.-cloth_speed*14.)*dt
 cloth+=cloth_speed*dt
 for j in 3:
  var lag=cloth-cloth_speed*(.012+j*.023)
  rot("hair.0"+str(j+1),lag.x*(.88-.16*j)-.025+.04*sin(clock*3.-j),lag.y*.43,lag.z*.57-lag.y*.27,t)
 rot("sash.front",.22*walk+.18*crouch+.13*bob,.1*twist,cloth.z*.72,t)
 rot("sash.red",cloth.x*1.3-.12*roll,-cloth.y,cloth.z,t)
 hand=lerpf(hand,1. if active or guard else .035,t)
 for side in [-1,1]:
  var suffix=".L" if side>0 else ".R"
  var step=sway*side
  var foot=pow(maxf(0.,cos(gait)*side),1.3)*walk
  var hip=airborne*(.21+.37*side+.14*rise)+step*(.43+.24*run)*fw+foot*(.27+.29*run)+crouch*.71+side*twist*.23+side*.31*weight
  var knee=-airborne*(.48+.15*side)-.06-.89*crouch-foot*(.65+.66*run)
  rot("thigh"+suffix,hip,-.075*side-.08*step,lateral*step*.49-side*(.038+.13*weight+.21*roll),t)
  rot("shin"+suffix,knee,0.,0.,t)
  rot("foot"+suffix,-hip*.68-knee*.51-.21*foot,-side*.08,0.,t)
  rot("toe"+suffix,-.26*foot,0.,0.,t)
  # Skirt bones inherit the thigh. Counter-rotate to keep the split hem from kicking through the torso.
  rot("skirt"+suffix,-.048*hip+.035*foot+.025*bob+.05*cloth.x,cloth.y*.17,-side*.035*walk-.06*cloth.z,t)
  var spell=special[0 if side>0 else 1]
  var lift=-step*(.41+.27*run)*fw-.22*run*walk+.04+.66*roll+.31*flinch
  var bend=.16+walk*(.27+.76*run)+.16*foot+.44*flinch
  var spread=-side*(airborne*(.64-.17*rise)+.095+.13*walk+.4*roll)
  var yaw_arm=side*.14
  var wrist=.0
  if casting>.001:
   lift=lerpf(lift,spell.x*.83,casting)
   bend=lerpf(bend,.24+.43*absf(sin(clock*3.+side)) if spell_type in ["wood","water"] else .33,casting)
   spread-=spell.y*.76
   wrist=.24*sin(clock*3.5+side)*casting
  if active:
   var mask=smoothstep(0.,.13,u)*(1.-smoothstep(.72,1.,u))
   if side<0:
    lift=lerpf(lift,lerpf(2.38,.65,cut) if heavy else 1.19+.24*signum*(1.-2.*cut),mask)
    yaw_arm=lerpf(yaw_arm,sweep*(.20 if heavy else .52),mask)
    bend=lerpf(bend,.22+.49*absf(sweep),mask)
    spread=lerpf(spread,.18-.30*sweep,mask)
    wrist=(.32-.54*cut)*mask
   else:
    lift=lerpf(lift,.56-.55*cut,mask)
    bend=lerpf(bend,1.01-.66*cut,mask)
    spread-=.43*mask
  rot("clavicle"+suffix,0.,-.08*side*lift,-.065*side*lift,t)
  rot("upper_arm"+suffix,lift,yaw_arm,spread,a)
  rot("forearm"+suffix,bend,0.,side*.065,a)
  rot("hand"+suffix,wrist,.15*spell.y,.09*side*casting,a)
  var grip=hand if side<0 or guard else .05
  for finger in ["index","middle","ring","little","thumb"]:
   for k in 3:
    var angle=grip*([.16,.31,.28][k] if finger=="thumb" else [.75,1.03,.55][k])
    rig.set_bone_pose_rotation(bones[finger+".0"+str(k+1)+suffix],Quaternion(Vector3.BACK,angle*side*(-1. if finger=="thumb" else 1.)))
 if edge.model:
  var yaw_edge=lerpf(-1.37,1.31,cut)*signum if not heavy else .17*sweep
  var elev=lerpf(1.15,-.89,cut) if heavy else .12-.34*sweep
  var dir=Basis(Vector3.UP,yaw_edge)*Vector3(0,sin(elev),-cos(elev))
  dir=Vector3(.54,-.64,-.55).normalized().slerp(dir,smoothstep(0.,.15,u)*(1.-recover)).normalized()
  edge.paint(self,dt,rig.get_bone_global_pose(bones["hand.R"]),dir,u)

