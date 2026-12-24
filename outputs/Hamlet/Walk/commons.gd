extends Node3D
const CENTERS=[Vector2(-285,907),Vector2(264,1130),Vector2(-92,1430)]
var rng=RandomNumberGenerator.new()
var tuft:Mesh
var cells={}
func bed(x,d):
 var q=x+285.
 var center=1041.+9.*sin(q*.071)+3.4*sin(q*.153)
 var width=14.+5.*cos(q*.079)+3.*sin(q*.128)
 return maxf(absf(d-center)-width,absf(q)-92.)
var water:ShaderMaterial
var rings=PackedVector4Array()
var previous=Vector2.INF
var timer=0.
var step_side=1.
func wake(pos,dt):
 if rings.is_empty():return
 var here=Vector2(pos.x,pos.z)
 var wet=pos.y<-.071 and ((absf(pos.x+285)<108 and absf(pos.z+1041)<44) or pool_depth(pos.x,-pos.z)>.01)
 if not wet and timer<=0:return
 for i in 7:
  var r=rings[i]
  r.z+=dt
  rings[i]=r
 if wet:
  timer=1.8
  if previous.distance_to(here)>.78:
   var d=here-previous
   var step=here
   if d.length()<3.:
    step+=d.normalized().orthogonal()*.17*step_side
   step_side=-step_side
   for i in range(6,0,-1):rings[i]=rings[i-1]
   rings[0]=Vector4(step.x,step.y,0.,clampf((-.055-pos.y)*5.,.33,1.))
   previous=here
 else:
  previous=Vector2.INF
  timer-=dt
 water.set_shader_parameter("rings",rings)
func pool_depth(x,d):
 if d<1482 or d>1532 or abs(x+92)>38:return 0.
 var a=Vector2((x+94.)/17.,(d-1502.)/10.5).length()
 var b=Vector2((x+76.)/8.,(d-1512.)/6.5).length()
 return 1.-smoothstep(.58,1.38,minf(a,b)+.11*sin(.32*x+.27*d))
func wilds():
 for item in [["OldElm",-289.,973.,.24],["SunLintel",264.,1197.,-.13]]:
  var obj=load("res://"+item[0]+".glb").instantiate()
  add_child(obj)
  obj.position=Vector3(item[1],surface(item[1],item[2])-.12,-item[2])
  obj.rotation.y=item[3]
  for part in obj.find_children("*","MeshInstance3D",true,false):
   for idx in part.mesh.get_surface_count():
    var old=part.get_active_material(idx)
    if old is StandardMaterial3D:
     var weather=ShaderMaterial.new()
     weather.shader=load("res://weathering.gdshader")
     weather.set_shader_parameter("tone",old.albedo_color)
     weather.set_shader_parameter("bark",item[0]=="OldElm")
     part.set_surface_override_material(idx,weather)
   part.create_trimesh_collision()
 var pool=MeshInstance3D.new()
 pool.mesh=PlaneMesh.new()
 pool.mesh.size=Vector2(64,44)
 pool.mesh.subdivide_width=63
 pool.mesh.subdivide_depth=43
 pool.position=Vector3(-92,-.075,-1506)
 pool.material_override=water
 pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(pool)
 var random=RandomNumberGenerator.new()
 random.seed=2032
 for i in 3:
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  for k in [2650,640,1470][i]:
   var x=random.randf_range(-24.,25.)
   var y=63.+4.2*sin(x*.31+i)+random.randfn(0,2.14)
   if i==1 and abs(x)<5.:continue
   if i==2:y+=6.+(8. if k%2 else -5.)
   var q=CENTERS[i]+Vector2(x,y)
   var h=surface(q.x,q.y)
   if h<-.035 or q.distance_to(CENTERS[i])<55.:continue
   var base=Vector3(q.x,h,-q.y)
   var head=base+Vector3(random.randf_range(-.1,.1),random.randf_range(.36,.74),0)
   var tint=Color(["fff1b0","ffbb38","b1a1ff"][i])
   if sin(x*.48+y*.64)+random.randf()>.82:tint=Color(["7794ff","ff7544","fff4f0"][i])
   var size=random.randf_range(.057,.126)
   for point in [base,head,head+Vector3.RIGHT*.012]:
    st.set_normal(Vector3.UP)
    st.set_color(Color("497430"))
    st.add_vertex(point)
   for j in 6:
    var a=TAU*j/6.+k
    var v=Vector3(cos(a),.3+.35*sin(a+k),sin(a))*size
    var w=Vector3(-sin(a),0,cos(a))*size*.36
    for point in [head,head+v*.73+w,head+v,head,head+v,head+v*.73-w]:
     st.set_normal(Vector3.UP)
     st.set_color(tint)
     st.add_vertex(point)
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  var patch=MeshInstance3D.new()
  patch.mesh=st.commit()
  patch.material_override=mat
  patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(patch)
func wetland():
 var plane=MeshInstance3D.new()
 plane.mesh=PlaneMesh.new()
 plane.mesh.size=Vector2(218,90)
 plane.mesh.subdivide_width=217
 plane.mesh.subdivide_depth=89
 plane.position=Vector3(-285,-.075,-1041)
 var mat=ShaderMaterial.new()
 var channel=Shader.new()
 var src=preload("res://rill.gdshader").code
 channel.code=src.replace("void vertex(){","""uniform vec3 intake=vec3(0.);
 void vertex(){
 vec2 offset=(MODEL_MATRIX*vec4(VERTEX,1.)).xz-intake.xy;
 VERTEX.y-=intake.z*exp(-dot(offset,offset)*.82);
 """)
 mat.shader=channel
 water=mat
 for i in 7:rings.append(Vector4(0.,0.,9.,0.))
 water.set_shader_parameter("rings",rings)
 plane.material_override=mat
 plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(plane)
 var seedling=RandomNumberGenerator.new()
 seedling.seed=447
 var peb=MultiMesh.new()
 peb.transform_format=MultiMesh.TRANSFORM_3D
 peb.use_colors=true
 peb.instance_count=3900
 var sphere=SphereMesh.new()
 sphere.radial_segments=9
 sphere.rings=4
 var stone=StandardMaterial3D.new()
 stone.vertex_color_use_as_albedo=true
 stone.roughness=.91
 sphere.material=stone
 peb.mesh=sphere
 var count=0
 var reed=SurfaceTool.new()
 reed.begin(Mesh.PRIMITIVE_TRIANGLES)
 for group in 425:
  var x=seedling.randf_range(-375,-195)
  var d=seedling.randf_range(1002,1076)
  if absf(bed(x,d))>11:continue
  for j in 44:
   var a=x+seedling.randfn(0,3)
   var b=d+seedling.randfn(0,2)
   var y=surface(a,b)
   if y>.24 or y< -.36:continue
   var origin=Vector3(a,y-.036,-b)
   if group%2==0 and absf(a+285.)>5. and y>-.18:
    for k in 7:
     var angle=k*2.4+seedling.randf()
     var axis=Vector3(cos(angle),0,sin(angle))
     var edge=axis.cross(Vector3.UP)
     var length=seedling.randf_range(.46,1.44)
     for l in [0,1,2,2,1,3,2,3,4]:
      var q=floor(l*.5)*.5
      reed.set_normal(Vector3.UP)
      reed.set_color(Color(.064+.35*q,.13+.34*q,.021+.074*q))
      reed.add_vertex(origin+axis*(.076+.52*q*q)*length+Vector3.UP*q*length*(1.-.14*q)+edge*(.036 if l%2 else -.036)*(1-q*q))
   elif count<3900:
    var w=.086+.69*pow(seedling.randf(),3)
    var basis=Basis(Vector3.UP,seedling.randf()*TAU)*Basis.from_scale(Vector3(w,.28*w,w*.74))
    peb.set_instance_transform(count,Transform3D(basis,origin))
    peb.set_instance_color(count,Color("8a8472").lerp(Color("484e49"),seedling.randf()))
    count+=1
 peb.visible_instance_count=count
 var chips=MultiMeshInstance3D.new()
 chips.multimesh=peb
 add_child(chips)
 var bank=MeshInstance3D.new()
 var leaves=ShaderMaterial.new()
 leaves.shader=load("res://sedge.gdshader")
 reed.set_material(leaves)
 bank.mesh=reed.commit()
 add_child(bank)
# Each spine is a short exposed rib, with a clear lane between ribs.
const RIBS=[
 [Vector4(-31,61,3.4,4.7),Vector4(43,53,1.72,2.86),Vector4(19,83,1.19,1.56),Vector4(-74,-12,2.64,2.45),Vector4(48,-55,2.91,4.4)],
 [Vector4(-31,61,2.65,6.4),Vector4(55,46,3.43,4.55),Vector4(-69,8,1.12,2.33),Vector4(-39,-59,2.3,3.5),Vector4(21,-85,3.51,5.6)],
 [Vector4(-31,61,1.32,3.6),Vector4(41,68,2.82,4.2),Vector4(-78,14,2.61,5.12),Vector4(69,-22,1.71,2.67),Vector4(-26,-68,1.05,2.02)]]
func swell(x,d):
 var p=Vector2(x,d)
 for i in 3:
  var local=p-CENTERS[i]
  var dist=local.length()
  if dist<55. or dist>125.:continue
  var h=0.
  for a in RIBS[i]:
   var q=(local-Vector2(a.x,a.y)).rotated(.34*sin(a.x))
   h+=a.z*pow(maxf(0.,1.-q.x*q.x/825.-q.y*q.y/525.),2.)
  return (h*1.34+.58+.34*sin(.118*x+.065*d)+.26*cos(.11*d))*smoothstep(56.,69.,dist)*(1.-smoothstep(93.,122.,dist))*smoothstep(6.,24.,bed(x,d))
 return 0.
var rock_edges=[]
var rock_shapes={}
func rock_collision(m):
 if not rock_shapes.has(m.mesh):rock_shapes[m.mesh]=m.mesh.create_trimesh_shape()
 var body=StaticBody3D.new()
 var hit=CollisionShape3D.new()
 hit.shape=rock_shapes[m.mesh]
 body.add_child(hit)
 m.add_child(body)
func crags(fir,slate,clay,physics_only=false):
 var r=RandomNumberGenerator.new()
 r.seed=79361
 var broad=null if physics_only else load("res://Camphor.glb")
 var blocks=[]
 for j in 5:blocks.append(load("res://Crag%d.glb"%j))
 for i in 3:
  for k in RIBS[i].size():
   var a=RIBS[i][k]
   var c=CENTERS[i]+Vector2(a.x,a.y)
   rock_edges.append(Vector3(c.x,c.y,a.w))
   var angle=sin(a.x)*.34
   for j in 15:
    var size=a.w*[1.,.63,.39,.32,.23,.154,.133,.1,.076,.06,.07,.069,.064,.044,.045][j]
    var rel=Vector2.ZERO
    if j>0:rel=Vector2([0.,.95,-1.06,.33,-.45][j] if j<5 else r.randf_range(-1.7,1.7),r.randf_range(-.84,.74))*a.w
    var b=c+rel.rotated(-angle)
    if b.distance_to(CENTERS[i])<57.:continue
    var rock=blocks[(j+i+k)%5].instantiate()
    add_child(rock)
    rock.position=Vector3(b.x,surface(b.x,b.y)-.08*size,-b.y)
    rock.rotation.y=-angle+r.randf_range(-.32,.32)
    rock.scale=Vector3(size,size*r.randf_range(.42,.88),size*.89)
    for m in rock.find_children("*","MeshInstance3D",true,false):
     m.material_override=clay if i==1 else slate
     if size>.76:rock_collision(m)
    if physics_only:
     for m in rock.find_children("*","MeshInstance3D",true,false):
      for body in m.get_children():
       if body is StaticBody3D:body.reparent(self,true)
     rock.free()
   for t in (0 if physics_only else 8):
    var p=c+Vector2(sin(t*4.19+k)*a.w*1.28,-a.w*(.73+.42*cos(t*1.64))).rotated(-angle)
    if p.distance_to(CENTERS[i])<55.:continue
    var chip=stones[t%3].instantiate()
    add_child(chip)
    var width=.42+.17*(t%4)
    chip.scale=Vector3(width*1.42,width*.61,width)
    chip.position=Vector3(p.x,surface(p.x,p.y)-width*.09,-p.y)
    chip.rotation.y=t*2.41
    for part in chip.find_children("*","MeshInstance3D",true,false):part.material_override=clay if i==1 else slate
   var count=[[5,2,3,4,2],[2,1,3,1,2],[3,5,2,3,4]][i][k]
   for j in count:
    var pos=c+Vector2((a.w+3.+j*3.85)*(-1 if k%2==0 else 1),r.randf_range(-4.,6.)+2.8).rotated(-angle)
    if pos.distance_to(CENTERS[i])<58. or bed(pos.x,pos.y)<5.:continue
    var pine=(j+k)%3==1 and i!=1
    var tree=Node3D.new() if physics_only else (fir if pine else broad).instantiate()
    add_child(tree)
    var scale_factor=r.randf_range(.74,1.42)*(1.12 if j==0 else .88)
    tree.position=Vector3(pos.x,surface(pos.x,pos.y)-.28,-pos.y)
    tree.rotation.y=r.randf()*TAU
    tree.scale=Vector3.ONE*scale_factor
    var trunk=StaticBody3D.new()
    add_child(trunk)
    trunk.position=tree.position+Vector3.UP*2.
    var col=CollisionShape3D.new()
    col.shape=CylinderShape3D.new()
    col.shape.radius=.31*scale_factor
    col.shape.height=4.5
    trunk.add_child(col)
    if physics_only:tree.free()
