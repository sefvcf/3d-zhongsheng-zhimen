extends RefCounted
# Sword follows the right palm. The ribbon samples the actual blade in world space.
var model:Node3D
var ribbon:MeshInstance3D
var geo=ImmediateMesh.new()
var history=[]
var voice=[]
var strength=0.
var last_stage=0
var prev=0.
var prev_angle=-1.
var holding=0.

func setup(body):
 model=preload("res://JinYan.glb").instantiate()
 body.add_child(model)
 model.hide()
 ribbon=MeshInstance3D.new()
 body.add_child(ribbon)
 ribbon.top_level=true
 ribbon.global_transform=Transform3D.IDENTITY
 ribbon.mesh=geo
 ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var m=StandardMaterial3D.new()
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.vertex_color_use_as_albedo=true
 m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 ribbon.material_override=m
 for i in 3:
  var a=AudioStreamPlayer3D.new()
  body.add_child(a)
  a.unit_size=6.
  a.volume_db=-8.
  a.stream=sample(i)
  voice.append(a)

func sample(kind):
 var clip=AudioStreamWAV.new()
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 clip.mix_rate=22050
 var data=PackedByteArray()
 var count=8400
 data.resize(2*count)
 var rng=RandomNumberGenerator.new()
 rng.seed=323+kind
 var air=0.
 var soft=0.
 for i in count:
  var x=i/22050.
  var z=rng.randf_range(-1.,1.)
  air=lerpf(air,z,.32)
  soft=lerpf(soft,air,.07)
  var value=0.
  if kind==0:
   var shape=exp(-pow((x-.074)/.048,2.))
   value=shape*((air-soft)*.94+.08*sin(TAU*x*(620.-870.*x)))
  else:
   var bass=96. if kind==1 else 68.
   value=.56*sin(TAU*(bass*x+2.*(1.-exp(-x*55.))))*exp(-x*19.)
   value+=.5*z*exp(-x*90.)+.21*sin(TAU*1271.*x)*exp(-x*26.)+.12*sin(TAU*2188.*x)*exp(-x*24.)
  data.encode_s16(2*i,int(31500.*clampf(value,-.98,.98)*smoothstep(0.,.002,x)))
 clip.data=data
 return clip

func stop():
 holding=0.
 strength=0.
 history.clear()
 if model:
  model.hide()
  geo.clear_surfaces()

func paint(f,dt,hand,dir,u):
 if f.active:
  if f.stage!=last_stage or u<prev:
   history.clear()
   voice[0].pitch_scale=[1.,1.04,1.19,.78][f.stage]
   voice[0].play()
  last_stage=f.stage
  holding=.17
 else:
  holding=maxf(0.,holding-dt)
  last_stage=0
 prev=u
 strength=move_toward(strength,1. if holding>0 else 0.,dt*14.)
 model.visible=strength>.001
 if not model.visible:
  history.clear()
  geo.clear_surfaces()
  return
 var basis=Basis.looking_at(dir.normalized(),Vector3.UP)
 var pivot=hand*Vector3(-.012,-.056,-.016)
 var size=.68*strength
 model.transform=Transform3D(basis.scaled(Vector3.ONE*size),pivot+dir*.23*size)
 if f.active and u>.14 and u<.71 and (f.freeze<=0 or prev_angle!=u):
  prev_angle=u
  history.push_front([model.to_global(Vector3(0,0,-.26)),model.to_global(Vector3(0,0,-1.59))])
  if history.size()>7:history.pop_back()
 elif f.freeze<=0 and history:history.pop_back()
 geo.clear_surfaces()
 if history.size()<2:return
 geo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in range(1,history.size()):
  for lane in 2:
   for k in [0,1,3,0,3,2]:
    var j=i-1+(k>>1)
    var outer=(k&1)==1
    var pos=history[j][0].lerp(history[j][1],1. if outer else (.963 if lane else 0.))
    var fade=(1.-float(j)/history.size())*strength
    var color=Color(1.8,1.34,.6,.78*fade) if lane else Color(1.22,.59,.13,(.46 if outer else .0)*fade)
    geo.surface_set_color(color)
    geo.surface_add_vertex(pos)
 geo.surface_end()

