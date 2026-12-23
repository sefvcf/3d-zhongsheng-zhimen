extends Node3D
var units=[]
var hp=100
var delay=0.
var safe=0.
var defeated=0
var cleared=false
var pulse=0.
var reticle=Label.new()
var info=Label.new()
func orb(parent,pos,size,color,bright=false):
 var o=MeshInstance3D.new()
 o.mesh=SphereMesh.new()
 o.scale=size
 o.position=pos
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(color)
 if bright:
  m.emission_enabled=true
  m.emission=Color(color)*2
 o.material_override=m
 parent.add_child(o)
 return o
func spawn(pos,big):
 var n=Node3D.new()
 add_child(n)
 n.position=pos
 var scale_factor=2.25 if big else 1.
 n.scale=Vector3.ONE*scale_factor
 var hue="bd492b" if big else "13675a"
 orb(n,Vector3(0,.72,0),Vector3(1.64,.73,1.48),hue)
 orb(n,Vector3(0,.68,-.47),Vector3(1.35,.5,.62),"102339")
 for s in [-1,1]:
  orb(n,Vector3(s*.225,.76,-.77),Vector3(.16,.155,.09),"ffda64",true)
  orb(n,Vector3(s*.74,.55,.03),Vector3(.36,.32,.57),"253748")
  orb(n,Vector3(s*.44,1.29,0),Vector3(.29,.48,.32),"d7af6a").rotation.z=-s*.53
 for j in range(8):
  var a=j*PI*.25
  orb(n,Vector3(cos(a)*.39,1.39,sin(a)*.39),Vector3(.34,.15,.62),("fb923d" if big else "8ac949")).rotation.y=-a+PI/2
 orb(n,Vector3(0,1.6,0),Vector3(.35,.31,.35),"ffcb58",true)
 var label=Label3D.new()
 label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 label.position.y=2.24
 label.pixel_size=.006
 label.font_size=36
 label.visibility_range_end=34
 n.add_child(label)
 var life=240 if big else 60
 units.append({"node":n,"home":pos,"hp":life,"max":life,"timer":0.,"cd":1.,"label":label,"boss":big})
func _ready():
 for pos in [Vector3(-14,0,-63),Vector3(-22,0,-68),Vector3(-18,0,-76),Vector3(26,0,-86),Vector3(34,0,-89),Vector3(29,0,-96),Vector3(-25,0,-108)]:
  spawn(pos,false)
 spawn(Vector3(5,0,-125),true)
 add_child(reticle)
 reticle.text="＋"
 reticle.add_theme_font_size_override("font_size",24)
 reticle.add_theme_constant_override("outline_size",5)
 add_child(info)
 info.position=Vector2(24,64)
 info.add_theme_constant_override("outline_size",6)
 info.add_theme_font_size_override("font_size",20)
func fire(cam):
 if delay>0:return
 delay=.28
 var start=cam.global_position
 var ray=-cam.global_basis.z
 var reach=34.
 var victim=null
 for e in units:
  if e.hp<=0:continue
  var d=e.node.position+Vector3.UP*(1.55 if e.boss else .84)-start
  var l=ray.dot(d)
  if l>0 and l<reach and d.cross(ray).length()<(2.52 if e.boss else 1.19):
   reach=l
   victim=e
 if victim!=null:
  victim.hp-=20
  victim.cd=maxf(.18,victim.cd)
  if victim.hp<=0:
   victim.node.hide()
   victim.timer=18.
   defeated+=1
   if victim.boss:cleared=true
 var end=start+ray*reach
 var src=start+cam.global_basis.x*.29-Vector3.UP*.27
 var beam=orb(self,(src+end)*.5,Vector3(.064,.032,src.distance_to(end)),"4effd6",true)
 beam.look_at(end)
 var tween=create_tween()
 tween.tween_property(beam,"scale:x",.001,.12)
 tween.tween_callback(beam.queue_free)
func tick(dt,p,cam,aim):
 pulse+=dt
 delay-=dt
 safe-=dt
 var active=p.position.z< -31
 reticle.visible=active and aim
 reticle.position=get_viewport().get_visible_rect().size/2-reticle.size/2
 info.visible=aim
 info.text="出城  ·  沿客栈右侧石路穿过山门     Shift 奔跑"
 if active:
  info.text="风禾原     生命 %d / 100     击败 %d     左键 灵击    Shift 奔跑    %s"%[hp,defeated,"首领已击败" if cleared else "原野深处有首领"]
  if aim and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):fire(cam)
 for e in units:
  var n=e.node
  if e.hp<=0:
   e.timer-=dt
   if e.timer<=0 and not e.boss and p.position.distance_to(e.home)>7:
    n.position=e.home
    e.hp=e.max
    n.show()
   continue
  e.cd-=dt
  var d=p.position-n.position
  d.y=0
  var dist=d.length()
  var chase=active and dist< (25 if e.boss or e.hp<e.max else 17) and p.position.distance_to(e.home)<32
  var target=p.position if chase else e.home
  var delta=target-n.position
  delta.y=0
  if delta.length()>.04:n.look_at(n.position+delta)
  if delta.length()>(3.1 if e.boss else 1.64) or (not chase and delta.length()>.1):
   n.position+=delta.normalized()*dt*(3.85 if e.boss else 2.75)
  elif chase and e.cd<=0 and safe<=0:
   if not (get_parent().get("vitals") and get_parent().vitals.test_is_invulnerable()):hp-=24 if e.boss else 10
   safe=.65
   e.cd=1.4
   if hp<=0:
    hp=100
    p.position=Vector3(6,.2,-20)
    safe=3.
  n.position.y=.19+.13*sin(pulse*3.2+e.home.x)
  e.label.text=("赤冠灵主" if e.boss else "苔灵")+"  "+str(e.hp)
  e.label.modulate=Color("ffad7d") if chase else Color.WHITE
 if not active:hp=100