func rise(x,d):
 var u=x+38.*sin(d*.013)
 var v=d+29.*sin(x*.015)
 var ridge=pow(.5+.5*cos(u*.024+v*.007),1.7)
 var rolls=6.+4.5*sin(u*.019-v*.029)+2.7*cos(v*.054+u*.031)+1.45*sin(x*.073+d*.046)
 var h=rolls+ridge*(11.+5.*sin(v*.021))+smoothstep(405.,592.,abs(x))*27.
 var mask=1.
 for c in CENTERS:
  mask*=smoothstep(101.,195.,Vector2(x,d).distance_to(c))
 mask*=smoothstep(30.,88.,abs(x-trace(d)))
 if d<790:
  mask*=smoothstep(84.,164.,max(abs(abs(x)-405.),abs(d-432.)))
  mask*=smoothstep(34.,112.,abs(abs(x)-1.12*(d-70.)))
  mask*=smoothstep(0.,120.,d)
  mask*=max(smoothstep(232.,343.,d),smoothstep(60.,157.,abs(x)))
  mask*=smoothstep(68.,136.,Vector2(abs(x)-130,d-200).length())
 mask*=smoothstep(24.,86.,bed(x,d))
 mask*=smoothstep(51.,115.,Vector2(x-307,d-1262).length())
 mask*=smoothstep(55.,118.,Vector2(x+92,d-1556).length())
 # Fold the outer green belt into the same triangulated height field as the paths.
 var fringe=0.
 if d<620. and x< -253.:
  var vlocal=Vector2(x+405.,d-432.)
  var edge=maxf(absf(vlocal.x),absf(vlocal.y))
  var slope=smoothstep(68.,96.,edge)*(1.-smoothstep(96.,136.,edge))
  var opening=smoothstep(9.,27.,minf(absf(vlocal.x),absf(vlocal.y)))
  opening*=smoothstep(8.,26.,absf(absf(x)-1.12*(d-70.)))
  opening*=smoothstep(5.,19.,absf(d-345.)+maxf(x+308.,0.))
  fringe=slope*opening*(5.1+2.1*sin(d*.15+x*.07)+1.8*cos(x*.172-d*.13))
 return h*mask+fringe+swell(x,d)
const West=preload("res://west.gd")
func elevation(x:float,d:float)->float:
 var y=raw_ground(x,d)
 if x< -458. and x> -710. and absf(d-1200.)<65.:
  var t=smoothstep(458.,521.,-x)*(1.-smoothstep(663.,710.,-x))
  y=lerpf(y,11.+2.*sin(x*.029),t*(1.-smoothstep(9.,65.,absf(d-1200.))))
 return y
func raw_ground(x:float,d:float)->float:
 if x< -600.:
  var z=West.height(-x,d)
  if x<= -720.:return z
  return lerpf(raw_ground(-600.,d),z,smoothstep(600.,720.,-x))
 if d>1698.:return north_height(x,d)
 var extra=rise(x,d)
 if d<=720:return extra
 var m=smoothstep(720.,839.,d)
 for c in CENTERS:m*=smoothstep(112.,218.,Vector2(x,d).distance_to(c))
 var stream=abs(x-70.*sin(d*.016))
 var bank=smoothstep(28.,124.,stream)
 var base=extra+m*(bank*(8.+5.*sin(x*.023+d*.019)+4.*cos(d*.042)+2.4*sin(x*.047-d*.026)) + smoothstep(436.,580.,abs(x))*21.)
 if d>957 and d<1135 and x< -143 and x> -427:
  var r=bed(x,d)
  var channel=lerpf(-.57,.08,smoothstep(-10.,6.,r))
  return lerpf(channel,base,smoothstep(4.,48.,r))*smoothstep(99.,113.,Vector2(x+285,d-907).length())
 var depression=pool_depth(x,d)
 return lerpf(base,-.35,depression)
var heights=PackedFloat32Array()
func surface(x:float,d:float)->float:
 var u=clampf((x+2520.)/6.,0.,839.9999)
 var w=clampf((d+1722.)/6.,0.,839.9999)
 var k=int(w)*841+int(u)
 u-=floor(u)
 w-=floor(w)
 var other=heights[k+841] if w>u else heights[k+1]
 return heights[k]*(1.-maxf(u,w))+other*absf(w-u)+heights[k+842]*minf(u,w)
# Match the two terrain triangles exactly. Shear the root plane while
# keeping the stem axis vertical, even where an uphill edge meets a trail.
func root_basis(x:float,d:float,axes:Basis)->Basis:
 var u=clampf((x+2520.)/6.,0.,839.9999)
 var w=clampf((d+1722.)/6.,0.,839.9999)
 var k=int(w)*841+int(u)
 var upper=w-floorf(w)>u-floorf(u)
 var dx=(heights[k+842]-heights[k+841] if upper else heights[k+1]-heights[k])/6.
 var dz=(heights[k]-heights[k+841] if upper else heights[k+1]-heights[k+842])/6.
 axes.x.y=axes.x.x*dx+axes.x.z*dz
 axes.z.y=axes.z.x*dx+axes.z.z*dz
 return axes
var last_cell=Vector2i(9999,9999)
var stones=[preload("res://Schist0.glb"),preload("res://Schist1.glb"),preload("res://Schist2.glb")]
var occupied=[]
const FORESTS=[Vector2(-330,645),Vector2(314,817),Vector2(-334,1282)]
const TITLES=["青樟林","鹿鸣坡","北松岭"]
func winding(t:float)->float:
 return 8.*sin(t*.044)+3.*sin(t*.095)
func forest_line(x,d):
 for c in FORESTS:
  if absf(c.y-d)<120 and absf(x-c.x-winding(d-c.y))<5.:return true
 return false
func floor_scatter(scene,at,rot,size,tilt=true):
 var node=scene.instantiate()
 add_child(node)
 node.position=at
 var norm=Vector3(surface(at.x-.4,-at.z)-surface(at.x+.4,-at.z),.8,surface(at.x,-at.z+.4)-surface(at.x,-at.z-.4)).normalized()
 node.basis=Basis(Quaternion(Vector3.UP,norm))*Basis(Vector3.UP,rot) if tilt else Basis(Vector3.UP,rot)
 node.scale=Vector3.ONE*size
 for item in node.find_children("*","MeshInstance3D",true,false):
  item.visibility_range_end=40.
  item.visibility_range_end_margin=6.
  item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
var woods_mats={}

# Use the same origin as MAIN_CAM_INV_VIEW_MATRIX, not the crown AABB centre.
var canopy_grid={}
var branch_assets={}
var mid_assets={}
var last_tiles=[]
var crown_shaders={}
func switch_pass(node,variant):
 if node.get_meta("variant",0)==variant:return
 node.set_meta("variant",variant)
 for part in node.get_children():
  var base=part.get_meta("base")
  var key=base+variant
  if not woods_mats.has(key):
   var mat=woods_mats[base].duplicate()
   var idx=key&~1
   if not crown_shaders.has(idx):
    var sh=Shader.new()
    var src=mat.shader.code
    sh.code=src.get_slice("// transition",0)+src.get_slice("// end_transition",1)
    if base<2:sh.code=sh.code.replace("abs(UV2.y-.5)>.25","COLOR.a>.5")
    if variant==8:
     sh.code=sh.code.get_slice("  if(UV.x>.00001 && dist<24.)",0)+"  float light="+sh.code.get_slice("  float light=",1)
    crown_shaders[idx]=sh
   mat.shader=crown_shaders[idx]
   mat.set_shader_parameter("curved",base%2==0)
   woods_mats[key]=mat
  if base<2:
   var source=part.get_meta("source")
   part.mesh=source.get_meta("packed") if variant>=4 else source
  part.material_override=woods_mats[key]
var outer_cell=Vector2i(9999,9999)
var outer_keys=[]
func mid_pass(mid,eye):
 # Cache the complete transformed bounds, including wind and camera movement tolerance.
 if not mid.has_meta("world_box"):
  var box:AABB
  for part in mid.get_children():
   var bounds:AABB=part.global_transform*part.get_meta("source").get_aabb()
   box=box.merge(bounds) if box.has_volume() else bounds
  mid.set_meta("world_box",box.grow(.65))
 var extent:AABB=mid.get_meta("world_box")
 var closest:Vector3=eye.clamp(extent.position,extent.end)
 return 8 if closest.distance_squared_to(eye)>576. else 4

func far_tiles(cell):
 if cell==outer_cell:return
 outer_cell=cell
 var next=[]
 for i in range(cell.x-3,cell.x+4):
  for j in range(cell.y-3,cell.y+4):
   var k=Vector2i(i,j)
   if not canopy_grid.has(k):continue
   next.append(k)
   if k not in outer_keys:
    for pair in canopy_grid[k]:switch_pass(pair[2],4)
 for k in outer_keys:
  if k not in next:
   for pair in canopy_grid[k]:switch_pass(pair[2],8)
 outer_keys=next
var prev_eye=Vector3.INF
func _process(_delta):
 var cam=get_viewport().get_camera_3d()
 if cam:
  refresh_canopy(cam.global_position)
  outer_detail(cam.global_position)
  # Shader has already collapsed every blade beyond these bounds.
  var eye=Vector2(cam.global_position.x,-cam.global_position.z)
  for key in cells:
   var patch=cells[key]
   var gap=(eye-Vector2(key)*24.).abs()-Vector2(12.,12.)
   var dist=gap.max(Vector2.ZERO).length_squared()
   patch.visible=dist<3844.
   var total=patch.get_meta("total")
   var count=int(total*.36) if dist>1369. or (key-last_cell).length_squared()>8 else total
   if patch.multimesh.visible_instance_count!=count:patch.multimesh.visible_instance_count=count
func refresh_canopy(eye):
 if eye.distance_squared_to(prev_eye)<.16:return
 prev_eye=eye
 var cell=Vector2i(floori(eye.x/24.),floori(eye.z/24.))
 far_tiles(cell)
 # Outside the 3x3 transition area, refresh distance when the camera advances.
 for k in outer_keys:
  if absi(k.x-cell.x)<=1 and absi(k.y-cell.y)<=1:continue
  for pair in canopy_grid[k]:
   if pair[2].visible:switch_pass(pair[2],mid_pass(pair[2],eye))
 var active=[]
 for x in range(cell.x-1,cell.x+2):
  for z in range(cell.y-1,cell.y+2):
   var key=Vector2i(x,z)
   if canopy_grid.has(key):active.append(key)
 for key in last_tiles:
  if key not in active:
   for pair in canopy_grid[key]:
    pair[1].visible=false
    pair[2].visible=true
    switch_pass(pair[2],mid_pass(pair[2],eye) if key in outer_keys else 8)
 for key in active:
  for pair in canopy_grid[key]:
   var d=eye.distance_squared_to(pair[0])
   pair[1].visible=d<21.55*21.55
   pair[2].visible=d>15.65*15.65
   if pair[2].visible:switch_pass(pair[2],mid_pass(pair[2],eye) if d>21.55*21.55 else 0)
   if pair[1].visible:switch_pass(pair[1],4 if d<15.65*15.65 else 0)
 last_tiles=active
