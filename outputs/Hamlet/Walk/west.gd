extends RefCounted
static func trail(u):
 return 1200.+smoothstep(830.,1060.,u)*(21.*sin((u-830.)*.012)+7.*sin(u*.027))
static func river(u):
 return 1039.+11.*sin((u-1194.)*.023)+6.*sin((u-1194.)*.051)
static func width(u):
 return 26.+5.*sin((u-1194.)*.03)+3.*sin(u*.058)
static func flat(u,d):
 return Vector2((u-1120.)/186.,(d-1236.)/121.).length()
static func height(u,d):
 var f=sin(u*.014+d*.008)+.66*sin(d*.026-u*.019)+.36*cos(.043*u+.035*d)
 var folds=sin(d*.057+f*1.7)*.58+.42*sin(.068*u+.023*d)
 var y=18.+9.*f+6.*folds+smoothstep(1340.,1610.,u)*(36.+19.*f)
 var margin=absf(d-1178.+17.*f)
 var gorge=1.-smoothstep(190.,435.,margin)
 var hill=10.+6.*f+4.*folds
 hill+=smoothstep(1288.,1450.,d+13.*f)*(90.+20.*f+9.*folds)
 hill+=smoothstep(0.,48.,1008.-d+4.*folds)*(97.+14.*f+12.*folds)
 hill+=smoothstep(1458.,1660.,u)*(55.+27.*f)
 y=lerpf(y,hill,gorge*smoothstep(780.,939.,u))
 y+=smoothstep(1850.,2190.,d)*(38.+22.*f)
 y=lerpf(7.,y,smoothstep(1.07,1.55,flat(u,d)))
 var h=8.+smoothstep(612.,735.,u)*6.-7.*smoothstep(812.,955.,u)+19.*smoothstep(1440.,1650.,u)
 y=lerpf(h,y,smoothstep(13.,71.,absf(d-trail(u))))
 var roof=exp(-pow((u-772.)/59.,4.))*smoothstep(12.,42.,absf(d-1200.))
 y+=roof*(32.+9.*f+6.*folds)
 var wall=exp(-pow((u-1395.)/115.,2.))
 y+=wall*(86.+17.*f)*smoothstep(142.,213.,absf(d-1177.))
 var shore=absf(d-river(u))-width(u)
 var waterbed=lerpf(1.1,7.,smoothstep(-6.,11.,shore))
 y=lerpf(y,waterbed,smoothstep(855.,917.,u)*(1.-smoothstep(10.,37.,shore)))
 return lerpf(7.,y,smoothstep(1.08,1.38,flat(u,d)))
var crowns=[]
var host
var slate_proc
var slate_cliff
var slate_boulder
var cliff_meshes=[]
var cliff_xforms=[]
var boulder_meshes=[]
var boulder_xforms=[]
var rock_buckets={}
var r=RandomNumberGenerator.new()
var trees=0
var stones=0
func new_batch():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 return {"st":st,"v":0}
func append_loft(batch,rows,col_rows=[]):
 var st:SurfaceTool=batch["st"]
 var base_v:int=batch["v"]
 var stride=rows[0].size()
 var rcount=rows.size()
 var has_col=col_rows.size()==rcount
 for i in rcount:
  var v_coord=float(i)/maxf(1.,float(rcount-1))
  for j in stride:
   st.set_uv(Vector2(2.*j/(stride-1)-1.,v_coord))
   if has_col:st.set_color(col_rows[i][j])
   st.add_vertex(rows[i][j])
   if i*j>0:
    var k=base_v+i*stride+j
    for idx in [k-stride-1,k-1,k,k-stride-1,k,k-stride]:st.add_index(idx)
 batch["v"]=base_v+rcount*stride
func commit_batch(batch,mat,tag,solid=false,backface=true):
 if batch["v"]==0:return
 var st:SurfaceTool=batch["st"]
 st.generate_normals()
 var mesh=MeshInstance3D.new()
 mesh.name=tag
 mesh.mesh=st.commit()
 mesh.material_override=mat
 host.add_child(mesh)
 if solid:
  mesh.create_trimesh_collision()
  if backface:
   for hit in mesh.find_children("*","CollisionShape3D",true,false):hit.shape.backface_collision=true
 else:mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func loft(rows,mat,tag,solid=false):
 var batch=new_batch()
 append_loft(batch,rows)
 commit_batch(batch,mat,tag,solid)
