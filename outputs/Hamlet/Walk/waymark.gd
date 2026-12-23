extends Node3D
# Regional landmarks. Local +Z follows the long axis of the wetland crossing.
const UP=Vector3.UP
const R=Vector3.RIGHT
const Z=Vector3.BACK
var deep=Color(.085,.038,.021)
var beam=Color(.225,.09,.042)
var wood=Color(.32,.154,.071)
var trim=Color(.087,.202,.193,.68)
var brass=Color(.72,.384,.098,.68)
var rope=Color(.45,.294,.137)
var slate=Color(.085,.153,.171,.82)
var plaster=Color(.75,.614,.412,.83)
var sail=Color(.87,.72,.399,.31)
var red=Color(.592,.088,.037,.31)
var lamp=Color(.995,.488,.107,.03)
var rng=RandomNumberGenerator.new()
var st
var rotor
var mat=ShaderMaterial.new()
func begin():
 st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
func quad(a,b,c,d,tone):
 var normal=(c-a).cross(b-a).normalized()
 var u=a.distance_to(b)
 var v=b.distance_to(c)
 for j in [0,1,2,0,2,3]:
  st.set_normal(normal)
  st.set_color(tone)
  st.set_uv([Vector2.ZERO,Vector2(u,0),Vector2(u,v),Vector2(0,v)][j])
  st.add_vertex([a,b,c,d][j])
func strut(a,b,width,height,tone):
 var axis=(b-a).normalized()
 var w=axis.cross(R if absf(axis.y)>.98 else UP).normalized()*width*.5
 var h=axis.cross(w).normalized()*height*.5
 var e=[w+h,w-h,-w-h,h-w]
 for j in 4:quad(a+e[j],b+e[j],b+e[(j+1)%4],a+e[(j+1)%4],tone)
 quad(a+e[3],a+e[2],a+e[1],a+e[0],tone)
 quad(b+e[0],b+e[1],b+e[2],b+e[3],tone)
func pole(a,b,r,s,tone,count=10):
 var dir=(b-a).normalized()
 var arm=dir.cross(Z if absf(dir.z)<.94 else R).normalized()
 for i in count:
  var u=arm.rotated(dir,TAU*i/count)
  var v=arm.rotated(dir,TAU*(i+1)/count)
  quad(a+r*u,b+s*u,b+s*v,a+r*v,tone)
  quad(b,b+s*v,b+s*u,b,tone)
func commit(parent,label):
 var o=MeshInstance3D.new()
 o.name=label
 st.index()
 o.mesh=st.commit()
 o.material_override=mat
 parent.add_child(o)
 return o
func node(label,pos,angle=0.):
 var o=Node3D.new()
 add_child(o)
 o.name=label
 o.position=pos
 o.rotation.y=angle
 return o
func deck(z):
 return 4.78+1.38*cos(z*PI/80.)-.00046*z*z+.62*smoothstep(16.,35.,absf(z))
func width(z):
 return 2.12+1.53*(1.-smoothstep(4.,10.,absf(z)))
func baluster(x,z,tall):
 var a=Vector3(x,deck(z),z)
 var b=a+UP*(3.62 if tall else 1.12)
 pole(Vector3(x,1.28,z),b,.158,.12,deep)
 for k in [.12,.24,.88,1.04]:pole(a+UP*k,a+UP*(k+.067),.16,.16,brass if k>.9 else trim)
 pole(b,b+UP*.12,.19,.14,brass,8)
 if not tall:return
 var w=R*signf(x)
 strut(b-.22*UP-.32*w,b-.22*UP+1.06*w,.14,.16,wood)
 strut(b-.98*UP,b-.26*UP+.71*w,.101,.095,beam)
 var p=b+.78*w-.28*UP
 pole(p,p-.32*UP,.023,.023,rope)
 pole(p-.37*UP,p-.455*UP,.064,.36,slate,8)
 pole(p-.45*UP,p-1.06*UP,.238,.201,lamp,8)
 for k in 8:
  var offset=Vector3(cos(k*PI/4.),0,sin(k*PI/4.))
  pole(p-.45*UP+offset*.239,p-1.06*UP+offset*.208,.014,.014,deep,5)
 pole(p-1.06*UP,p-1.14*UP,.26,.15,brass)
 pole(p-1.14*UP,p-1.48*UP,.02,.082,red)