# Divide only the spatial bounds. Every triangle is assigned once at every LOD.
func separate_layers(mesh,pine,lower,last):
 var a=mesh.surface_get_arrays(0)
 var verts=a[Mesh.ARRAY_VERTEX]
 var uv=PackedVector2Array()
 uv.resize(verts.size())
 var ids0=a[Mesh.ARRAY_INDEX]
 var flags=a[Mesh.ARRAY_TEX_UV2]
 var q=0
 while q+5<ids0.size():
  var x=ids0[q]
  if absf(flags[x].y-.5)<.25 and ids0[q+3]==x:
   var flip=ids0[q+1]==ids0[q+5]
   if flip or ids0[q+2]==ids0[q+4]:
    uv[x]=Vector2(.5,1.)
    uv[ids0[q+1 if flip else q+2]]=Vector2(.5,0.)
    uv[ids0[q+2 if flip else q+1]]=Vector2(0.,.5)
    uv[ids0[q+4 if flip else q+5]]=Vector2(1.,.5)
    q+=3
  q+=3
 a[Mesh.ARRAY_TEX_UV]=uv
 var levels={0.:a[Mesh.ARRAY_INDEX]}
 var data=mesh.get("_surfaces")[0].get("lods",[])
 for i in range(0,data.size(),2):
  var idx=PackedInt32Array()
  for j in range(0,data[i+1].size(),2):idx.append(data[i+1].decode_u16(j))
  levels[data[i]]=idx
 var groups=[{},{}]
 for k in levels:
  var idx=levels[k]
  var parts=[PackedInt32Array(),PackedInt32Array()]
  for j in range(0,idx.size(),3):
   var floor_y=minf(verts[idx[j]].y,minf(verts[idx[j+1]].y,verts[idx[j+2]].y))
   var part=int(floor_y>(3. if pine else 5.))
   for n in 3:parts[part].append(idx[j+n])
  assert(parts[0].size()+parts[1].size()==idx.size())
  for p in 2:
   if not parts[p].is_empty():groups[p][k]=parts[p]
 var out=[]
 for side in 2:
  var group=groups[side]
  var source=a
  if side==0:
   var offset=lower.get(Mesh.ARRAY_VERTEX,[]).size()
   for attr in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]:
    if not lower.has(attr):lower[attr]=a[attr].slice(0,0)
    lower[attr].append_array(a[attr])
   for k in group:
    if not lower.levels.has(k):lower.levels[k]=PackedInt32Array()
    for id in group[k]:lower.levels[k].append(id+offset)
   if not last:continue
   group=lower.levels
   source=lower
  assert(group.has(0.))
  var seen={}
  for k in group:
   var ids=group[k]
   for j in ids.size():
    var id=ids[j]
    if not seen.has(id):seen[id]=seen.size()
    ids[j]=seen[id]
   group[k]=ids
  var b=[]
  b.resize(Mesh.ARRAY_MAX)
  for attr in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]:
   var arr=source[attr].slice(0,0)
   for id in seen:arr.append(source[attr][id])
   b[attr]=arr
  b[Mesh.ARRAY_INDEX]=group[0.]
  group.erase(0.)
  # Preserve the exact branch identifier for fades. Static passes only need
  # the bark flag, packed into the unused alpha byte of the vertex color.
  var colors=b[Mesh.ARRAY_COLOR]
  var tags=b[Mesh.ARRAY_TEX_UV2]
  for k in colors.size():colors[k].a=1. if absf(tags[k].y-.5)>.25 else 0.
  b[Mesh.ARRAY_COLOR]=colors
  var layer=ArrayMesh.new()
  layer.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,b,[],group)
  b[Mesh.ARRAY_TEX_UV2]=null
  var packed=ArrayMesh.new()
  # Reorder only full-detail triangles for the post-transform cache.
  # Lower LODs keep their original index buffers and all vertex IDs.
  var optimizer=SurfaceTool.new()
  optimizer.create_from_arrays(b)
  optimizer.optimize_indices_for_cache()
  var order=optimizer.commit_to_arrays()[Mesh.ARRAY_INDEX]
  assert(order.size()==b[Mesh.ARRAY_INDEX].size())
  b[Mesh.ARRAY_INDEX]=order
  packed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,b,[],group)
  layer.set_meta("packed",packed)
  out.append(layer)
 return out
var sprays={}
func new_spray(form):
 if sprays.has(form):return sprays[form]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var r=RandomNumberGenerator.new()
 r.seed=79684+form
 for level in 5:
  var a=level*2.4+form
  var axis=Vector3(cos(a),0,sin(a))
  var side=axis.cross(Vector3.UP)
  var p=Vector3.UP*(3.15+level*.93)
  var radius=(3.35-.33*level)*r.randf_range(.85,1.15)
  var end=p+axis*radius+Vector3.UP*(1.18+.27*level)
  for t in 6:
   var start=p if t==0 else end.lerp(p,.16+.085*t)
   var fan=(t-3)*.64
   var top=end if t==0 else end+side*(fan+r.randf_range(-.22,.22))+Vector3.UP*(1.05-.52*absf(fan)+r.randf_range(-.44,.52))+axis*r.randf_range(-.68,.46)
   var width=.108 if t==0 else .037
   st.set_uv(Vector2.ZERO)
   st.set_color(Color(.12,.062,.029,1))
   for j in 5:
    var l=(side*cos(j*TAU/5.)+Vector3.UP*sin(j*TAU/5.))*width
    var m=(side*cos((j+1)*TAU/5.)+Vector3.UP*sin((j+1)*TAU/5.))*width
    for v in [start+l,start+m,top+l*.25,top+l*.25,start+m,top+m*.25]:st.add_vertex(v)
   for j in 24:
    var phi=r.randf()*TAU
    var d=Vector3(cos(phi),r.randf_range(-.6,.77),sin(phi))
    var root=top+d*r.randf_range(.0,.63)
    var w=d.cross(Vector3.UP).rotated(d.normalized(),r.randf_range(-.65,.65))*r.randf_range(.105,.23)
    var h=d*r.randf_range(.39,.72)
    var y=root+h*.47+Vector3.UP*.085
    st.set_color(Color(.058,.176,.022,0).lerp(Color(.366,.548,.07,0),r.randf_range(.0,.54)+level*.084))
    for f in [-1.,1.]:
     var reach=h*(.72+f*.09)+w*f*.88
     var center=root+reach*.49+Vector3.UP*.081
     var edge=center-Vector3.UP*.037
     var points=[root,center,edge+w*.51,edge-w*.51,root+reach-Vector3.UP*.043]
     var tex=[Vector2(.5,1.),Vector2(.5,.5),Vector2(1.,.5),Vector2(0.,.5),Vector2(.5,0.)]
     for id in [0,2,1,1,2,4,0,1,3,1,4,3]:
      st.set_uv(tex[id])
      st.add_vertex(points[id])
 st.generate_normals()
 st.index()
 sprays[form]=st.commit()
 return sprays[form]
func field_tree(tree):
 var pine=tree.scene_file_path.ends_with("WindFir.glb")
 var ratio=.79 if tree.scene_file_path.ends_with("sapling.glb") else .92
 var skew=sin(tree.position.x*1.84+tree.position.z*.93)
 tree.scale*=Vector3(ratio*(1.+skew*.15),ratio*(1.09-skew*.069),ratio)
 shade_tree(tree,pine)
 if not pine:
  var spray=MeshInstance3D.new()
  spray.mesh=new_spray(absi(hash(tree.position))%7)
  spray.material_override=woods_mats[4]
  spray.visibility_range_end=112.
  spray.visibility_range_end_margin=21.
  spray.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
  tree.add_child(spray)
var root_grid={}
func rooted(tree):
 var cell=Vector2i(floori(tree.position.x/24.),floori(tree.position.z/24.))
 if not root_grid.has(cell):root_grid[cell]=[]
 root_grid[cell].append(tree)

func shade_tree(tree,open_pine=false):
 rooted(tree)
 var pine=open_pine or tree.scene_file_path.ends_with("NeedlesMid.glb")
 var form=absi(hash(Vector2i(roundi(tree.position.x*8.),roundi(tree.position.z*8.))))%4
 var kind=int(pine)*4+form
 var suffix="Form"+str(form) if form else ""
 var crown=Node3D.new()
 if not branch_assets.has(kind):
  var assets=[]
  for j in 4:assets.append(load("res://"+("SprigNeedlesNear" if pine else "LaurelNear")+str(j)+suffix+".res"))
  branch_assets[kind]=assets
 for mesh in branch_assets[kind]:
  var sector=MeshInstance3D.new()
  sector.mesh=mesh
  sector.extra_cull_margin=.06
  crown.add_child(sector)
 tree.add_child(crown)
 var mid=Node3D.new()
 tree.add_child(mid)
 if not mid_assets.has(kind):
  var sectors=[]
  var lower={"levels":{}}
  for j in 4:sectors.append_array(separate_layers(load("res://"+("NeedlesMid" if pine else "LaurelMid")+str(j)+suffix+".res"),pine,lower,j==3))
  mid_assets[kind]=sectors
 for mesh in mid_assets[kind]:
  var sector=MeshInstance3D.new()
  sector.mesh=mesh
  sector.extra_cull_margin=.06
  sector.set_meta('source',mesh)
  mid.add_child(sector)
 for part in tree.find_children("*","MeshInstance3D",true,false):
  var detail=crown.is_ancestor_of(part)
  if detail:
   part.lod_bias=1.65
   crown.hide()
  elif not mid.is_ancestor_of(part):
   part.queue_free()
   continue
  var key=int(detail)*2+int(pine)
  if not woods_mats.has(key):
   var mat=ShaderMaterial.new()
   mat.shader=load("res://forest.gdshader" if detail else "res://grove.gdshader")
   mat.set_shader_parameter("curved",not pine)
   woods_mats[key]=mat
  part.set_meta('base',key)
  part.material_override=woods_mats[key]
 switch_pass(mid,4)
 switch_pass(mid,8)
 var cell=Vector2i(floori(tree.position.x/24.),floori(tree.position.z/24.))
 if not canopy_grid.has(cell):canopy_grid[cell]=[]
 canopy_grid[cell].append([tree.position,crown,mid])
# Reuse the opaque rock surface, inset so silhouette pixels stay visible.
var stone_masks={}
func stone_cover(piece):
 var mesh=piece.mesh
 if not stone_masks.has(mesh):
  var mask=ArrayOccluder3D.new()
  var src=mesh.surface_get_arrays(0)
  var pos=src[Mesh.ARRAY_VERTEX]
  var idx=src[Mesh.ARRAY_INDEX]
  if idx==null:return
  var center=mesh.get_aabb().get_center()
  for i in pos.size():pos[i]=pos[i].lerp(center,.12)
  mask.set_arrays(pos,idx)
  stone_masks[mesh]=mask
 var block=OccluderInstance3D.new()
 block.occluder=stone_masks[mesh]
 piece.add_child(block)