func make_rock_mat(alb,nrm,arm,has_vcol,tex_sc,nrm_str,warm_lift=1.0):
 var mat=ShaderMaterial.new()
 mat.shader=load("res://west_cliff.gdshader")
 mat.set_shader_parameter("rock_albedo",alb)
 mat.set_shader_parameter("rock_normal",nrm)
 mat.set_shader_parameter("rock_arm",arm)
 mat.set_shader_parameter("has_vcol",has_vcol)
 mat.set_shader_parameter("tex_scale",tex_sc)
 mat.set_shader_parameter("normal_strength",nrm_str)
 mat.set_shader_parameter("warm_lift",warm_lift)
 return mat
func extract_mesh_info(scene):
 var inst=scene.instantiate()
 var meshes=inst.find_children("*","MeshInstance3D",true,false)
 var m=meshes[0]
 var mesh_res=m.mesh
 var local_tr=Transform3D.IDENTITY
 var cur:Node=m
 while cur!=null and cur!=inst:
  if cur is Node3D:local_tr=cur.transform*local_tr
  cur=cur.get_parent()
 inst.free()
 return [mesh_res,local_tr]
func rock_region(u,d):
 if u<860.:return 0
 if u>=1260.:return 3
 return 1 if d<1160. else 2
func place_rock(is_cliff,idx,pos,rot_y,sc,solid=true,tilt_x=0.,tilt_z=0.,shadow=true):
 var list=cliff_meshes if is_cliff else boulder_meshes
 var xlist=cliff_xforms if is_cliff else boulder_xforms
 var mi=idx%list.size()
 var mesh_res=list[mi]
 var tr=Transform3D(Basis.from_euler(Vector3(tilt_x,rot_y,tilt_z)).scaled_local(sc),pos)*xlist[mi]
 var reg=rock_region(-pos.x,-pos.z)
 var key=Vector4i(reg,mi,1 if is_cliff else 0,1 if shadow else 0)
 if not rock_buckets.has(key):rock_buckets[key]=[]
 rock_buckets[key].append(tr)
 if solid:
  if not host.rock_shapes.has(mesh_res):host.rock_shapes[mesh_res]=mesh_res.create_trimesh_shape()
  var body=StaticBody3D.new()
  body.transform=tr
  var hit=CollisionShape3D.new()
  hit.shape=host.rock_shapes[mesh_res]
  body.add_child(hit)
  host.add_child(body)
 stones+=1
func flush_rock_batches():
 var batch_count=0
 for key in rock_buckets.keys():
  var list:Array=rock_buckets[key]
  if list.is_empty():continue
  var is_cliff=key.z==1
  var mesh_res=(cliff_meshes if is_cliff else boulder_meshes)[key.y]
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=mesh_res
  mm.instance_count=list.size()
  for i in list.size():mm.set_instance_transform(i,list[i])
  var mmi=MultiMeshInstance3D.new()
  mmi.name=("WCliff_%d_%d_%d"%[key.x,key.y,key.w]) if is_cliff else ("WBould_%d_%d_%d"%[key.x,key.y,key.w])
  mmi.multimesh=mm
  mmi.material_override=slate_cliff if is_cliff else slate_boulder
  mmi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if key.w==1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  host.add_child(mmi)
  batch_count+=1
 print("West rock MultiMesh batches ",batch_count)
func place_cliff(idx,u,d,rx,rz,cap_y,rot_y,bury=6.,solid=true,tilt_x=0.,tilt_z=0.):
 # Sample 5-point minimum base across wider footprint so steep canyon faces never leave floating rock undersides.
 var base=host.surface(-u,d)
 base=minf(base,host.surface(-u,d+rz*.62))
 base=minf(base,host.surface(-u,d-rz*.62))
 base=minf(base,host.surface(-u+rx*.62,d))
 base=minf(base,host.surface(-u-rx*.62,d))
 var eff_h=maxf(4.5,cap_y-(base-bury))
 var sy=eff_h/1.22
 var pos=Vector3(-u,cap_y-sy,-d)
 place_rock(true,idx,pos,rot_y,Vector3(rx,sy,rz),solid,tilt_x,tilt_z)
 return Vector3(-u,cap_y,-d)