func crossing():
 var bridge=node("Reedwater",Vector3(-1062.2,0,918),atan(-.46))
 begin()
 # One continuous smooth collision ribbon under the weathered planks.
 var path=SurfaceTool.new()
 path.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 280:
  var z=-42.+i*.30
  var w=width(z)
  var a=Vector3(-w,deck(z),z)
  var b=Vector3(w,deck(z),z)
  var c=Vector3(width(z+.3),deck(z+.3),z+.3)
  var d=Vector3(-width(z+.3),deck(z+.3),z+.3)
  for pt in [a,b,c,a,c,d]:path.add_vertex(pt)
  var tone=wood.lerp(beam,rng.randf_range(.0,.91))
  var ext=R*rng.randf_range(.03,.105)
  var center=Vector3(0,-.084,.15)
  strut(a+center-ext,b+center+ext,.282,.16,tone)
  for x in [-w+.32,w-.32]:
   var at=Vector3(x,deck(z),z+.15)
   pole(at-UP*.01,at+UP*.006,.025,.025,brass,6)
 var body=StaticBody3D.new()
 bridge.add_child(body)
 var hit=CollisionShape3D.new()
 hit.shape=path.commit().create_trimesh_shape()
 hit.shape.backface_collision=true
 body.add_child(hit)
 for i in range(-9,10):
  var z=i*4.
  var y=deck(z)
  var w=width(z)-.14
  strut(Vector3(-w-.36,y-.32,z),Vector3(w+.36,y-.32,z),.32,.32,beam)
  for side in [-1,1]:
   var a=Vector3(w*side,y,z)
   baluster(a.x,z,i in [-9,-3,3,9])
   if i==9:continue
   var b=Vector3((width(z+4.)-.14)*side,deck(z+4.),z+4.)
   strut(a-.54*UP,b-.54*UP,.28,.38,deep)
   strut(a-2.22*UP,b-.53*UP,.132,.15,beam)
   strut(b-2.22*UP,a-.53*UP,.132,.15,beam)
   strut(a+.94*UP,b+.94*UP,.143,.13,beam)
   strut(a+.99*UP,b+.99*UP,.154,.036,trim)
   var previous=a+UP*.68
   for k in range(1,11):
    var next=a.lerp(b,k*.1)+UP*(.68-.28*sin(k*.1*PI))
    pole(previous,next,.032,.032,rope,6)
    previous=next
   var rail=CollisionShape3D.new()
   rail.shape=BoxShape3D.new()
   rail.shape.size=Vector3(.16,1.,a.distance_to(b))
   rail.position=(a+b)*.5+UP*.47
   rail.rotation.y=atan2(b.x-a.x,b.z-a.z)
   body.add_child(rail)
 commit(bridge,"OakAndLanterns")