func woodland(sap,fir,lichen):
 var camphor=load("res://LaurelMid.glb")
 fir=load("res://NeedlesMid.glb")
 var fern=load("res://Fern.glb")
 var litter=load("res://Litter.glb")
 var gen=RandomNumberGenerator.new()
 gen.seed=5694
 for id in 3:
  var c=FORESTS[id]
  var planted=0
  for i in 2200:
   var a=gen.randf_range(-96,96)
   var b=gen.randf_range(-112,112)
   var radius=Vector2(a/89.,b/103.).length()
   if radius>1.+.086*sin(a*.13+b*.066)+.05*cos(b*.21):continue
   var dist=abs(a-winding(b))
   var x=c.x+a
   var d=c.y+b
   if dist<3.35+.58*cos(b*.16) or branch(x,d,11.):continue
   if abs(a)>14 and abs(b-14.*sin(a*.073))<2.2:continue
   if Vector2(a-24,b-26).length()<12:continue
   var size=gen.randf_range(.81,1.51)
   if crowded(x,d,1.95+.34*size):continue
   var variety=gen.randf()
   var pine=variety<[.08,.36,.69][id]
   var o=(fir if pine else camphor).instantiate()
   add_child(o)
   var y=surface(x,d)
   o.position=Vector3(x,y-.29*size,-d)
   o.rotation.y=gen.randf()*TAU
   o.scale=Vector3(1.21*size,size*gen.randf_range(.93,1.31),1.21*size)
   if dist<7.5 and pine:
    o.scale.x*=.68
    o.scale.z*=.68
    o.scale.y*=1.24
   shade_tree(o)
   var body=StaticBody3D.new()
   add_child(body)
   body.position=Vector3(x,y+2.4,-d)
   var hit=CollisionShape3D.new()
   hit.shape=CylinderShape3D.new()
   hit.shape.radius=size*(.33 if pine else .55)
   hit.shape.height=6.5
   body.add_child(hit)
   planted+=1
   if dist<24 or i%4==0:
    for k in 3:
     var angle=gen.randf()*TAU
     var u=x+1.46*cos(angle)
     var v=d+1.46*sin(angle)
     floor_scatter(fern if k!=1 else litter,Vector3(u,surface(u,v)+(.042 if k==1 else -.047),-v),angle,gen.randf_range(.61,1.27))
  var debris=RandomNumberGenerator.new()
  debris.seed=780+id
  for j in range(46):
   var t=debris.randf_range(-90.,90.)
   var d=c.y+t
   var side=1. if j%2==0 else -1.
   var a=c.x+winding(t)+side*debris.randf_range(3.8,8.8)
   if crowded(a,d,1.28):continue
   var width=debris.randf_range(1.16,2.24)
   var rock=stones[j%3].instantiate()
   add_child(rock)
   rock.position=Vector3(a,surface(a,d)-.18*width,-d)
   rock.rotation.y=debris.randf()*TAU
   rock.scale=Vector3(width,width*.82,width)
   for piece in rock.find_children("*","MeshInstance3D",true,false):
    piece.material_override=lichen
    stone_cover(piece)
   var body=StaticBody3D.new()
   add_child(body)
   body.position=rock.position
   var hit=CollisionShape3D.new()
   hit.shape=SphereShape3D.new()
   hit.shape.radius=width*.68
   body.add_child(hit)
   for k in range(7):
    var u=a+cos(k*2.4)*width
    var v=d+sin(k*2.4)*width
    floor_scatter(fern,Vector3(u,surface(u,v)-.043,-v),k*2.4,debris.randf_range(.71,1.54))
  var fringe=RandomNumberGenerator.new()
  fringe.seed=493+id
  for j in 500:
   var side=1 if j%2 else -1
   var z=fringe.randf_range(-84.,84.)
   var x=c.x+side*(84.+.32*z+fringe.randfn(0,14)+18.*sin(z*.053+id))
   var d=c.y+z
   if x>528 or abs(x-trace(d))<24 or branch(x,d,10.) or bed(x,d)<12:continue
   if d<725 and (max(abs(abs(x)-405),abs(d-432))<87 or abs(abs(x)-1.12*(d-70))<22):continue
   if x< -306 and x> -409 and absf(d-345.)<4.5:d-=6.
   var skip=false
   for center in CENTERS:
    if Vector2(x,d).distance_to(center)<117:skip=true
   if skip or crowded(x,d,2.53):continue
   var o=(camphor if fringe.randf()<.63 else fir).instantiate()
   add_child(o)
   o.position=Vector3(x,surface(x,d)-.32,-d)
   o.rotation.y=fringe.randf()*TAU
   o.scale=Vector3.ONE*fringe.randf_range(.56,1.37)
   shade_tree(o)
   var trunk=StaticBody3D.new()
   add_child(trunk)
   trunk.position=o.position+Vector3.UP
   var hit=CollisionShape3D.new()
   hit.shape=CylinderShape3D.new()
   hit.shape.radius=.44*o.scale.x
   hit.shape.height=3.6
   trunk.add_child(hit)
   planted+=1
  print(TITLES[id]," canopy trees ",planted)
  for i in range(185):
   var t=gen.randf_range(-95.,95.)
   var d=c.y+t
   var x=c.x+winding(t)
   var sign1=1 if i%2 else -1
   var a=x+sign1*gen.randf_range(1.32,5.4)
   var y=surface(a,d)
   floor_scatter(litter,Vector3(a,y+.036,-d),gen.randf()*TAU,gen.randf_range(.55,1.2))
   if i%4==0:
    var width=gen.randf_range(.29,1.27)
    var rock=stones[i%3].instantiate()
    add_child(rock)
    rock.position=Vector3(a,y-.17*width,-d)
    rock.rotation.y=gen.randf()*TAU
    rock.scale=Vector3(width,width*.68,width)
    for part in rock.find_children("*","MeshInstance3D",true,false):part.material_override=lichen
    for k in 3:
     var u=a+gen.randf_range(-1.,1.)
     var v=d+gen.randf_range(-1.,1.)
     floor_scatter(fern,Vector3(u,surface(u,v)-.048,-v),gen.randf()*TAU,gen.randf_range(.38,.91))
   if i%2==0:
    var u=x+sign1*gen.randf_range(.49,1.55)
    floor_scatter(litter,Vector3(u,surface(u,d)+.038,-d),gen.randf()*TAU,.62)
func crowded(a,b,radius):
 if forest_line(a,b):return true
 for item in occupied:
  if (item.x-a)**2+(item.y-b)**2<(radius+item.z)**2:return true
 occupied.append(Vector3(a,b,radius))
 return false
var tiles={}
var atlas=preload("res://Atlas.res").get_data().to_float32_array()
var lake=ShaderMaterial.new()
var last_region=Vector2i(-99,-99)
var active_shapes={}
func stream_ground(pos):
 var region=Vector2i(floori((pos.x+2520.)/294.),floori((1722.-pos.z)/294.))
 if region==last_region:return
 last_region=region
 for key in active_shapes.keys():
  if (key-region).length_squared()>8:
   active_shapes[key].queue_free()
   active_shapes.erase(key)
 for i in range(-1,2):
  for j in range(-1,2):
   var k=region+Vector2i(i,j)
   if tiles.has(k) and tiles[k].get_child_count()==0:
    tiles[k].create_trimesh_collision()
    active_shapes[k]=tiles[k].get_child(0)
func terrain_tile(x0,d0,mat):
 var vertices=PackedVector3Array()
 var uv=PackedVector2Array()
 var tint=PackedColorArray()
 var wet=false
 var normals=PackedVector3Array()
 var ids=PackedInt32Array()
 var stride=mini(49,840-x0)+1
 for j in range(d0,mini(d0+50,841)):
  for i in range(x0,x0+stride):
   var k=j*841+i
   var n=vertices.size()
   var t=atlas[k*4+3]
   if t<0:
    wet=true
    t=-t-1.
   uv.append(Vector2(t,0))
   tint.append(Color(atlas[k*4+1],atlas[k*4+2],0))
   vertices.append(Vector3(i*6.-2520.,heights[k],1722.-j*6.))
   var dx=heights[k+int(i<840)]-heights[k-int(i>0)]
   var dz=heights[k+841*int(j<840)]-heights[k-841*int(j>0)]
   normals.append(Vector3(-dx,12.,dz).normalized())
   if i>x0 and j>d0:
    for index in [n-stride-1,n-1,n,n-stride-1,n,n-stride]:ids.append(index)
 var a=[]
 a.resize(Mesh.ARRAY_MAX)
 a[0]=vertices
 a[4]=uv
 a[3]=tint
 a[1]=normals
 a[12]=ids
 var ground=MeshInstance3D.new()
 ground.mesh=ArrayMesh.new()
 ground.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 ground.material_override=mat
 add_child(ground)
 var key=Vector2i(x0/49,d0/49)
 tiles[key]=ground
 if wet:
  var pool=MeshInstance3D.new()
  pool.mesh=PlaneMesh.new()
  pool.mesh.size=Vector2((stride-1)*6,mini(49,840-d0)*6)
  pool.position=Vector3(x0*6.-2520.+pool.mesh.size.x*.5,3.,1722.-d0*6.-pool.mesh.size.y*.5)
  pool.material_override=lake
  pool.cast_shadow=0
  add_child(pool)
 if x0<=525 and x0+49>=135 and d0<=670 and d0+49>=282:
  ground.create_trimesh_collision()
 # Exact terrain occluder beyond the original map too.
 var occluder=OccluderInstance3D.new()
 var relief=ArrayOccluder3D.new()
 for i in vertices.size():vertices[i].y-=.14
 relief.set_arrays(vertices,ids)
 occluder.occluder=relief
 add_child(occluder)
# Local trail distance fields are authored from the existing Atlas; heights stay untouched.
const WET_WEAR=preload("res://map_wet_distance.res")
const MILL_WEAR=preload("res://map_mill_distance.res")
func worn_distance(x:float,d:float)->float:
 if x>=-1088. and x<=-910. and d>=-970. and d<=-755.:
  return WET_WEAR.get_pixel(roundi((x+1088.)*2.),roundi((d+970.)*2.)).r*6.
 if x>=1205. and x<=1344. and d>=1121. and d<=1148.:
  return MILL_WEAR.get_pixel(roundi((x-1205.)*2.),roundi((d-1121.)*2.)).r*6.
 return 6.
# Local additive topography: preserve Atlas, road corridor and all reserved flats.
const PASS_RELIEF=preload("res://snowpass_relief.res")
func shape_snow_pass():
 var grid=PASS_RELIEF.get_data().to_float32_array()
 for j in 78:
  for i in 92:
   var k=(736+j)*841+330+i
   heights[k]+=grid[j*92+i]