func vault(center,depth,half,high,thick,mid):
 var rows=[]
 var cave=half<30.
 var slices=48 if cave else 40
 for i in slices+1:
  var v=float(i)/slices
  var u=center+depth*(v-.5)
  var wave=sin(v*9.)*.06+.04*cos(v*17.)
  var end_taper=(.34+.66*sin(PI*v)) if cave else 1.
  var row=[]
  for j in 97:
   var inner=j<=48
   var a=PI*(float(j)/48. if inner else float(96-j)/48.)
   # Subtle stepped angular rock cross-section gives sculpted arch facets without smooth tube look.
   var raw_rib=sin(7.*a+4.*v)+.56*sin(a*18.-v*6.)+.36*cos(a*36.+v*15.)
   var chiseled=(.62*raw_rib+.38*round(raw_rib*2.5)/2.5)*end_taper
   var f=.032*chiseled+.012*sin(j*14.1+i*.82)*end_taper
   var mouth_taper=1. if inner or not cave else (1.-.36*pow(1.-sin(PI*v),2.2))
   var rad=(half+(0. if inner else thick*1.52*mouth_taper))*(1.+wave+f)
   var d=mid+cos(a)*rad+high*.054*sin(2.*a+v)
   var y=(11. if cave else -12.)+sin(a)*(high+(0. if inner else thick*mouth_taper))*(1.+f+.037*cos(v*11.+a))
   if not cave:
    y+=sin(a)*(8.5*sin(3.2*a)+4.2*cos(5.8*a+v))
    if not inner:y+=sin(a)*(6.2*sin(a*3.)+2.8*cos(a*5.+v*2.))
   row.append(Vector3(-u-(2.*v-1.)*(1.6 if cave else 8.5)*(.30*chiseled+.16*cos(j*3.)),y,-d))
  row.append(row[0])
  rows.append(row)
 crowns.append(rows)
 loft(rows,slate_proc,"Tunnel" if cave else "SkyBridge",true)
 # Smooth multi-ring rock lips prevent faceted banding on cave entrances & arch faces.
 var lip_steps=14 if cave else 12
 for end in [0,slices]:
  var rim=[]
  for i in lip_steps:
   var row=[]
   var v=float(i)/float(lip_steps-1)
   var arch_bulge=sin(PI*v)
   for j in 49:
    var pt=rows[end][j].lerp(rows[end][96-j],v)
    var relief=(.88+.16*cos(j*.55)+.09*sin(v*TAU+j*.22))*arch_bulge
    var sign_x=-1. if end else 1.
    pt.x+=sign_x*(relief*(1.8 if cave else 12.5)-(v*v*7.5 if cave else 0.))
    row.append(pt)
   rim.append(row)
  loft(rim,slate_proc,"Lip",true)
func fall_point(t,d_off,y_off,t_bias=0.):
 # Natural 2-bounce cliff-hugging cascade with per-stream variation.
 var tb=clampf(t+t_bias*sin(PI*t),0.,1.)
 var pts=[[0.,952.,97.8],[0.12,963.,93.4],[0.45,983.5,42.2],[0.52,989.5,39.4],[0.81,1004.5,12.2],[1.0,1018.5,2.2]]
 for idx in pts.size()-1:
  var p0=pts[idx]
  var p1=pts[idx+1]
  if tb<=p1[0] or idx==pts.size()-2:
   var s=clampf((tb-p0[0])/(p1[0]-p0[0]),0.,1.)
   var dd
   var yy
   if idx==1 or idx==3 or idx==4:
    dd=lerpf(p0[1],p1[1],pow(s,.78))
    yy=lerpf(p0[2],p1[2],s*s*(1.45-.45*s))
   else:
    dd=lerpf(p0[1],p1[1],s)
    yy=lerpf(p0[2],p1[2],s*s*(3.-2.*s))
   var arch=sin(PI*t)
   return Vector2(dd+d_off*arch,yy+y_off*arch)
 return Vector2(1018.5,2.2)