func mill(host):
 var millbase=node("BarleyWind",Vector3(1343,host.surface(1343,1141)-.36,-1141))
 begin()
 mill_room(millbase)
 begin()
 for y in [13.1,15.82]:
  var radius=5.82-y*.128
  for k in 16:
   wedge(k*PI/8.,(k+1)*PI/8.,radius,radius,y,y+.32,deep)
 for k in 16:
  var v=Vector3(cos(k*PI/8.),0,sin(k*PI/8.))
  var w=v.rotated(UP,PI/8.)
  if k not in [0,8]:strut(UP*2.48+5.43*v,UP*15.9+3.72*v,.24,.225,beam)
  strut(UP*6.12+5.02*v,UP*7.35+6.34*v,.21,.24,beam)
  strut(UP*7.4+6.15*v,UP*8.74+6.15*v,.13,.13,beam)
  strut(UP*8.7+6.15*v,UP*8.7+6.15*w,.13,.13,deep)
  if k%2==0 and k not in [0,8]:
   var u=(v+w).normalized()
   var across=UP.cross(u)
   var pt=UP*10.65+u*4.38
   strut(pt-.61*across,pt+.61*across,.29,1.82,deep)
   for step in [-1,1]:
    var p=pt+.18*u+.28*step*across
    strut(p-.215*across,p+.215*across,.09,1.27,lamp)

 for j in 3:
  var y=16.+1.53*j
  var r=5.64-1.65*j
  pole(UP*y,UP*(y+.2),r,r,brass,16)
  pole(UP*(y+.2),UP*(y+1.83),r,r-2.02,slate,16)
 pole(UP*20.,UP*22.24,.51,.055,brass)
 pole(UP*18.15,UP*18.15-R*7.,.73,.67,deep)
 # Arched inset, keystones and a projecting striped sunshade.
 for side in [-1,1]:
  var a=Vector3(-6.32,0,1.43*side)
  strut(a,a+UP*2.73,.3,.27,deep)

  var b=Vector3(-8.14,0,2.6*side)
  pole(b,b+UP*4.39,.12,.105,beam)
  pole(b+UP*4.26,b+UP*4.45,.16,.125,brass)
 for k in 16:
  var a=Vector3(-6.32,2.68,0)+Vector3(0,sin(k*PI/16.),cos(k*PI/16.))*1.43
  var b=Vector3(-6.32,2.68,0)+Vector3(0,sin((k+1)*PI/16.),cos((k+1)*PI/16.))*1.43
  strut(a,b,.29,.28,beam)
  var p=Vector3(-5.2,5.45,-2.8+k*.35)
  var q=p+Vector3(-3.32,-1.23,0)
  quad(p,p+Z*.35,q+Z*.35,q,sail if k%4>1 else red)
  quad(q,q+Z*.35,q+Z*.35-UP*.31,q-UP*.31,red)
 commit(millbase,"Granary")
 rotor=node("WindSails",millbase.position+UP*18.15-R*7.23)
 rotor.scale=Vector3(1.,.785,.785)
 begin()
 pole(R,-R*1.12,1.25,.96,trim,16)
 pole(-R,-R*1.43,.77,.24,brass,16)
 for j in 5:
  var v=UP.rotated(R,j*TAU/5.)
  var w=R.cross(v)
  pole(Vector3.ZERO,v*13.1,.26,.092,deep)
  strut(v*3.+w*.44,v*12.8+w*2.92,.115,.12,beam)
  for k in 12:
   var f=k/12.
   var t=(k+1)/12.
   var a=v*(3.+f*9.8)
   var b=v*(3.+t*9.8)
   var c=b+w*(.44+2.48*t)-R*.48*t
   var d=a+w*(.44+2.48*f)-R*.48*f
   quad(a,b,c,d,red if k in [2,9,10] else sail)
   strut(b,c,.075,.073,deep)
 commit(rotor,"Linen")
func build(host):
 rng.seed=2412
 mat.shader=preload("res://waymark.gdshader")
 crossing()
 mill(host)
 harvest(host)
 shore(host)
 var banks=preload("res://map_bankstones.gd").new()
 add_child(banks)
 banks.build(host)
func _process(dt):
 rotor.rotation.x=fmod(rotor.rotation.x+.136*dt,TAU)

func harvest(host):
 # Wheat ears, stems and bent flags share a small set of clumps.
 var cereal=ShaderMaterial.new()
 cereal.shader=preload("res://barley.gdshader")
 for row in 3:
  begin()
  for k in 12:
   var base=Vector3(rng.randf_range(-.35,.35),-.05,rng.randf_range(-.35,.35))
   var stalk=UP*rng.randf_range(.67,1.06)+R*rng.randf_range(-.17,.17)
   var w=Vector3(cos(k*2.4),0,sin(k*2.4))*.013
   var tip=base+stalk
   var ear=tip+UP*.154+R*rng.randf_range(.04,.128)
   var tint=Color(.65,.38,.047).lerp(Color(.94,.736,.193),rng.randf())
   quad(base-w,base+w,tip+w*.48,tip-w*.48,Color(.27,.178,.033))
   for axis in [w*2.3,w.cross(UP)*2.3]:
    quad(tip-axis*.62,tip+axis*.62,ear+axis*.26,ear-axis*.26,tint)
   var root=base+stalk*.44
   var end=root+w*23.+UP*.22
   quad(root-w.cross(UP),root+w.cross(UP),end+w*.05,end-w*.05,Color(.48,.35,.041))
  st.index()
  var mesh=st.commit()
  var transforms=[]
  for k in 2800:
   var x=rng.randf_range(-36.,21.)
   var d=rng.randf_range(-42.,40.)
   if absf(d-.22*x-1.7*sin(x*.14))<4.3 or Vector2(x,d).length()<10.:continue
   if absf(x+10.)>24.+3.*sin(d*.21) or absf(d)>35.+sin(x*.54)*3.:continue
   var q=Vector2(x+1343,d+1141)
   if host.worn_distance(q.x,q.y)<2.8:continue
   # Follow the sown field's gentle arc, leaving ragged, asymmetric headlands.
   var strip=(d-.20*x+.75*sin(x*.09))/1.58
   q.y-=.72*(strip-roundf(strip))*1.58
   var edge=maxf(absf(x+10.)/26.,absf(d)/37.)
   if edge>.82 and sin(x*.53+d*.28)+cos(d*.44-x*.35)>(1.-edge)*7.5+.25:continue
   var y=host.surface(q.x,q.y)
   var basis=Basis(UP,rng.randf()*TAU).scaled_local(Vector3(1.,rng.randf_range(.68,1.28),1.))
   transforms.append(Transform3D(host.root_basis(q.x,q.y,basis),Vector3(q.x,y,-q.y)))
  var stalks=MultiMeshInstance3D.new()
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=mesh
  mm.instance_count=transforms.size()
  for j in transforms.size():mm.set_instance_transform(j,transforms[j])
  stalks.multimesh=mm
  stalks.material_override=cereal
  stalks.extra_cull_margin=.26
  add_child(stalks)
 begin()
 for side in [-1,1]:
  for z in [-29.,-14.,14.,29.]:
   var previous
   for j in 6:
    var a=1343.+side*22.+sin(z*.34+j*.61)
    var b=1141.+z+j*2.16-7.8*float(z==-14.)
    var at=Vector3(a,host.surface(a,b)-.19,-b)
    pole(at,at+UP*1.41,.082,.067,beam,7)
    if j>0:
     strut(previous+UP*.65,at+UP*.65,.067,.12,wood)
     strut(previous+UP*1.18,at+UP*1.18,.067,.12,wood)
    previous=at
 commit(self,"MeadowFences").create_trimesh_collision()