func build():
 rng.seed=731
 var mat=ShaderMaterial.new()
 mat.shader=load("res://steppe.gdshader")
 mat.set_shader_parameter("map_wet",ImageTexture.create_from_image(WET_WEAR))
 mat.set_shader_parameter("map_mill",ImageTexture.create_from_image(MILL_WEAR))
 mat.set_shader_parameter("pasture_map",preload("res://pasture_noise.res"))
 mat.set_shader_parameter("rock_albedo",preload("res://west_rock_albedo.png"))
 mat.set_shader_parameter("rock_arm",preload("res://west_rock_arm.png"))
 lake.shader=load("res://atlas_water.gdshader")
 lake.set_shader_parameter("relief",ImageTexture.create_from_image(preload("res://Atlas.res")))
 lake.set_shader_parameter("flow",preload("res://pasture_noise.res"))
 heights.resize(841*841)
 for i in heights.size():heights[i]=atlas[i*4]
 shape_snow_pass()
 for j in range(0,840,49):
  for i in range(0,840,49):terrain_tile(i,j,mat)
 get_viewport().use_occlusion_culling=true
 wetland()
 wilds()
 var arch=load("res://Windarch.glb").instantiate()
 arch.position=Vector3(-92,0,-1556)
 add_child(arch)
 var stone_mat=ShaderMaterial.new()
 stone_mat.shader=load("res://outcrop.gdshader")
 for part in arch.get_children():
  part.material_override=stone_mat
  part.create_trimesh_collision()
 var fir=load("res://WindFir.glb")
 var sap=load("res://sapling.glb")
 var stone=stones[0]
 var banks=RandomNumberGenerator.new()
 banks.seed=617
 var canopy=PackedVector4Array()
 for cluster in [Vector2(-331,1073),Vector2(-260,1085),Vector2(-217,1042),Vector2(-362,1011)]:
  for i in range(7):
   var a=cluster.x+banks.randfn(0,6)
   var d=cluster.y+banks.randfn(0,5)
   if bed(a,d)<6 or abs(a+285)<8:continue
   var tree=(fir if i%3==0 else sap).instantiate()
   add_child(tree)
   tree.position=Vector3(a,surface(a,d)-.29,-d)
   tree.scale=Vector3.ONE*banks.randf_range(.92,2.41)
   tree.rotation.y=banks.randf()*TAU

   if crowded(a,d,tree.scale.x*.73):
    tree.queue_free()
    continue
   if i%2==0:canopy.append(Vector4(a,tree.position.y+tree.scale.x*5.,-d,tree.scale.x*(2.13 if i%3==0 else 3.45)))
   var trunk=StaticBody3D.new()
   add_child(trunk)
   trunk.position=tree.position+Vector3.UP
   var shape=CollisionShape3D.new()
   shape.shape=CylinderShape3D.new()
   shape.shape.radius=.21*tree.scale.x
   shape.shape.height=3.
   trunk.add_child(shape)
 canopy.resize(16)
 water.set_shader_parameter("canopy",canopy)
 for i in 780:
  var a=banks.randf_range(-373,-197)
  var d=banks.randf_range(1007,1073)
  if abs(surface(a,d)+.075)>.089 or abs(a+285)<5 or Vector2(a+310,d-1022).length()<4:continue
  var rock=stone.instantiate()
  add_child(rock)
  var w=banks.randf_range(.31,1.34)
  rock.position=Vector3(a,surface(a,d)-.13*w,-d)
  rock.rotation.y=banks.randf()*TAU
  rock.scale=Vector3(w,.47*w,w*.72)
  for part in rock.find_children("*","MeshInstance3D",true,false):
   var slate=StandardMaterial3D.new()
   slate.albedo_color=Color("737467").lerp(Color("444e49"),clampf(.5-2.*rock.position.y,0.,1.))
   slate.roughness=.69
   part.material_override=slate
 var mesa=load("res://Mesa.glb").instantiate()
 mesa.position=Vector3(307,1,-1262)
 add_child(mesa)
 var sandstone=ShaderMaterial.new()
 sandstone.shader=load("res://outcrop.gdshader")
 sandstone.set_shader_parameter("ochre",true)
 for part in mesa.get_children():
  part.material_override=sandstone
  part.create_trimesh_collision()
 var lichen=ShaderMaterial.new()
 lichen.shader=load("res://lichen.gdshader")
 var talus=RandomNumberGenerator.new()
 talus.seed=987
 for side in [-1,1]:
  for j in 56:
   var xx=-92+side*talus.randf_range(19,45)
   var dd=1556+talus.randf_range(-16,14)
   var sz=talus.randf_range(.16,1.25)
   var chip=stone.instantiate()
   add_child(chip)
   chip.scale=Vector3(sz,.49*sz,sz*.81)
   chip.position=Vector3(xx,surface(xx,dd)-sz*.19,-dd)
   chip.rotation.y=talus.randf()*TAU
 for group in 86:
  var x=rng.randf_range(-557,557)
  var d=rng.randf_range(744,1600)
  if abs(x-70*sin(d*.016))<55:continue
  var clear=false
  for c in CENTERS:
   if Vector2(x,d).distance_to(c)<144:clear=true
  if clear:continue
  for j in rng.randi_range(4,10):
   var a=x+rng.randfn(0,14)
   var b=d+rng.randfn(0,10)
   var tree=j%4!=0
   var o=((fir if int(abs(a*3+b))%4==0 else sap) if tree else stones[int(abs(a*2+b))%3]).instantiate()
   add_child(o)
   o.position=Vector3(a,surface(a,b)-.32,-b)
   o.rotation.y=rng.randf()*TAU
   o.scale=Vector3.ONE*rng.randf_range(.84,2.2)
   if branch(a,b,7.) or bed(a,b)<6 or crowded(a,b,o.scale.x*(.82 if tree else 1.06)):
    o.queue_free()
    continue
   if not tree:
    for part in o.find_children("*","MeshInstance3D",true,false):part.material_override=lichen
   var block=StaticBody3D.new()
   add_child(block)
   block.position=o.position+Vector3.UP
   var collider=CollisionShape3D.new()
   collider.shape=CylinderShape3D.new()
   collider.shape.radius=(.22 if tree else .64)*o.scale.x
   collider.shape.height=2.45
   block.add_child(collider)
 # Leave the center clear. Clumps along the perimeter frame separate approach lanes.
 for id in 3:
  var c=CENTERS[id]
  for cluster in range(5):
   var angle=[-.65,.44,1.31,2.3,-1.72][cluster]+id*.15
   var anchor=c+Vector2(sin(angle),cos(angle))*(99+6*cluster)
   for j in range([7,4,10][id]):
    var a=anchor.x+rng.randfn(0,5)
    var b=anchor.y+rng.randfn(0,4)
    if Vector2(a,b).distance_to(c)<90:continue
    var tree=(id==0 and j!=0) or (id==2 and j%3==0) or (id==1 and j==3)
    if abs(a+245)<9 and abs(b-1003)<9:continue
    var o=((fir if (j+cluster)%3!=1 else sap) if tree else stones[int(abs(a*2+b))%3]).instantiate()
    add_child(o)
    var size=rng.randf_range(1.1,2.15) if tree else rng.randf_range(1.6,4.6)
    o.position=Vector3(a,surface(a,b)-size*(.21 if tree else .087),-b)
    o.rotation.y=rng.randf()*TAU
    o.scale=Vector3(size,size*(1.15 if tree else (.72 if id==2 else .99)),size)
    if branch(a,b,7.) or bed(a,b)<6 or crowded(a,b,o.scale.x*(.82 if tree else 1.06)):
     o.queue_free()
     continue
    if not tree:

     for part in o.find_children("*","MeshInstance3D",true,false):part.material_override=lichen
    var body=StaticBody3D.new()
    add_child(body)
    body.position=Vector3(a,surface(a,b)+1,-b)
    var hit=CollisionShape3D.new()
    hit.shape=CylinderShape3D.new()
    hit.shape.radius=(.21 if tree else .63)*size
    hit.shape.height=3.1
    body.add_child(hit)
 crags(fir,stone_mat,sandstone)
 old_woods(sap,fir,stone,lichen)
 belts(sap,fir)
 for node in get_children():
  if not node.is_queued_for_deletion() and node.scene_file_path in ["res://WindFir.glb","res://sapling.glb","res://Camphor.glb"]:
   field_tree(node)
 woodland(sap,fir,lichen)
 north_belts(sap,fir,stone_mat)
 West.new().populate(self,sap,fir,stone_mat)
 atlas_props()
 var pass_stone=preload("res://snowpass_scree.gd").new()
 add_child(pass_stone)
 pass_stone.build(self)
 var landmarks=preload("res://waymark.gd").new()
 add_child(landmarks)
 landmarks.build(self)
 var leaf=SurfaceTool.new()
 leaf.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 9:
  var t=Vector3(cos(j*2.4),0,sin(j*2.4))
  var edge=t.cross(Vector3.UP)
  var length=rng.randf_range(.18,.51)
  var curl=rng.randf_range(.28,.93)
  var bow=.27+.21*abs(sin(j*13.6))
  for l in [0,1,2,2,1,3,2,3,4,4,3,5,4,5,6,6,5,7,6,7,8]:
   var q=pow(floor(l*.5)*.25,.85)
   leaf.set_color(Color(q,j/8.,0.0))
   leaf.set_normal(Vector3.UP)
   var arc=t*(.065+.102*abs(sin(j*17.3))+length*(.13*q+curl*q*q*.96))
   arc+=Vector3.UP*(length*q*(1.21-bow*q*q)-.036)
   arc+=edge*length*.105*q*q*sin(j*5.1)
   var twist=edge.rotated(Vector3.UP,q*.94*sin(j*3.61))
   leaf.add_vertex(arc+twist*(1.-pow(q,1.35))*(.0125 if l%2 else -.0125))
 var m=ShaderMaterial.new()
 m.shader=load("res://silkgrass.gdshader")
 m.set_shader_parameter("roots",roots_tex)
 m.set_shader_parameter("biome",lake.get_shader_parameter("relief"))
 m.set_shader_parameter("pasture_map",preload("res://pasture_noise.res"))
 leaf.set_material(m)
 leaf.index()
 tuft=leaf.commit()
 # Ground-hugging blades between the taller flowering clumps.
 var lower=SurfaceTool.new()
 lower.begin(Mesh.PRIMITIVE_TRIANGLES)
 # Scatter individual blades in a disk, with independent lean and root position.
 var mix_rng=RandomNumberGenerator.new()
 mix_rng.seed=31256
 for j in 49:
  var azimuth=2.399963*j+mix_rng.randf_range(-.22,.22)
  var base=Vector3(cos(azimuth),0,sin(azimuth))*.71*sqrt((j+.5)/49.)-Vector3.UP*.029
  var theta=mix_rng.randf()*TAU
  var axis=Vector3(cos(theta),0,sin(theta))
  var side=axis.cross(Vector3.UP)
  var height=mix_rng.randf_range(.085,.274)
  var width=mix_rng.randf_range(.009,.019)
  var lean=mix_rng.randf_range(.49,1.45)
  var hue=mix_rng.randf()
  var curved=height>.157
  for l in ([0,1,2,2,1,3,2,3,4,4,3,5,4,5,6] if curved else [0,1,2,2,1,3,2,3,4]):
   var t=pow(floor(l*.5)/(3. if curved else 2.),.87)
   lower.set_color(Color(t*.78,hue,0.,.4))
   lower.set_normal(Vector3.UP)
   var center=base+axis*height*lean*t*(.16+.68*t)
   center+=Vector3.UP*height*t*(1.24-(.16+.14*lean)*t*t)+side*height*(hue-.5)*.31*t*t
   lower.add_vertex(center+side.rotated(Vector3.UP,(hue-.5)*1.45*t)*width*(1.-pow(t,1.46))*(1. if l%2 else -1.))
 lower.set_material(m)
 lower.index()
 low_sward=lower.commit()
 # Color at the root marks flower petals separately from green blades.
 var flowers=SurfaceTool.new()
 flowers.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 5:
  var angle=i*TAU/5.
  var axis=Vector3(cos(angle),0,sin(angle))
  var across=axis.cross(Vector3.UP)
  for point in [Vector3.ZERO,axis*.062+across*.032,axis*.084+Vector3.UP*.024,Vector3.ZERO,axis*.084+Vector3.UP*.024,axis*.062-across*.032]:
   flowers.set_normal(Vector3.UP)
   flowers.set_color(Color(1,.9,1))
   flowers.add_vertex(Vector3.UP*.34+point)
 for point in [Vector3(-.005,0,0),Vector3(.005,0,0),Vector3(.005,.34,0),Vector3(-.005,0,0),Vector3(.005,.34,0),Vector3(-.005,.34,0)]:
  flowers.set_normal(Vector3.UP)
  flowers.set_color(Color(point.y/.34,0,0))
  flowers.add_vertex(point)
 flowers.set_material(m)
 bloom=flowers.commit()
var low_sward:Mesh
var bloom:Mesh

func north_height(x:float,d:float)->float:
 var s=d-1698.
 var f=sin(x*.011+s*.014)*.5+.32*cos(x*.023-s*.018)+.18*sin(x*.057+s*.036)
 var lane=trace(d)
 var delta=absf(x-lane)
 var saddle=exp(-pow((s-97.)/64.,2.))
 var radius=Vector2((x-42.)/165.,(s-312.)/118.).length()
 # Fold the high ground along two oblique axes with broad shoulders.
 var u=x+24.*sin(s*.018)+10.*sin(x*.027+s*.037)
 var v=s+28.*sin(x*.014+s*.008)+11.*cos(.034*x-.022*s)
 var ridge=smoothstep(247.,554.,absf(u)+24.*f)
 var fold=sin(.021*u+.008*v)*.53+cos(.035*v-.014*u)*.28+.19*sin(.056*u-.042*v)
 var broken=absf(sin(u*.047-v*.029)+.35*cos(v*.12+u*.073))
 var northern=smoothstep(392.,580.,v)
 var y=12.+8.*f+(58.+24.*fold+12.*f)*ridge
 y+=saddle*(29.+f*17.)*exp(-pow((delta-88.)/61.,2.))
 y+=northern*(67.+24.*fold+14.*f)
 y+=smoothstep(146.,293.,delta)*(7.*fold+2.9*sin(x*.062+s*.039))
 y+=(ridge+northern)*(.53-broken)*9.
 var shoulder=sin(u*.031+v*.021)*.5+.34*cos(v*.05-u*.016)+.16*sin(u*.093-v*.063)
 var rim=exp(-pow((radius-1.61-.13*fold)/.42,2.))
 y+=rim*(19.+13.*shoulder+7.*fold)
 y=lerpf(y,10.+s*.009+smoothstep(452.,604.,s)*34.,1.-smoothstep(12.,86.,delta))
 y=lerpf(13.,y,smoothstep(1.06,1.61,radius))
 return lerpf(elevation(x,1698.),y,smoothstep(0.,126.,s))