func water():
 var mat=ShaderMaterial.new()
 mat.shader=load("res://west_river.gdshader")
 var rows=[]
 for i in 433:
  var u=850.+i*2.
  var row=[]
  for j in 15:
   var d=river(u)+(j/7.-1.)*(width(u)+4.)
   row.append(Vector3(-u,3.,-d))
  rows.append(row)
 loft(rows,mat,"Jade")
 # Upper feeder stream emerging from the headwall notch onto the falls lip.
 var feeder=[]
 for i in 22:
  var s=float(i)/21.
  var d=lerpf(920.,955.,s)
  var w=lerpf(9.5,14.5,smoothstep(.15,.95,s))
  var row=[]
  for j in 11:
   var f=j/5.-1.
   var u=1194.+f*w+2.2*sin(s*3.5)
   var g=host.surface(-u,d)
   var y=lerpf(g+.45,97.8,smoothstep(.72,1.,s))
   row.append(Vector3(-u,y,-d))
  feeder.append(row)
 loft(feeder,mat,"Feeder")
 # Batched multi-tier translucent waterfall curtains hugging & splitting off rock terraces.
 var falls_mat=ShaderMaterial.new()
 falls_mat.shader=load("res://west_falls.gdshader")
 var fbatch=new_batch()
 var streams=[
  [-11.8,-3.6,1.3,3.1,-1.0,-.4,.76,.11,-.04],
  [-6.8,-2.1,2.6,5.5,.3,.5,.92,.29,-.02],
  [-1.2,-.3,4.3,7.9,1.3,1.0,.96,.47,.01],
  [3.6,1.6,3.1,6.0,.8,.5,.92,.63,.03],
  [8.4,3.1,1.9,4.0,-.3,-.2,.82,.78,.04],
  [-15.0,-4.2,.8,1.7,-1.4,-.7,.60,.89,-.05],
  [12.2,3.6,.9,2.0,-.7,-.5,.64,.97,.05]
 ]
 for s_idx in streams.size():
  var sp=streams[s_idx]
  var srows=[]
  var crows=[]
  for i in 65:
   var t=float(i)/64.
   var pt=fall_point(t,sp[4],sp[5],sp[8])
   var fan=smoothstep(.40,.95,t)
   var half_w=lerpf(sp[2],sp[3],pow(t,.85))*(1.+.24*exp(-pow((t-.48)/.11,2.))+.22*exp(-pow((t-.82)/.10,2.)))
   var deflect=sp[1]*fan+1.3*sin(t*5.2+s_idx*1.7)*smoothstep(.35,.9,t)
   var imp=clampf(exp(-pow((t-.45)/.075,2.))*.95+exp(-pow((t-.80)/.07,2.))*.85+smoothstep(.88,1.,t),0.,1.)
   var row=[]
   var crow=[]
   for j in 13:
    var f=j/6.-1.
    var u=1194.+sp[0]+deflect+f*half_w
    var curve_d=pt.x+(.42-.42*f*f)*(1.4+1.1*imp)+.35*sin(j*.7+t*8.+s_idx)
    var curve_y=pt.y+.28*cos(t*9.+s_idx)
    row.append(Vector3(-u,curve_y,-curve_d))
    crow.append(Color(sp[7],imp,sp[6],1.))
   srows.append(row)
   crows.append(crow)
  append_loft(fbatch,srows,crows)
 commit_batch(fbatch,falls_mat,"Cascade",false)
func plant(tree,u,d,y,size):
 # Keep waterfall water-curtain chute clear while preserving the RNG sequence for all other trees.
 var sy=size*r.randf_range(.93,1.44)
 var ry=r.randf()*TAU
 if absf(u-1194.)<19. and d>946. and d<1015.:
  tree.queue_free()
  return
 host.add_child(tree)
 tree.position=Vector3(-u,y-.22*size,-d)
 tree.scale=Vector3(size,sy,size)
 tree.rotation.y=ry
 host.field_tree(tree)
 var body=StaticBody3D.new()
 host.add_child(body)
 body.position=tree.position+Vector3.UP*2.
 var hit=CollisionShape3D.new()
 hit.shape=CylinderShape3D.new()
 hit.shape.radius=.27*size
 hit.shape.height=5.2
 body.add_child(hit)
 trees+=1
func clear(u,d):
 return u<608. or u>1640. or d<12. or d>2260. or flat(u,d)<1.1 or absf(d-trail(u))<6. or (u>838. and absf(d-river(u))<width(u)+3.) or (absf(u-772.)<63. and absf(d-1200.)<34.)
