extends Node3D
var rng=RandomNumberGenerator.new()
const CELL_SIZE=12.0
var full_batches=[]
var patches=[]
func strip(st,p,axis,wide,height,reach,bend,c1,c2,leaf=false):
 var side=Vector3(axis.z,0,-axis.x)
 var last=[]
 for j in 6:
  var t=j/5.
  var mid=p+axis*reach*t*t+Vector3.UP*height*(t-bend*t*t)
  var w=wide*(sin(t*PI)*.97+.027 if leaf else (.03+.96*(1.-t)*(.57+t)))
  var row=[mid-side*w,mid+Vector3.UP*w*.31,mid+side*w]
  if j>0:
   for k in 2:
    for idx in [0,1,2,1,3,2]:
     var col=c1.lerp(c2,pow(max(0.,t if idx>=2 else t-.2),1.35))
     st.set_color(col*(1.12 if (idx%2+k)==1 else .96))
     st.add_vertex((last if idx<2 else row)[k+idx%2])
  last=row
func plant(kind):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in (13 if kind==0 else 9):
  var d=Vector3.FORWARD.rotated(Vector3.UP,i*2.4)
  var h=rng.randf_range(.21,.58)
  var leaf=kind!=0
  var tip=Color(.226,.423,.044) if not leaf else Color(.067,.31,.088)
  strip(st,d*.052,d,.018 if not leaf else .056,h,h*rng.randf_range(.28,.86),rng.randf_range(.12,.52),Color(.013,.064,.022),tip*rng.randf_range(.61,1.34),leaf)
 if kind>1:
  for k in 3:
   var base=Vector3(.1*sin(k*2.3),0,.12*cos(k*2.3))
   var h=rng.randf_range(.34,.61)
   strip(st,base,Vector3.RIGHT,.009,h,0,0,Color(.022,.069,.017),Color(.083,.225,.034))
   for i in 7:
    var d=Vector3.FORWARD.rotated(Vector3.UP,i*TAU/7)
    strip(st,base+Vector3.UP*h,d,.024,.052,.084,.52,Color(1,.52,.021),[Color(.92,.79,.41),Color(.62,.35,.96),Color(.95,.49,.57)][kind-2],true)
 st.index()
 var m=ShaderMaterial.new()
 m.shader=load("res://botany.gdshader")
 st.set_material(m)
 return st.commit()
func _ready():
 rng.seed=348
 var samples=[[],[],[],[],[]]
 for i in 22400:
  var x=rng.randf_range(-42.,42.)
  var z=rng.randf_range(14.08,17.31)
  if abs(x)<3.37:continue
  var bank=0 if i%2==0 else 102
  if i>14600:
   z=rng.randf_range(-19.,4.1)
   if abs(x-6)<1.9 or abs(z)<3.25 or abs(z+14)<3.73:continue
   if z>0 and abs(x)<16.5:continue
  var mass=sin(x*1.42+sin(z*1.3))+cos(z*3.-x*.49)
  if mass<-.88 and rng.randf()<.58:continue
  var y=-.112-max(0.,z-16.82)*.58
  if z>14:y-=max(0.,16.-z)*.003
  var k=0
  if rng.randf()<.17:k=1
  if mass>.61 and rng.randf()<.145:k=2+int(abs(floor(x*.41+sin(z))))%3
  samples[k].append([Vector3(x,y,z if bank==0 else 102-z),rng.randf_range(.53,1.17)*(.98+.24*mass)*(.62 if z<5 else 1.)])
 for i in 4800:
  var bank=0 if (i/4)%2==0 else 102
  var x=rng.randf_range(-66.,66.)
  var z=[-10.36,-5.32,4.39,13.97][i%4]+rng.randf_range(-.28,.28)
  if abs(x)<3.45 or abs(x-6)<2.3 or (abs(x)<17 and z>3 and z<6):continue
  var group=sin(x*.76+z)+.53*sin(x*3.77)
  if group<-.31:continue
  var scale0=rng.randf_range(.24,.64)*(.81+.22*group)
  samples[0 if i%6 else 2+i%5%3].append([Vector3(x,-.027,z if bank==0 else 102-z),scale0])
 for i in 4600:
  var x=rng.randf_range(43.25,64.98)
  var z=rng.randf_range(10.92,15.91) if i<2370 else rng.randf_range(.86,4.54)
  if z<5 and x<46.64:continue
  if z<5 and x>62.58:continue
  if z>11.22 and z<12.61 and (abs(x-48.7)<1.4 or abs(x-59.7)<1.4):continue
  var clump=sin(x*1.74+sin(z*2.19))+cos(z*3.8-x*.92)
  if clump<-.82 and rng.randf()<.82:continue
  var sc=rng.randf_range(.41,1.07)*(.83+.19*clump)
  var k=1 if rng.randf()<.18 else 0
  if clump>.6 and rng.randf()<.19:k=2+int(abs(floor(x*.41-z*.11)))%3
  samples[k].append([Vector3(x,-.103,z),sc])
 for k in 5:
  var mesh=plant(k)
  var groups={}
  var whole=make_batch(mesh,samples[k].size())
  full_batches.append(whole)
  for j in samples[k].size():
   var a=samples[k][j]
   var pose=Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*a[1]),a[0])
   var tint=Color(rng.randf_range(.7,1.18),rng.randf_range(.77,1.13),1)
   whole.multimesh.set_instance_transform(j,pose)
   whole.multimesh.set_instance_custom_data(j,tint)
   var cell=Vector2i(floori(a[0].x/CELL_SIZE),floori(a[0].z/CELL_SIZE))
   if not groups.has(cell):groups[cell]=[]
   groups[cell].append([pose,tint])
  # Group by location, not source order (which alternates banks and ends in the east garden).
  for plants in groups.values():
   var patch=make_batch(mesh,plants.size())
   patch.hide()
   for j in plants.size():
    patch.multimesh.set_instance_transform(j,plants[j][0])
    patch.multimesh.set_instance_custom_data(j,plants[j][1])
   patches.append(patch)

func make_batch(mesh,count):
 var batch=MultiMeshInstance3D.new()
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.use_custom_data=true
 mm.mesh=mesh
 mm.instance_count=count
 batch.multimesh=mm
 batch.layers=2
 batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(batch)
 return batch

func apply_quality(level):
 # In original quality use just the five full batches, without a distance cutoff.
 var cutoff=[18.,34.,0.][level]
 for batch in full_batches:
  batch.visible=level==2
  batch.multimesh.mesh.surface_get_material(0).set_shader_parameter("fade_end",cutoff)
 for patch in patches:
  patch.visible=level!=2
  # The engine tests distance to the patch center, while the shader fades individual plants.
  patch.visibility_range_end=cutoff+CELL_SIZE*.75+1.