func north_clear(x,d):
 return Vector2((x-42.)/165.,(d-2010.)/118.).length()<1.08
func north_belts(sap,fir,slate):
 var r=RandomNumberGenerator.new()
 r.seed=224119
 var rocks=[]
 for i in 5:rocks.append(load("res://Crag%d.glb"%i))
 var nr=0
 var nt=0
 for i in 78:
  var side=1. if i%2 else -1.
  var d=r.randf_range(1608.,2276.)
  var x=r.randf_range(-527.,527.)
  if i<18:
   d=1620.+i*14.+r.randf_range(-5.,5.)
   x=trace(d)+side*r.randf_range(14.,53.)
  if i>=18 and i<30:
   d=1731.+(i-18)*10.
   x=trace(d)+side*(49.+13.*sin(i*1.18))
  if north_clear(x,d) or absf(x-trace(d))<12.:continue
  var span=r.randf_range(2.2,8.2) if i>17 else r.randf_range(2.,5.7)
  if i>=18 and i<30:span=r.randf_range(9.,16.)
  if crowded(x,d,span):continue
  rock_edges.append(Vector3(x,d,span))
  for j in 6:
   var size=span*[1.,.62,.38,.21,.13,.064][j]
   var a=x+side*span*j*.32
   var b=d+span*sin(float(j)*4.)*.68
   if north_clear(a,b) or absf(a-trace(b))<5.+size:continue
   var block=rocks[(j+i)%5].instantiate()
   add_child(block)
   block.position=Vector3(a,surface(a,b)-size*.16,-b)
   block.rotation.z=side*.18
   block.rotation.y=side*.61+r.randf_range(-.29,.29)
   block.scale=Vector3(size,size*(1.36 if span>8.5 else r.randf_range(.54,1.04)),size*.89)
   for m in block.get_children():
    if m is MeshInstance3D:
     m.material_override=slate
     if size>.7:rock_collision(m)
   nr+=1
 for i in 94:
  var d=r.randf_range(1610.,2270.)
  var x=r.randf_range(-530.,530.)
  if i<27:
   d=1614.+i*10.8
   x=trace(d)+(1. if i%2 else -1.)*r.randf_range(15.,73.)
  var spread=r.randf_range(10.,31.)
  for j in 12:
   var a=x+r.randfn(0.,spread)
   var b=d+r.randfn(0.,spread*.71)
   if absf(a)>560. or b<1602. or b>2280. or absf(a-trace(b))<6.8 or north_clear(a,b):continue
   if crowded(a,b,2.75):continue
   var pine=r.randf()<.62+.26*smoothstep(14.,52.,surface(a,b))
   var tree=(fir if pine else sap).instantiate()
   add_child(tree)
   var size=r.randf_range(.85,1.92)
   tree.position=Vector3(a,surface(a,b)-.32*size,-b)
   tree.scale=Vector3(size,size*r.randf_range(1.,1.39),size)
   tree.rotation.y=r.randf()*TAU
   field_tree(tree)
   var body=StaticBody3D.new()
   add_child(body)
   body.position=tree.position+Vector3.UP*1.8
   var hit=CollisionShape3D.new()
   hit.shape=CylinderShape3D.new()
   hit.shape.radius=.27*size
   hit.shape.height=4.6
   body.add_child(hit)
   nt+=1
 # Preserve the first planting. Add broken windbreaks along selected folds.
 r.seed=459971
 for hub in [Vector2(-185,1972),Vector2(-156,2072),Vector2(-103,2154),Vector2(90,2192),Vector2(201,2162),Vector2(273,2047),Vector2(257,1936),Vector2(166,1876),Vector2(-83,1850),Vector2(354,3919),Vector2(-298,2060)]:
  var heading=r.randf_range(-.58,.58)
  for j in 5:
   var pt=hub+Vector2((j-2)*13.,r.randf_range(-16.,16.)).rotated(heading)
   var span=r.randf_range(3.2,9.1)
   if north_clear(pt.x,pt.y) or absf(pt.x-trace(pt.y))<span+12. or crowded(pt.x,pt.y,span*.81):continue
   for k in 4:
    var q=pt+Vector2(span*k*.38,span*sin(k*2.1)*.54).rotated(heading)
    var size=span*[1.,.57,.33,.17][k]
    if north_clear(q.x,q.y) or absf(q.x-trace(q.y))<size+9.:continue
    var piece=rocks[r.randi_range(0,4)].instantiate()
    add_child(piece)
    piece.position=Vector3(q.x,surface(q.x,q.y)-size*.22,-q.y)
    piece.rotation=Vector3(.12,-heading,.16*sin(pt.x))
    piece.scale=Vector3(size*1.16,size*r.randf_range(.53,.96),size*.92)
    for m in piece.get_children():
     if m is MeshInstance3D:
      m.material_override=slate
      rock_collision(m)
    rock_edges.append(Vector3(q.x,q.y,size))
    nr+=1
  for j in 57:
   var patch=Vector2(r.randfn(0.,31.),r.randfn(0.,15.)).rotated(heading)
   var a=hub.x+patch.x
   var b=hub.y+patch.y+9.*sin(patch.x*.074)
   if absf(a)>560. or b<1602. or b>2280. or absf(a-trace(b))<6.8 or north_clear(a,b):continue
   if crowded(a,b,2.46):continue
   var pine=r.randf()<.62+.26*smoothstep(14.,52.,surface(a,b))
   var tree=(fir if pine else sap).instantiate()
   add_child(tree)
   var size=r.randf_range(1.06,2.25)
   tree.position=Vector3(a,surface(a,b)-.32*size,-b)
   tree.scale=Vector3(size,size*r.randf_range(1.,1.39),size)
   tree.rotation.y=r.randf()*TAU
   field_tree(tree)
   var body=StaticBody3D.new()
   add_child(body)
   body.position=tree.position+Vector3.UP*1.8
   var hit=CollisionShape3D.new()
   hit.shape=CylinderShape3D.new()
   hit.shape.radius=.27*size
   hit.shape.height=4.6
   body.add_child(hit)
   nt+=1
 print("North trees ",nt," rocks ",nr)
func trace(d:float)->float:
 if d>1698.:return lerpf(70.*sin(d*.016),52.*sin((d-1698.)*.009),smoothstep(1698.,1818.,d))
 var sway=-55.+32.*sin((d-118.)*.019)+13.*sin((d-118.)*.041)
 return lerpf(sway,70.*sin(d*.016),smoothstep(578.,710.,d))
func belts(sap,fir):
 var r=RandomNumberGenerator.new()
 r.seed=418
 var count=0
 for k in 4590:
  var a=r.randf_range(-562.,562.)
  var d=r.randf_range(26.,1588.)
  var line=a+63.*sin(d*.014)+24.*sin(d*.031+a*.017)
  var band=abs(sin(line*.013+d*.003))
  if band>.33+.16*sin(d*.037)+.16*r.randf() and abs(a)<495:continue
  if abs(a-trace(d))<21 or branch(a,d,14.) or bed(a,d)<6:continue
  if d<780 and (abs(a)<35 or abs(abs(a)-1.12*(d-70))<26 or max(abs(abs(a)-405),abs(d-432))<92):continue
  if d<272 and abs(a)<207:continue
  var avoid=false
  for c in CENTERS:
   if Vector2(a,d).distance_to(c)<107:avoid=true
  if avoid or Vector2(a-307,d-1262).length()<57 or Vector2(a+92,d-1556).length()<58:continue
  if a> -346 and a< -208 and d>995 and d<1100:continue
  if crowded(a,d,2.6):continue
  var size=r.randf_range(1.04,2.21)
  var o=(fir if r.randf()<.33+smoothstep(5.,23.,surface(a,d))*.58 else sap).instantiate()
  add_child(o)
  o.position=Vector3(a,surface(a,d)-.29*size,-d)
  o.rotation.y=r.randf()*TAU
  o.scale=Vector3(size,size*r.randf_range(.8,1.35),size)
  var trunk=StaticBody3D.new()
  add_child(trunk)
  trunk.position=o.position+Vector3.UP*1.1
  var hit=CollisionShape3D.new()
  hit.shape=CylinderShape3D.new()
  hit.shape.radius=.25*size
  hit.shape.height=3.3
  trunk.add_child(hit)
  count+=1
 print("Woodland ",count)
func old_woods(sap,fir,stone,lichen):
 var woods=RandomNumberGenerator.new()
 woods.seed=415
 for k in 118:
  var x=woods.randf_range(-555,555)
  var d=woods.randf_range(10,710)
  if k<10:
   x=[-19.,22.,-36.,39.,-84.,83.,121.,-107.,-69.,63.][k]
   d=[25.,32.,53.,51.,22.,75.,132.,109.,597.,623.][k]
  for j in woods.randi_range(3,7):
   var a=x+woods.randfn(0.,6.2)
   var b=d+woods.randfn(0.,4.3)
   if Vector2(a-25,b-29).length()<9:continue
   if b<7 or abs(a)>555 or abs(a)<12 or abs(a-trace(b))<9. or abs(abs(a)-1.12*(b-70.))<12:continue
   if max(abs(abs(a)-405),abs(b-432))<88:continue
   if a< -306 and a> -409 and absf(b-345.)<4.5:b-=5.
   if b>57 and b<249 and abs(a)<65:continue
   if b<105 and abs(a)<27 and b>35:continue
   if Vector2(abs(a)-130,b-200).length()<52:continue
   var size=woods.randf_range(.83,1.98)
   var tree=j!=1
   if crowded(a,b,size*(1.14 if tree else 1.35)):continue
   var o=((fir if (k+j)%3==1 else sap) if tree else stones[int(abs(a*2+b))%3]).instantiate()
   add_child(o)
   o.position=Vector3(a,surface(a,b)-size*.18,-b)
   o.scale=Vector3(size,woods.randf_range(.85,1.19)*size if tree else size*.72,size)
   o.rotation.y=woods.randf()*TAU
   if not tree:
    for part in o.find_children("*","MeshInstance3D",true,false):part.material_override=lichen
   var body=StaticBody3D.new()
   add_child(body)
   body.position=Vector3(a,surface(a,b)+1.1,-b)
   var hit=CollisionShape3D.new()
   hit.shape=CylinderShape3D.new()
   hit.shape.radius=(.26 if tree else .76)*size
   hit.shape.height=2.6
   body.add_child(hit)
func branch(x:float,d:float,width:float=2.2)->bool:
 if d<761 or d>1500:return false
 for c in CENTERS:
  if d<c.y-72 or d>c.y+4:continue
  var t=clampf((x-70.*sin((c.y-68.)*.016))/(c.x-70.*sin((c.y-68.)*.016)),0.,1.)
  var u=lerpf(70.*sin((c.y-68.)*.016),c.x,t)
  var w=c.y-68.+68.*t+12.*sin(t*TAU)
  if Vector2(x-u,d-w).length()<width and Vector2(x,d).distance_to(c)>63:return true
 return false