func populate(parent,sap,fir,rock_mat):
 host=parent
 var tex_alb=preload("res://west_rock_albedo.png")
 var tex_nrm=preload("res://west_rock_normal.png")
 var tex_arm=preload("res://west_rock_arm.png")
 slate_proc=make_rock_mat(tex_alb,tex_nrm,tex_arm,false,.040,1.25,1.16)
 slate_cliff=make_rock_mat(tex_alb,tex_nrm,tex_arm,true,.048,1.35,1.02)
 slate_boulder=make_rock_mat(tex_alb,tex_nrm,tex_arm,true,.115,1.35,1.02)
 cliff_meshes=[]
 cliff_xforms=[]
 for k in 6:
  var info=extract_mesh_info(load("res://WestCliff%d.glb"%k))
  cliff_meshes.append(info[0])
  cliff_xforms.append(info[1])
 boulder_meshes=[]
 boulder_xforms=[]
 for k in 4:
  var info=extract_mesh_info(load("res://WestBoulder%d.glb"%k))
  boulder_meshes.append(info[0])
  boulder_xforms.append(info[1])
 rock_buckets={}
 r.seed=628019
 vault(773.,88.,13.,17.,13.,1200.)
 vault(1395.,81.,189.,143.,47.,1177.)
 water()
 # Main scattered canyon cliff outcrops & talus clusters (exact RNG sequence preserved).
 for i in 144:
  var u=r.randf_range(640.,1620.)
  var d=r.randf_range(62.,2220.)
  var span=r.randf_range(2.2,8.8)
  if i<53:
   u=r.randf_range(884.,1610.)
   d=r.randf_range(1368.,1422.) if i%2 else r.randf_range(964.,998.)
   span=r.randf_range(9.,23.)
  elif i<76:
   u=r.randf_range(712.,834.)
   d=1200.+(1. if i%2 else -1.)*r.randf_range(26.,42.)
   span=r.randf_range(8.,15.)
  if flat(u,d)<1.22 or absf(d-trail(u))<span*1.52+6. or (absf(u-1194.)<23. and d<1030.):continue
  for j in 4:
   var size=span*[1.,.65,.36,.17][j]
   var a=u+j*span*.46
   var b=d+sin(j*3.7)*.32*span
   var hy=r.randf_range(.72,1.58)
   var big=size>=5.0
   var y=host.surface(-a,b)
   if big:
    y=minf(y,host.surface(-a,b+size*.65))
    y=minf(y,host.surface(-a,b-size*.65))
    y=minf(y,host.surface(-a+size*.45,b))
    y=minf(y,host.surface(-a-size*.45,b))
   else:
    y=minf(y,host.surface(-a,b+size*.52))
    y=minf(y,host.surface(-a,b-size*.52))
    y=minf(y,host.surface(-a+size*.45,b))
    y=minf(y,host.surface(-a-size*.45,b))
   var sc_vec=Vector3(size,size*hy,size*.82)
   var rot_y=.25*sin(i)+j*.16+((i*1.7+j*1.1) if big else 0.)
   place_rock(big,i+j,Vector3(-a,y-(.48 if big else .30)*size,-b),rot_y,sc_vec,size>.8,0.,0.,size>=3.2)
 for i in 129:
  var u=r.randf_range(632.,1622.)
  var d=r.randf_range(30.,2240.)
  var num=8
  if i<19:
   u=r.randf_range(876.,1180.)
   d=r.randf_range(575.,799.)
   num=28
  elif i<35:
   u=r.randf_range(852.,1594.)
   d=r.randf_range(1337.,1460.) if i%2 else r.randf_range(945.,1007.)
  elif i<45:
   u=r.randf_range(659.,900.)
   d=r.randf_range(1150.,1250.)
  for k in num:
   var a=u+r.randfn(0.,34.)
   var b=d+r.randfn(0.,26.)
   if clear(a,b) or host.crowded(-a,b,3.1):continue
   var y=host.surface(-a,b)
   var pine=r.randf()<(.32 if i<19 else .62)
   plant((fir if pine else sap).instantiate(),a,b,y,r.randf_range(1.3,2.42))
 # Sculpted cliff buttresses & deeply anchored crest monoliths on cave and SkyBridge.
 for cave in [false,true]:
  var mid=1200. if cave else 1177.
  for i in 80:
   var ring=crowns[0 if cave else 1]
   var slice=r.randi_range(1,ring.size()-2)
   var ix=r.randi_range(52,92)
   var anchor=ring[slice][ix]
   var u=-anchor.x
   var d=-anchor.z
   var y=anchor.y
   var a=PI*(96-ix)/48.
   var size=r.randf_range(2.1,6.7) if cave else r.randf_range(8.,23.)
   var rot_y=r.randf()*TAU
   if y<host.surface(-u,d):continue
   if cave:
    place_rock(false,i,Vector3(-u,y-size*.28,-d),rot_y,Vector3(size*1.32,size*.82,size*1.18),true)
   else:
    var crest=smoothstep(.55,1.,sin(a))
    var flank=smoothstep(.22,.58,sin(a))
    var eff_s=size*lerpf(.62,1.,flank)
    var d_adj=lerpf(d,mid,-.05*(1.-flank))
    var pick=[0,1,2,4,5][i%5]
    place_rock(true,pick,Vector3(-u,y-eff_s*(.54+.14*crest),-d_adj),rot_y,Vector3(eff_s*1.08,eff_s*(.88-.12*crest),eff_s*.96),true)
   if i%3==0 and sin(a)>.76:
    plant(fir.instantiate(),u,d,y+size*(.055 if cave else .025),1.14 if cave else 1.83)
 # Riverbank chiseled boulders.
 for j in 130:
  var u=r.randf_range(902.,1640.)
  var d=river(u)+(1. if j%2 else -1.)*(width(u)+r.randf_range(1.,6.))
  var size=r.randf_range(.53,3.6)
  var rot_y=r.randf()*TAU
  place_rock(false,j,Vector3(-u,host.surface(-u,d)-.24*size,-d),rot_y,Vector3(size*1.18,size*.72,size*.95),size>.8,0.,0.,size>=3.2)
 # Broken cliffs and small trees flanking the river canyon south wall.
 for i in 122:
  var a=r.randf_range(892.,1578.)
  var d=river(a)-width(a)-r.randf_range(4.,19.)
  if absf(a-1194.)<24. or host.crowded(-a,d,1.95):continue
  var y=host.surface(-a,d)
  if y<3.7 or absf(y-host.surface(-a,d+2.))>3.:continue
  plant((fir if i%4==0 else sap).instantiate(),a,d,y,r.randf_range(.72,1.64))
 for i in 47:
  var u=r.randf_range(926.,1540.)
  var d=river(u)-width(u)-r.randf_range(16.,52.)
  if absf(u-1194.)<20.:continue
  var size=r.randf_range(3.,12.)
  var by=minf(host.surface(-u,d),minf(host.surface(-u,d+size*.52),host.surface(-u,d-size*.52)))
  place_rock(true,i,Vector3(-u,by-size*.38,-d),u*.07+i*1.1,Vector3(size*1.38,size*1.08,size*.94),true,0.,.08*sin(u*.031))
 # Cave floor margin talus boulders (strictly clear of road center).
 for i in 97:
  var u=r.randf_range(720.,828.)
  var d=1200.+(-1. if i%2 else 1.)*r.randf_range(6.8,13.)
  var size=r.randf_range(.24,2.21)
  var hy=r.randf_range(.36,1.23)
  var rot_y=r.randf()*TAU
  place_rock(false,i,Vector3(-u,host.surface(-u,d)-.12*size,-d),rot_y,Vector3(size*1.08,size*hy*.82,size*.88),size>.8,0.,0.,false)
 var extra=0
 for i in 200:
  if extra>=32:break
  var a=r.randf_range(468.,551.)
  var d=r.randf_range(1730.,2220.)
  if host.crowded(-a,d,3.):continue
  plant(fir.instantiate(),a,d,host.surface(-a,d),r.randf_range(.86,1.72))
  extra+=1
 print("North west link ",extra)
 trees-=extra
 print("West woodland ",trees," stone ",stones)
 embellish(sap,fir)
