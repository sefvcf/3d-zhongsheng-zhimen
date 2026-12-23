extends RefCounted
const SPEED=7.7
const GRAVITY=22.
var pending=0.
var grace=0.
var flight=false
var land=0.
var air=0.
var impact=0.
var snap=-1.

func reset(body):
 if snap>=0.:body.floor_snap_length=snap
 pending=0.
 grace=0.
 flight=false
 land=0.
 air=0.
 impact=0.

func request():
 pending=.115

func move(body,dt,blocked=false):
 if snap<0.:snap=body.floor_snap_length
 land=maxf(0.,land-dt)
 if blocked:pending=0.
 var grounded=body.is_on_floor()
 if grounded:grace=.085
 else:grace=maxf(0.,grace-dt)
 if pending>0 and grace>0 and not flight:
  body.velocity.y=SPEED
  flight=true
  pending=0.
  grace=0.
  land=0.
 else:
  body.velocity.y=-2. if grounded else maxf(-46.,body.velocity.y-GRAVITY*dt)
 pending=maxf(0.,pending-dt)
 body.floor_snap_length=0. if flight else snap
 var falling=body.velocity.y
 body.move_and_slide()
 if body.is_on_ceiling():body.velocity.y=minf(body.velocity.y,0.)
 if body.is_on_floor():
  if not grounded and falling < -3.:
   land=.21
   impact=clampf(-falling/8.,.3,1.)
  flight=false
  body.floor_snap_length=snap
 air=move_toward(air,1. if flight or not body.is_on_floor() and falling < -3. else 0.,dt*14.)

func compression():
 return impact*sin(PI*land/.21)

static func hints(ui):
 for label in ui._hints_panel.find_children("*","Label",true,false):
  if "空格" in label.text:label.text=label.text.replace("空格  闪避","空格 跳跃   Alt 闪避").replace("左键  齐射","左键 剑击")
  elif "WASD" in label.text:label.text=label.text.replace("WASD  移动","WASD 移动   空格 跳跃")