func shore(host):
 begin()
 for i in 190:
  var z=rng.randf_range(-38.,38.)
  var x=(1 if i%2 else -1)*rng.randf_range(5.,28.)
  var q=Vector3(-1062.2,0,918)+Vector3(x,0,z).rotated(UP,atan(-.46))
  var y=host.surface(q.x,-q.z)
  if y<2.08 or y>3.33:continue
  for j in 18:
   var angle=rng.randf()*TAU
   var rad=Vector3(sin(angle),0,cos(angle))
   var w=rad.cross(UP)*rng.randf_range(.028,.064)
   var a=q+rad*rng.randf_range(0.,1.13)
   var h=host.surface(a.x,-a.z)
   a.y=h-.03
   var b=a+UP*rng.randf_range(.74,1.73)+rad*.34
   var c=a.lerp(b,.57)+UP*.18
   var green=Color(.073,.169,.038,.31).lerp(Color(.28,.39,.073,.31),rng.randf())
   quad(a-w,a+w,c+w,c-w,green)
   quad(c-w,c+w,b+w*.024,b-w*.024,green.lightened(.11))
   if j%5==0:pole(b-.21*UP,b+UP*.06,.037,.03,beam,5)
 for k in 31:
  var p=Vector3(-1062.2,0,918)+Vector3(rng.randf_range(6.,18.)*signf(sin(2.4*k)),3.035,rng.randf_range(-23.,23.)).rotated(UP,atan(-.46))
  for j in 11:
   var a=p+Vector3(rng.randfn(0.,1.5),.003*j,rng.randfn(0.,1.25))
   if host.surface(a.x,-a.z)>2.97:continue
   var l=rng.randf_range(.13,.46)
   var col=Color(.055,.206,.091,.33).lerp(Color(.32,.48,.061,.33),rng.randf())
   for m in 11:
    var b=a+R.rotated(UP,m*TAU/12.+k)*l
    var c=a+R.rotated(UP,(m+1)*TAU/12.+k)*l
    quad(a,b+UP*.035,c+UP*.035,a,col)
   if j==2:
    for v in 12:
     var dir=R.rotated(UP,v*2.4)
     var side=dir.cross(UP)*.068
     var b=a+dir*.128+UP*.114
     quad(a,b-side,a+dir*.211+UP*.249,b+side,Color(.92,.35+.033*v,.51,.31))
 commit(self,"ReedsAndWaterLilies")


func arc_point(angle,r,y):
 return Vector3(cos(angle)*r,y,-sin(angle)*r)
func wedge(a,b,r,s,y,h,tone):
 quad(arc_point(a,r,y),arc_point(b,r,y),arc_point(b,s,h),arc_point(a,s,h),tone)
func solid(parent,label):
 var o=commit(parent,label)
 o.create_trimesh_collision()
 for c in o.find_children("*","CollisionShape3D",true,false):
  c.shape.backface_collision=true