var order=[]
var streaming=false
func follow(pos:Vector3):
 stream_ground(pos)
 var focus:Vector2i=Vector2i(roundi(pos.x/24),roundi(-pos.z/24))
 if focus==last_cell and not streaming:return
 var warp=last_cell.x==9999 or (focus-last_cell).length()>2
 var budget=5 if warp else 1
 streaming=false
 last_cell=focus
 for key in cells.keys():
  if (key-focus).length()>3.9:
   cells[key].queue_free()
   cells.erase(key)
 if order.is_empty():
  for i in range(-3,4):
   for j in range(-3,4):
    if i*i+j*j<=13:order.append(Vector2i(i,j))
  order.sort_custom(func(a,b):return a.length_squared()<b.length_squared())
 for offset in order:
   var i:int=offset.x
   var j:int=offset.y
   var key:Vector2i=focus+offset
   var density=1. if i*i+j*j<=8 else .36
   if cells.has(key):
    var existing=cells[key]
    existing.multimesh.visible_instance_count=int(existing.get_meta("total")*density)
    # Give the low layer its own frame budget. A 24 m cell outside the
    # central 5x5 cannot contribute within the shader's 26 m fade radius.
    if absf(i)<=2 and absf(j)<=2 and existing.has_meta("roots"):
     if budget==0:
      streaming=true
      continue
     budget-=1
     build_understory(existing,key,existing.get_meta("roots"))
     existing.remove_meta("roots")
    continue
   if budget==0:
    streaming=true
    continue
   budget-=1
   var patch=MultiMeshInstance3D.new()
   var mm=MultiMesh.new()
   mm.transform_format=MultiMesh.TRANSFORM_3D
   mm.mesh=tuft
   mm.instance_count=2480
   var fm=MultiMesh.new()
   fm.transform_format=MultiMesh.TRANSFORM_3D
   fm.mesh=bloom
   fm.instance_count=420
   var buds:int=0
   rng.seed=hash(key)
   var n:int=0
   var transforms=[]
   var edge_list=[]
   for core in rock_edges:
    if absf(key.x*24.-core.x)<24. and absf(key.y*24.-core.y)<24.:edge_list.append(core)
   var groves=[]
   for c in FORESTS:
    if absf(key.y*24.-c.y)<=127. and absf(key.x*24.-c.x)<=112.:groves.append(c)
   var outer:bool=absf(key.x*24.+540.)>1150. or absf(key.y*24.-1134.)>1145.
   var roots_needed:bool=key.y*24.<1566. or outer
   var near_lane:bool=absf(key.x*24.)<86. or key.y*24.<735.
   for k in mm.instance_count:
    var x:float=key.x*24+rng.randf_range(-12,12)
    var d:float=key.y*24+rng.randf_range(-12,12)
    if absf(x+1062.2)<36 and absf(d+918)<64:
     var lateral=((x+1062.2)*.90849-(d+918)*.41791)
     var along=absf((x+1062.2)*.41791+(d+918)*.90849)
     if absf(lateral)<3.26 and along<55.:
      var delta=signf(lateral)*(3.26-absf(lateral))*(1.-smoothstep(43.,55.,along))*(1.+.47*absf(sin(d*2.8+x)))
      x+=delta*.90849
      d-=delta*.41791
    var vigor:float=1.
    var beyond:bool=x>630 or x< -1710 or d< -30 or d>2298
    if beyond:
     var ak=4*(clampi(roundi((d+1722.)/6.),0,840)*841+clampi(roundi((x+2520.)/6.),0,840))
     var y=surface(x,d)
     if y<3.04:continue
     # Interpolate route distance instead of exposing rectangular 6m holes.
     var tx=(x+2520.)/6.
     var td=(d+1722.)/6.
     var base=4*(clampi(floori(td),0,839)*841+clampi(floori(tx),0,839))+3
     var path=lerpf(lerpf(atlas[base],atlas[base+4],tx-floorf(tx)),lerpf(atlas[base+3364],atlas[base+3368],tx-floorf(tx)),td-floorf(td))
     if path<2.55+.42*sin(x*.85+d*1.1):continue
     var bank=1.-smoothstep(3.05,6.,y)
     var clump=.5+.28*sin(.36*x+.23*d+sin(.78*d))+.22*cos(.24*x-.46*d)
     if atlas[ak+1]+atlas[ak+2]>.78 and clump+.31*bank<.925:continue
     vigor=(.86+.54*clump)*(1.+bank*clump*.91)*smoothstep(2.3,5.6,path+.3*cos(x+d))
     if atlas[ak+1]+atlas[ak+2]>.78:vigor*=.49
     if (x>=-1088. and x<=-910. and d>=-970. and d<=-755.) or (x>=1205. and x<=1344. and d>=1121. and d<=1148.):
      var wd=worn_distance(x,d)
      if wd<1.49+.18*sin(x+d*1.7):continue
      vigor*=lerpf(.17,1.,smoothstep(1.48,3.12,wd))
    elif x< -600.:
     if absf(d-West.trail(-x))<2.05+.36*sin(x*1.4) or (x< -840. and d>940. and d<1120. and surface(x,d)<3.08):continue
     if x< -725. and x> -826. and absf(d-1200.)<17.:continue
    if not outer and d<720 and (absf(absf(x)-1.12*(d-70))<3 or (absf(x)<2.1+.37*cos(d*1.7)+.31*sin(d*.77) and d<70) or maxf(absf(absf(x)-405),absf(d-432))<75):continue
    if not outer and near_lane and d>117 and absf(x)<110. and absf(x-trace(d))<2.18+.4*sin(d*1.48)+.24*cos(x*2.3):continue
    if d>1480 and d<1533 and surface(x,d)<.01 and pool_depth(x,d)>.0:continue
    if d>990 and d<1094 and x< -172 and x> -399 and surface(x,d)< -.055:continue
    if not outer and d<=1500. and d>=761. and branch(x,d,1.85+.48*sin(x*1.16)+.35*cos(d*1.3)):continue
    if x < -308 and x > -408 and absf(d-345.)<3.:
     d+=3.25 if d>=345. else -3.25
    if d>=345 and d<358 and absf(x+405.)<3.:
     x+=3.25 if x>=-405 else -3.25
    var scale1:float=vigor*rng.randf_range(.64,1.43)*(.99+.23*sin(x*.31+d*.12)+.13*cos(d*.64))
    if d>990 and d<1094 and x< -172 and x> -399:
     scale1*=.18+.82*smoothstep(-.1,6.,bed(x,d)+1.33*sin(x*.9+d*.42)+.72*cos(d*2.))
    if d>1480 and d<1534 and absf(x+92.)<38.:
     scale1*=.16+.84*smoothstep(-.06,.45,surface(x,d)+.083*sin(x*1.25+d))
    for core:Vector3 in edge_list:
     if absf(d-core.y)>12. or absf(x-core.x)>12.:continue
     var margin:float=Vector2(x-core.x,(d-core.y)*1.23).length()/core.z
     var edge:float=margin+.13*sin(d*2.3+x*.9)
     scale1*=.24+.76*smoothstep(.66,1.35,edge)+.19*exp(-pow(absf(edge-1.42)*3.,2.))
    for c:Vector2 in groves:
     if absf(d-c.y)>115 or absf(x-c.x)>100:continue
     var edge:float=Vector2((x-c.x)/89.,(d-c.y)/103.).length()
     var margin:float=absf(x-c.x-winding(d-c.y))
     if edge<1. and margin<1.41+.31*sin(d*1.52):scale1*=.033
     elif edge<1.:scale1*=.35+.32*absf(sin(x*.23+d*.11))
    if beyond:scale1*=1.12
    var placement:Transform3D=Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*scale1),Vector3(x,surface(x,d),-d))
    placement.basis=root_basis(x,d,placement.basis)
    mm.set_instance_transform(n,placement)
    if roots_needed:transforms.append(placement)
    if scale1>.68 and buds<420 and sin(x*.52+d*.25)+cos(d*.69-x*.21)+sin(x*.124+d*.071)>1.35 and k%2==0:
     fm.set_instance_transform(buds,Transform3D(Basis(Vector3.UP,rng.randf()*6.28).scaled(Vector3.ONE*rng.randf_range(.84,1.58)),placement.origin))
     buds+=1
    n+=1
   patch.set_instance_shader_parameter("sparse_end",float(int(n*.36)))
   patch.set_meta("total",n)
   mm.visible_instance_count=int(n*density)
   fm.visible_instance_count=buds
   var flower_patch=MultiMeshInstance3D.new()
   flower_patch.multimesh=fm
   flower_patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   patch.add_child(flower_patch)
   patch.multimesh=mm
   patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   add_child(patch)
   cells[key]=patch
   if absf(key.x*24.+540.)>1150. or absf(key.y*24.-1134.)>1145.:drift(patch,key)
   if roots_needed:patch.set_meta("roots",transforms)
   if absf(i)<=2 and absf(j)<=2:streaming=true

func build_understory(patch:MultiMeshInstance3D,key:Vector2i,transforms:Array):
   var n:int=transforms.size()
   var site:Vector2=Vector2(key)*24.
   var grove:bool=false
   var nearest:float=INF
   for center in CENTERS+FORESTS:
    var gap=(Vector2(key)*24.-center).length_squared()
    if gap<nearest:
     nearest=gap
     site=center
     grove=center in FORESTS
   var outer:bool=absf(key.x*24.+540.)>1150. or absf(key.y*24.-1134.)>1145.
   if outer:
    # Short grass comes from the same accepted roots, keeping roads and water clear.
    var low=MultiMesh.new()
    low.transform_format=MultiMesh.TRANSFORM_3D
    low.mesh=low_sward
    low.instance_count=(n+2)/3
    var used=0
    for blade in range(0,n,3):
     var tr:Transform3D=transforms[blade]
     var size:float=clampf(tr.basis.y.length(),.39,1.3)
     var angle=blade*2.399963
     var v=tr.origin
     tr.basis=root_basis(v.x,-v.z,Basis(Vector3.UP,angle).scaled_local(Vector3(1.37,.98,1.19)*size))
     low.set_instance_transform(used,tr)
     used+=1
    if used:
     var buckets=[]
     for j in 16:buckets.append([])
     for j in used:
      var v=low.get_instance_transform(j)
      var coord=(Vector2(v.origin.x,-v.origin.z)-Vector2(key)*24.+Vector2(12,12))/6.
      buckets[clampi(int(coord.x),0,3)+4*clampi(int(coord.y),0,3)].append(v)
     for bucket in buckets:
      if bucket.is_empty():continue
      var layer=MultiMeshInstance3D.new()
      var group=MultiMesh.new()
      group.transform_format=MultiMesh.TRANSFORM_3D
      group.mesh=low_sward
      group.instance_count=bucket.size()
      for j in bucket.size():group.set_instance_transform(j,bucket[j])
      layer.multimesh=group
      layer.visibility_range_end=26.5+group.get_aabb().size.length()*.5
      layer.cast_shadow=0
      patch.add_child(layer)
    return
   if nearest<135.*135.:
    var clusters=[]
    for i in 36:clusters.append([])
    for blade in n:
     var tr:Transform3D=transforms[blade]
     var px:float=tr.origin.x+.27*tr.basis.x.x
     var pd:float=-tr.origin.z-.27*tr.basis.x.z
     var size:float=1.-smoothstep(81.,102.,Vector2(px,pd).distance_to(site))
     if grove:
      # Understory thins gradually inside the canopy and on the path.
      var radial_pos:Vector2=Vector2(px,pd)-site
      var radius:float=(radial_pos/Vector2(89.,103.)).length()+.048*sin(px*.27+pd*.14)
      var cover_band:float=(.84+.16*smoothstep(.46,.86,radius))*(1.-smoothstep(.96,1.20,radius))
      var edge:float=smoothstep(1.17,2.35,absf(radial_pos.x-winding(radial_pos.y)))
      size=cover_band*edge*(1.15+.14*sin(px*.84+pd*.38))
     if size<.04 or branch(px,pd,1.6):continue
     var waves:float=sin(px*1.41+sin(pd*.8)*2.)*cos(pd*.98+px*.33)
     var growth:float=1.08+.39*waves+.21*sin(pd*2.39-px*2.87)+.14*sin(px*41.+pd*23.)
     tr.basis=tr.basis.orthonormalized().rotated(Vector3.UP,1.72+waves).scaled(Vector3(1.12,growth,1.12)*size)
     tr.basis=root_basis(px,pd,tr.basis)
     tr.origin=Vector3(px,surface(px,pd),-pd)
     var bin_x=clampi(int(floor((px-key.x*24.+12.)/4.)),0,5)
     var bin_z=clampi(int(floor((pd-key.y*24.+12.)/4.)),0,5)
     clusters[bin_x+6*bin_z].append(tr)
    for group in clusters:
     if group.is_empty():continue
     var short_grass=MultiMesh.new()
     short_grass.transform_format=MultiMesh.TRANSFORM_3D
     short_grass.mesh=low_sward
     short_grass.instance_count=group.size()
     for j in group.size():short_grass.set_instance_transform(j,group[j])
     var cover=MultiMeshInstance3D.new()
     cover.multimesh=short_grass
     cover.extra_cull_margin=.4
     cover.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
     # Only skip a whole group once its nearest possible blade has faded.
     cover.visibility_range_end=26.5+short_grass.get_aabb().size.length()*.5
     patch.add_child(cover)

