func embellish(sap,fir):
 r.seed=923322
 # Side canyon sculpted cliff monoliths (exact RNG sequence preserved; flat oval guarded).
 for side in [-1,1]:
  var base_rot=0. if side<0 else PI
  for i in 36:
   var u=900.+i*18.8+r.randf_range(-7.,7.)
   var d=river(u)-width(u)-r.randf_range(16.,39.) if side<0 else 1398.+r.randf_range(-6.,33.)
   if side<0 and absf(u-1194.)<37.:continue
   var width1=r.randf_range(12.,30.)
   var depth1=r.randf_range(11.,21.)
   if side>0:depth1=minf(depth1,19.)
   var hh=r.randf_range(10.,35.)
   var tl=r.randf_range(-.42,.42)
   var pick=[0,1,2,3,4,5][i%6]
   var cap=place_cliff(pick,u,d,width1,depth1,host.surface(-u,d)+hh,base_rot+tl*.9+i*.7,6.5,true)
   if i%4!=1:plant((sap if i%3 else fir).instantiate(),-cap.x,-cap.z,cap.y-.95,r.randf_range(1.14,1.88))
  for i in 7:
   var d=1177.+side*(191.+i*9.)
   var u=1320.+r.randf_range(-14.,24.)
   var pick=[4,0,2][i%3]
   var cap=place_cliff(pick,u,d,34.,24.,host.surface(-u,d)+24.+i*4.,base_rot+.35*side+i*.5,8.,true)
   plant(fir.instantiate(),-cap.x,-cap.z,cap.y-1.2,1.86)
 for i in 156:
  var u=r.randf_range(914.,1586.)
  var d=river(u)-width(u)-r.randf_range(36.,108.)
  if absf(u-1194.)<21. or not absf(host.surface(-u,d)-host.surface(-u,d+2.))<2.7:continue
  if not host.crowded(-u,d,2.7):plant((fir if i%3 else sap).instantiate(),u,d,host.surface(-u,d),r.randf_range(.9,2.))
 var fern=load("res://Fern.glb")
 var leaves=load("res://Litter.glb")
 for i in 115:
  var u=r.randf_range(861.,1188.)
  var d=r.randf_range(567.,811.)
  for j in 9:
   var a=u+r.randfn(0.,3.6)
   var b=d+r.randfn(0.,3.2)
   if absf(a-1025.)<43. and absf(b-695.)<22.:b+=r.randf_range(-1.,1.)
   var pos=Vector3(-a,host.surface(-a,b),-b)
   host.floor_scatter(fern if j%3 else leaves,pos+Vector3.UP*(-.06 if j%3 else .03),r.randf()*TAU,r.randf_range(.56,1.56))
 for i in 178:
  var a=r.randf_range(990.,1063.)
  var b=r.randf_range(660.,730.)
  var pos=Vector3(-a,host.surface(-a,b),-b)
  host.floor_scatter(fern if i%4 else leaves,pos+Vector3.UP*(-.058 if i%4 else .04),r.randf()*TAU,r.randf_range(.8,1.92))
 for i in 98:
  var a=r.randf_range(935.,1482.)
  var b=r.randf_range(897.,956.) if i%2 else r.randf_range(1447.,1514.)
  if absf(a-1194.)<17. or host.crowded(-a,b,2.6):continue
  plant(sap.instantiate(),a,b,host.surface(-a,b),r.randf_range(1.65,2.18))
 # --- Dedicated Round 3/4 RNG (preserves existing tree & rock RNG) ---
 var r3=RandomNumberGenerator.new()
 r3.seed=307419
 # 1. Waterfall headwall notch, stepped wet ledges & flanking sculpted cliff amphitheater.
 place_cliff(1,1171.,955.,17.,14.,109.,-.35,8.)
 place_cliff(0,1218.,954.,18.,15.,111.,.42,8.)
 # Mid-cliff broad sculpted wet ledge (d=986, top Y=38.2 — cleanly under water spill at Y=39.4..42.2).
 place_cliff(2,1193.,986.,21.,10.,38.2,.08,7.)
 # Lower wet sculpted boulder shelves flanking the cascade & right backwall wrap.
 place_cliff(3,1176.,1000.,10.,7.5,11.0,-.28,5.)
 place_cliff(2,1210.,1000.,11.,8.0,11.6,.34,5.)
 place_cliff(0,1214.,993.,12.5,9.0,25.5,.25,6.)
 # Flanking left & right sculpted waterfall cliff terraces.
 for spec in [
  [0,1156.,974.,21.,14.,79.,-.24],
  [2,1132.,979.,23.,15.,68.,.18],
  [4,1105.,983.,24.,15.,56.,-.12],
  [3,1146.,996.,17.,10.,27.,.22],
  [2,1118.,998.,19.,11.,24.,-.16],
  [1,1168.,989.,15.,10.,47.,.31],
  [0,1221.,980.,19.,13.,74.,-.29],
  [5,1235.,995.,17.,11.,34.,.15]
 ]:
  place_cliff(spec[0],spec[1],spec[2],spec[3],spec[4],spec[5],spec[6],7.)
 # Wet splash boulders ringing both sides of waterfall plunge pool.
 for i in 16:
  var left_side=i%2==0
  var bu=(1174.+r3.randf_range(-10.,6.)) if left_side else (1214.+r3.randf_range(-5.,11.))
  var bd=1004.+r3.randf_range(-4.,14.)
  var bsz=r3.randf_range(1.6,4.8)
  place_rock(false,i,Vector3(-bu,host.surface(-bu,bd)-.28*bsz,-bd),r3.randf()*TAU,Vector3(bsz*1.25,bsz*.76,bsz*.98),true)
 # 2. SkyBridge south & north monumental sculpted shoulder buttresses (closing cliff-arch seams).
 for spec in [
  [4,1346.,976.,26.,19.,128.,.25],
  [0,1368.,968.,28.,21.,158.,-.18],
  [1,1418.,972.,27.,20.,146.,.42],
  [4,1352.,1384.,27.,20.,112.,PI-.22],
  [2,1388.,1392.,30.,22.,134.,PI+.14],
  [0,1426.,1386.,28.,21.,126.,PI-.31]
 ]:
  place_cliff(spec[0],spec[1],spec[2],spec[3],spec[4],spec[5],spec[6],9.)
 # 3. Layered waterfall spray mist in a single MultiMeshInstance3D.
 var mist_specs=[]
 for i in 10:
  mist_specs.append([Vector3(-1194.+r3.randf_range(-13.,13.),r3.randf_range(39.,50.),-987.+r3.randf_range(-3.,5.)),Vector2(r3.randf_range(11.,19.),r3.randf_range(9.,15.)),r3.randf()*TAU,r3.randf_range(.32,.46),r3.randf_range(.28,.44)])
 for i in 10:
  mist_specs.append([Vector3(-1194.+r3.randf_range(-15.,15.),r3.randf_range(11.,20.),-1006.+r3.randf_range(-4.,4.)),Vector2(r3.randf_range(12.,20.),r3.randf_range(9.,15.)),r3.randf()*TAU,r3.randf_range(.34,.48),r3.randf_range(.30,.46)])
 for i in 22:
  mist_specs.append([Vector3(-1194.+r3.randf_range(-20.,20.),r3.randf_range(4.2,15.5),-1018.+r3.randf_range(-5.,8.)),Vector2(r3.randf_range(15.,26.),r3.randf_range(11.,18.)),r3.randf_range(.0,TAU),r3.randf_range(.30,.44),r3.randf_range(.22,.36)])
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.use_custom_data=true
 var qm=QuadMesh.new()
 qm.size=Vector2(1.,1.)
 mm.mesh=qm
 mm.instance_count=mist_specs.size()
 for idx in mist_specs.size():
  var sp=mist_specs[idx]
  mm.set_instance_transform(idx,Transform3D(Basis.from_scale(Vector3(sp[1].x,sp[1].y,1.)),sp[0]))
  mm.set_instance_custom_data(idx,Color(sp[2],sp[3],sp[4],0.))
 var mist=MultiMeshInstance3D.new()
 mist.name="FallsMist"
 mist.multimesh=mm
 var mist_mat=ShaderMaterial.new()
 mist_mat.shader=load("res://west_spray.gdshader")
 mist.material_override=mist_mat
 mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 mist.extra_cull_margin=24.
 host.add_child(mist)
 # 4. West Original Woods floor grounding: sculpted chiseled mossy boulders & clustered ferns/litter.
 for i in 48:
  var su=r3.randf_range(975.,1110.)
  var sd=r3.randf_range(650.,750.)
  if clear(su,sd):continue
  var ssz=r3.randf_range(.28,.72)
  place_rock(false,i,Vector3(-su,host.surface(-su,sd)-.20*ssz,-sd),r3.randf()*TAU,Vector3(ssz*1.32,ssz*.62,ssz*.98),false,0.,0.,false)
  if i%2==0:
   for k in 2:
    var fu=su+r3.randf_range(-1.8,1.8)
    var fd=sd+r3.randf_range(-1.8,1.8)
    host.floor_scatter(fern,Vector3(-fu,host.surface(-fu,fd)-.055,-fd),r3.randf()*TAU,r3.randf_range(.65,1.45))
 for i in 90:
  var fu=r3.randf_range(1012.,1066.)
  var fd=r3.randf_range(680.,722.)
  var fpos=Vector3(-fu,host.surface(-fu,fd),-fd)
  host.floor_scatter(fern if i%3!=0 else leaves,fpos+Vector3.UP*(-.055 if i%3!=0 else .03),r3.randf()*TAU,r3.randf_range(.72,1.65))
 # 5. Sculpted chiseled cave entrance framing (tightly embedded into flanks, ZERO floating wings over grass!).
 place_cliff(0,728.,1175.,11.,11.,34.,.22,8.)
 place_cliff(1,728.,1225.,11.,11.,35.,-.25,8.)
 place_cliff(4,724.,1160.,13.,12.,28.,-.42,8.)
 place_cliff(4,724.,1240.,13.,12.,29.,PI+.38,8.)
 # East entrance sculpted overhanging rock brow anchored deeply across both flanking pillars (clear of arch crown).
 var brow_sy_e=10.5
 place_rock(true,3,Vector3(-729.,29.4+.22*brow_sy_e,-1200.),PI*.5,Vector3(14.,brow_sy_e,8.5),true)
 # West exit framing monoliths & crown brow (clear of Cave.png arch top).
 place_cliff(1,818.,1175.,11.,11.,33.,PI-.24,8.)
 place_cliff(0,818.,1225.,11.,11.,34.,PI+.22,8.)
 var brow_sy_w=10.0
 place_rock(true,3,Vector3(-817.,29.6+.22*brow_sy_w,-1200.),-PI*.5,Vector3(14.,brow_sy_w,8.5),true)
 flush_rock_batches()
 print("West dressed ",trees," trees ",stones," rocks")