func mill_room(parent):
 var boards=Color(.32,.147,.065,.54)
 begin()
 # The west arch opens directly onto the floor. Upstairs a full width doorway
 # exits the inner landing onto the balcony beneath the sails.
 for i in 32:
  var a=TAU*i/32.
  var b=a+PI/16.
  var west=i in [14,15,16,17]
  var east=i in [0,1,30,31]
  if not west:
   wedge(a,b,6.26,5.46,-1.6,2.55,slate)
   wedge(a,b,5.46,5.19,2.55,4.36,plaster)
  wedge(a,b,5.19,4.76,4.36,7.53,plaster)
  if not west and not east:wedge(a,b,4.76,4.36,7.53,10.82,plaster)
  wedge(a,b,4.36,3.65,10.82,16.,plaster)
  # Lower apron covers enclosed terrain.
  wedge(a,b,.001,6.14,.59,.59,boards)
  wedge(a,b,4.39,6.37,7.53,7.53,boards)
  wedge(a,b,6.37,6.37,7.24,7.53,deep)

  wedge(a,b,.001,3.71,15.64,15.64,deep)
  if i<4 or i>=16:wedge(a,b,.001,4.4,7.53,7.53,boards)
  else:wedge(a,b,.001,2.14,7.53,7.53,boards)
 # Door surround is thick enough to hide gaps between the arch and taper.
 for side in [-1,1]:
  var z=1.46*side
  var a=Vector3(-6.34,.59,z)
  quad(a,a+UP*3.77,a+UP*3.77+R*1.58,a+R*1.58,beam)
  quad(a,a+UP*3.77,a+UP*3.77+Z*side*.94,a+Z*side*.94,plaster)
 quad(Vector3(-6.34,4.36,-2.37),Vector3(-6.34,4.36,2.37),Vector3(-4.77,4.36,2.37),Vector3(-4.77,4.36,-2.37),deep)
 quad(Vector3(-6.34,4.36,-2.37),Vector3(-6.34,4.36,2.37),Vector3(-6.34,3.96,2.37),Vector3(-6.34,3.96,-2.37),beam)
 quad(Vector3(-8.68,.21,-1.56),Vector3(-8.68,.21,1.56),Vector3(-5.85,.59,1.56),Vector3(-5.85,.59,-1.56),wood)
 # Shallow continuous walking surface over the individually built timber treads.
 var count=42
 for i in count:
  var a=PI+i*TAU/count
  var b=a+TAU/count
  var lower=.59+6.94*i/count
  var upper=lower+6.94/count
  quad(arc_point(a,2.08,lower),arc_point(b,2.08,upper),arc_point(b,4.46,upper),arc_point(a,4.46,lower),wood)
  strut(arc_point(a,2.08,lower+.99),arc_point(b,2.08,upper+.99),.103,.12,deep)
 pole(UP*.58,UP*15.56,.4,.36,beam,16)
 pole(UP*.6,UP*1.47,1.45,1.38,slate,20)
 solid(parent,"WalkableMill")
 var rails=StaticBody3D.new()
 parent.add_child(rails)
 for i in 32:
  var col=CollisionShape3D.new()
  col.shape=BoxShape3D.new()
  col.shape.size=Vector3(.11,1.18,1.22)
  var a=(i+.5)*PI/16.
  col.position=arc_point(a,6.07,8.11)
  col.rotation.y=a
  rails.add_child(col)
 # Preserve open sightlines above the stair while guarding the inner edge.
 for k in range(4,16):
  var c=CollisionShape3D.new()
  c.shape=BoxShape3D.new()
  c.shape.size=Vector3(.084,.99,.43)
  var theta=(k+.5)*PI/16.
  c.position=arc_point(theta,2.12,8.03)
  c.rotation.y=theta
  rails.add_child(c)
 begin()
 for i in count:
  var a=PI+i*TAU/count
  var b=a+TAU/count
  var y=.59+6.94*i/count
  var top=y+6.94/count
  wedge(a,b,2.06,4.47,top,top,wood.lerp(beam,.22*(i%3)))
  quad(arc_point(a,2.06,y),arc_point(a,4.47,y),arc_point(a,4.47,top),arc_point(a,2.06,top),deep)
  for radius in [2.08,4.43]:
   strut(arc_point(a,radius,y-.11),arc_point(b,radius,top-.11),.15,.24,beam)
   if i%2==0:
    var foot=arc_point(a,radius,y)
    pole(foot,foot+UP*1.11,.067,.056,deep,7)
    pole(foot+UP*1.03,foot+UP*1.17,.089,.083,brass,8)
   strut(arc_point(a,radius,y+1.02),arc_point(b,radius,top+1.02),.103,.095,wood)
 # Millstone drive, iron sleeves, radial wooden gear teeth and flour hopper.
 for y in [1.58,2.09,5.85,8.31,10.04,12.5]:
  var r=1.55 if y==5.85 or y==10.04 else .52
  pole(UP*y,UP*(y+.19),r,r,brass if r<1. else deep,24)
  if r>1.:
   for j in 24:
    var vec=R.rotated(UP,j*TAU/24.)
    strut(UP*(y+.093)+vec*1.44,UP*(y+.093)+vec*1.74,.115,.155,wood)
 pole(UP*1.47,UP*1.84,1.38,1.22,plaster,24)
 pole(UP*2.21,UP*3.25,.46,1.12,wood,12)
 pole(UP*3.25,UP*3.36,1.14,1.14,brass,12)
 for i in 12:
  var v=R.rotated(UP,i*PI/6.)
  strut(v*1.0+UP*12.54,v*4.09+UP*12.54,.25,.32,deep)
 for i in range(4,16):
  var a=PI*i/16.
  var b=a+PI/16.
  strut(arc_point(a,2.15,8.52),arc_point(b,2.15,8.52),.11,.1,beam)
  pole(arc_point(a,2.15,7.5),arc_point(a,2.15,8.52),.068,.068,deep,6)
 for i in [2,3,4,5,6,7]:
  var v=arc_point(3.44+i*.273,3.89,7.53)
  var h=.83+.31*sin(i*8.2)
  pole(v,v+UP*h,.37,.42,wood,12)
  for j in [.18,.74]:
   pole(v+UP*h*j,v+UP*(h*j+.067),.43,.43,trim,12)
 for i in 4:
  var p=arc_point(PI*.5*i+.59,2.88,6.52 if i%2 else 11.54)
  pole(p,p+UP*1.1,.022,.022,deep,6)
  pole(p,p-UP*.48,.18,.24,lamp,8)
  pole(p-UP*.48,p-UP*.55,.26,.22,brass,8)
 # Shutter recesses, split windows and grain sacks along the wall.
 for i in [2,4,6,10,12,14]:
  var angle=(i+.5)*PI/8.
  var v=arc_point(angle,4.08,10.66)
  var side=UP.cross(arc_point(angle,1.,0.))
  var radial=arc_point(angle,1.,0.)
  strut(v-.62*side,v+.62*side,.08,1.88,deep)
  v-=radial*.064
  for j in [-1,1]:
   for k in [-1,1]:
    var pt=v+side*j*.279+UP*k*.41
    strut(pt-.217*side,pt+.217*side,.047,.72,Color(.54,.296,.077,.05))
  strut(v-.75*side-UP*.9,v+.75*side-UP*.9,.38,.142,wood)
 for k in 8:
  var p=arc_point(3.87+k*.22,5.,.59)
  var h=.61+.25*absf(sin(k*8.))
  var flax=Color(.49,.376,.193,.33)
  pole(p,p+UP*h*.32,.36,.485,flax,12)
  pole(p+UP*h*.32,p+UP*h*.84,.485,.353,flax,12)
  pole(p+UP*h*.84,p+UP*h,.353,.11,flax,12)
  pole(p+UP*h,p+UP*(h+.075),.13,.13,rope,8)
  pole(p+UP*(h+.075),p+UP*(h+.18),.108,.19,flax,8)
 for i in 8:
  var v=arc_point(PI*i/4.+.13,4.02,6.41)
  strut(v,v+UP*.62,.12,.12,wood)
  if i not in [1,2,3,4]:
   pole(v,v-.41*UP,.13,.156,Color(.56,.25,.06,.04),8)
 commit(parent,"GrindingWorks")
 # Local lamps only, with a range confined to the two floors.
 for y in [3.63,9.92]:
  var glow=OmniLight3D.new()
  glow.position=Vector3(-1.45,y,.6)
  glow.light_color=Color("ffdda1")
  glow.light_energy=2.15
  glow.omni_range=8.3
  glow.distance_fade_enabled=true
  glow.distance_fade_begin=35.
  glow.distance_fade_length=14.
  parent.add_child(glow)