var roots_tex
var drift_stone
var drift_mat
func drift(patch,key):
 var rnd=RandomNumberGenerator.new()
 rnd.seed=hash(key)+8051
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.mesh=drift_stone[0]
 mm.instance_count=96
 var count=0
 for cluster in 9:
  var base=Vector2(key)*24.+Vector2(rnd.randf_range(-11,11),rnd.randf_range(-11,11))
  var y=surface(base.x,base.y)
  var coast=y>2.8 and y<5.
  if not coast and rnd.randf()>.41:continue
  var radius=rnd.randf_range(.066,.22)
  for t in 10:
   var q=base+Vector2(rnd.randfn(0.,1.72),rnd.randfn(0.,.72))
   var h=surface(q.x,q.y)
   if h<2.88:continue
   var r=radius*rnd.randf_range(.18,1.15)
   var m=Basis(Vector3.UP,rnd.randf()*TAU).scaled_local(Vector3(r,.42*r,.71*r))
   mm.set_instance_transform(count,Transform3D(root_basis(q.x,q.y,m),Vector3(q.x,h-.06*r,-q.y))*drift_stone[1])
   count+=1
 if count==0:return
 mm.visible_instance_count=count
 var node=MultiMeshInstance3D.new()
 node.multimesh=mm
 node.material_override=drift_mat
 node.visibility_range_end=48.
 node.visibility_range_end_margin=6.
 patch.add_child(node)
# The detailed meshes are resident only within the transition halo. UV2.x
# carries the branch-by-branch handoff shared with the forest vertex shader.
var outer_trees={}
var mid_cells={}
var loaded_mids={}
const GROVE_SPAN=38.
const GROVE_FAR_LOD=.06
var atlas_far_crown=ShaderMaterial.new()
func outer_materials(eye):
 var center=Vector2i(floori(eye.x/GROVE_SPAN),floori(-eye.z/GROVE_SPAN))
 var next={}
 for x in range(center.x-2,center.x+3):
  for y in range(center.y-2,center.y+3):
   var key=Vector2i(x,y)
   if not mid_cells.has(key):continue
   var delta=(Vector2(eye.x,-eye.z)-(Vector2(key)+Vector2(.5,.5))*GROVE_SPAN).abs()-Vector2.ONE*.5*GROVE_SPAN
   if delta.max(Vector2.ZERO).length()>65.:continue
   next[key]=true
   if not loaded_mids.has(key):
    for pair in mid_cells[key]:
     pair[0].material_override=woods_mats[pair[1]]
     pair[0].lod_bias=1.
 for key in loaded_mids:
  if not next.has(key):
   for pair in mid_cells[key]:
    pair[0].material_override=atlas_far_crown
    pair[0].lod_bias=GROVE_FAR_LOD
 loaded_mids=next

var near_trees={}
var live_trees=[]
var halo_cell=Vector2i(88888,88888)
func outer_detail(eye):
 var focus=Vector2i(floori(eye.x/12.),floori(eye.z/12.))
 if focus==halo_cell:
  for t in live_trees:
   var dist=t.position.distance_squared_to(eye)
   t.visible=dist<21.55*21.55
  return
 live_trees.clear()
 halo_cell=focus
 outer_materials(eye)
 for cell in near_trees.keys():
  if (cell-focus).abs().x>3 or (cell-focus).abs().y>3:
   near_trees[cell].queue_free()
   near_trees.erase(cell)
 for x in range(focus.x-2,focus.x+3):
  for z in range(focus.y-2,focus.y+3):
   var cell=Vector2i(x,z)
   if near_trees.has(cell) or not outer_trees.has(cell):continue
   var tile=Node3D.new()
   near_trees[cell]=tile
   add_child(tile)
   for tree in outer_trees[cell]:
    var kind=tree[0]
    var tree_node=Node3D.new()
    tree_node.transform=tree[1]
    tile.add_child(tree_node)
    for mesh in branch_assets[kind]:
     var piece=MeshInstance3D.new()
     piece.mesh=mesh
     piece.lod_bias=1.65
     piece.extra_cull_margin=.25
     piece.material_override=woods_mats[2+int(kind>=4)]
     tree_node.add_child(piece)
 for tile in near_trees.values():
  for t in tile.get_children():
   live_trees.append(t)
   t.visible=t.position.distance_squared_to(eye)<21.55*21.55
# Join sector draws while carrying through the source LOD index buffers.
func joined_crown(layers):
 var merged=[]
 merged.resize(Mesh.ARRAY_MAX)
 var lods={}
 var start=0
 var sets=[]
 for mesh in layers:
  var raw=mesh.surface_get_arrays(0)
  for attr in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]:
   if merged[attr]==null:merged[attr]=raw[attr].slice(0,0)
   merged[attr].append_array(raw[attr])
  var raw_lod=mesh.get("_surfaces")[0].get("lods",[])
  var levels={0.:raw[Mesh.ARRAY_INDEX]}
  for i in range(0,raw_lod.size(),2):
   var indices=PackedInt32Array()
   for j in range(0,raw_lod[i+1].size(),2):indices.append(raw_lod[i+1].decode_u16(j))
   levels[raw_lod[i]]=indices
  for threshold in levels:
   if not lods.has(threshold):lods[threshold]=PackedInt32Array()
   var local_indices=levels[threshold]
   for j in local_indices.size():local_indices[j]+=start
   levels[threshold]=local_indices
  sets.append(levels)
  start+=raw[Mesh.ARRAY_VERTEX].size()
 for t in lods.keys():
  for sector in sets:
   var last=0.
   for boundary in sector:
    if boundary<=t and boundary>last:last=boundary
   lods[t].append_array(sector[last])
 merged[Mesh.ARRAY_INDEX]=lods[0.]
 lods.erase(0.)
 preload("res://grove_crown_lod.gd").install(merged,lods)
 var result=ArrayMesh.new()
 result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,merged,[],lods)
 return result
func atlas_props():
 atlas_far_crown.shader=preload("res://grove_atlas_far.gdshader")
 var items=preload("res://AtlasItems.res").get_data().to_float32_array()
 var west=West.new()
 var mat=west.make_rock_mat(preload("res://west_rock_albedo.png"),preload("res://west_rock_normal.png"),preload("res://west_rock_arm.png"),true,.079,1.3)
 var groups={}
 var parts=[]
 for n in 12:
  if n<2:
   parts.append([])
   # Use the existing forest mesh library without changing the original scenes.
   for form in 4:
    var kind=n*4+form
    assert(branch_assets.has(kind) and mid_assets.has(kind))
    var layers=[]
    layers.append([joined_crown(mid_assets[kind]),Transform3D.IDENTITY])
    parts[n].append(layers)
  else:parts.append([west.extract_mesh_info(load("res://WestBoulder%d.glb"%(n-2) if n<6 else "res://WestCliff%d.glb"%(n-6)))])
 drift_stone=parts[2][0]
 drift_mat=mat
 var ferns={}
 var fern=west.extract_mesh_info(load("res://Fern.glb"))
 var soil=PackedByteArray()
 soil.resize(4032*4032)
 for i in range(0,items.size(),6):
  var n=int(items[i])
  var x=items[i+1]
  var d=items[i+2]
  var r=items[i+3]
  var h=items[i+4]
  var y=surface(x,d)
  var key=Vector3i(floori(x/126.),floori(d/126.),n)
  var tr=Transform3D(Basis(Vector3.UP,items[i+5]).scaled_local(Vector3(r,h,r)),Vector3(x,y-h*(.17 if n>=2 else .23),-d))
  # Set existing boulders into their downhill shoulder; visual and collision share tr.
  if n>=2 and x> -450. and x< -120. and d>2750. and d<3040.:
   var reach=clampf(r*.56,1.3,7.)
   var low=minf(minf(surface(x-reach,d),surface(x+reach,d)),minf(surface(x,d-reach),surface(x,d+reach)))
   tr.origin.y-=clampf((y-low)*.63,0.,h*.32)
  if n<2:
   var form=absi(hash(Vector2i(roundi(x*7.),roundi(d*7.))))%4
   var kind=n*4+form
   var skew=sin(x*.37-d*.61)
   tr.origin.y=y-.21*h
   var spread=1. if n==1 else 1.12+.09*cos(x*.62+d*.038)
   tr.basis=tr.basis.scaled_local(Vector3((.9+.13*skew)*spread,1.-.092*skew,(.98-.10*skew)*spread))
   var cell=Vector2i(floori(x/12.),floori(-d/12.))
   if not outer_trees.has(cell):outer_trees[cell]=[]
   outer_trees[cell].append([kind,tr])
   key=Vector3i(floori(x/GROVE_SPAN),floori(d/GROVE_SPAN),12+kind)
   # Stem shadows and loose fern rings follow actual trunks, independent of tree LOD.
   var px=roundi((x+2520.)*.8)
   var pd=roundi((d+1722.)*.8)
   var radius=2.+1.99*r
   for j in range(-6,7):
    for k in range(-6,7):
     if px+j<0 or px+j>=4032 or pd+k<0 or pd+k>=4032:continue
     var shade=1.-smoothstep(.23,radius,Vector2((px+j)*1.25-x-2520.,(pd+k)*1.25-d-1722.).length())
     if shade>.0:
      var id=(pd+k)*4032+px+j
      soil[id]=maxi(soil[id],roundi(255.*shade))
   if y>3.35 and d<2590 and sin(x*8.+d*1.73)>.08:
    var zone=Vector2i(floori(x/48.),floori(d/48.))
    if not ferns.has(zone):ferns[zone]=[]
    for a in 6:
     var angle=items[i+5]+sin(a*1.57)*.95+.23*a
     var q=Vector2(x,d)+Vector2.from_angle(angle)*(.65+r*.36+.19*a)
     var height=surface(q.x,q.y)
     if height<3.16:continue
     var length_scale=.64+.35*sin(x*9.+a*6.87)
     var axes=Basis(Vector3.UP,angle+2.4*a).scaled_local(Vector3.ONE*length_scale)
     ferns[zone].append(Transform3D(axes,Vector3(q.x,height-.037,-q.y))*fern[1])
  if not groups.has(key):groups[key]=[]
  groups[key].append(tr)
  var body=StaticBody3D.new()
  var col=CollisionShape3D.new()
  if n<2:
   col.shape=CylinderShape3D.new()
   col.shape.radius=.24*r
   col.shape.height=5*h
   body.position=Vector3(x,y+2*h,-d)
  else:
   var mesh=parts[n][0][0]
   if not rock_shapes.has(mesh):rock_shapes[mesh]=mesh.create_trimesh_shape()
   col.shape=rock_shapes[mesh]
   body.transform=tr*parts[n][0][1]
  body.add_child(col)
  add_child(body)
 var floor_img=Image.create_from_data(4032,4032,false,Image.FORMAT_R8,soil)
 floor_img.generate_mipmaps()
 var forest_map=ImageTexture.create_from_image(floor_img)
 tiles[Vector2i.ZERO].material_override.set_shader_parameter("roots",forest_map)
 roots_tex=forest_map
 for zone in ferns:
  var plant=MultiMeshInstance3D.new()
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=fern[0]
  mm.instance_count=ferns[zone].size()
  for k in mm.instance_count:mm.set_instance_transform(k,ferns[zone][k])
  plant.multimesh=mm
  plant.visibility_range_end=89.
  plant.visibility_range_end_margin=14.
  plant.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
  add_child(plant)
 for key in groups:
  var layers=parts[int(key.z>=16)][(key.z-12)%4] if key.z>=12 else parts[key.z]
  for part in layers:
   var node=MultiMeshInstance3D.new()
   var mm=MultiMesh.new()
   mm.transform_format=MultiMesh.TRANSFORM_3D
   mm.mesh=part[0]
   mm.instance_count=groups[key].size()
   for j in mm.instance_count:mm.set_instance_transform(j,groups[key][j]*part[1])
   node.multimesh=mm
   if key.z>=12:
    var slot=int(key.z>=16)
    var cell=Vector2i(key.x,key.y)
    if not mid_cells.has(cell):mid_cells[cell]=[]
    mid_cells[cell].append([node,slot])
    node.material_override=atlas_far_crown
    node.lod_bias=GROVE_FAR_LOD
    node.extra_cull_margin=.25
   else:node.material_override=mat
   add_child(node)

