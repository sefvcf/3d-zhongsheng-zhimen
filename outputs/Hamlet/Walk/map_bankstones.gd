extends Node3D
# Map dressing only: low rubble abutments for the bridge and field boundaries.
var host
var rng=RandomNumberGenerator.new()
var st=SurfaceTool.new()
var built=0
func face(a:Vector3,b:Vector3,c:Vector3,centre:Vector3,tone:Color):
 var n=(c-a).cross(b-a).normalized()
 if n.dot((a+b+c)/3.-centre)<0:
  var temp=b;b=c;c=temp;n=-n
 for p in [a,b,c]:
  st.set_color(tone);st.set_normal(n);st.add_vertex(p)
func block(at:Vector2,dir:Vector2,length:float,width:float,height:float,lift:float,palette:Color):
 var side=Vector2(-dir.y,dir.x)
 var corners=[Vector2(-.45,-.37),Vector2(-.26,-.5),Vector2(.39,-.49),Vector2(.50,-.33),Vector2(.42,.44),Vector2(.22,.51),Vector2(-.44,.41),Vector2(-.50,.23)]
 var low=[];var ridge=[];var top=[]
 var base=host.surface(at.x,at.y)+lift
 var crowning=rng.randf_range(-.045,.055);var centre=Vector3(at.x,base+height*.44,-at.y)
 for off in corners:
  var xz=at+dir*(off.x+rng.randf_range(-.036,.036))*length+side*(off.y+rng.randf_range(-.035,.035))*width
  var v=Vector3(xz.x,0,-xz.y)
  var bottom=minf(host.surface(xz.x,xz.y)-.12,base-.09) if lift<.02 else base-.085
  low.append(Vector3(v.x,bottom,v.z))
  ridge.append(Vector3(v.x,base+height*.73+rng.randf_range(-.027,.035),v.z))
  top.append(Vector3(lerpf(v.x,at.x,.13),base+height+crowning*(off.x+.5),lerpf(v.z,-at.y,.13)))
 var cap=Vector3(at.x,base+height+.018,-at.y)
 for i in 8:
  var j=(i+1)%8
  var side_col=palette.darkened(rng.randf_range(.10,.30))
  face(low[i],low[j],ridge[j],centre,side_col);face(low[i],ridge[j],ridge[i],centre,side_col)
  var lip=palette.lerp(Color("#877e64"),.18)
  face(ridge[i],ridge[j],top[j],centre,lip);face(ridge[i],top[j],top[i],centre,lip)
  face(top[i],top[j],cap,centre,palette.lightened(.08))
 built+=1
func build(p):
 host=p;rng.seed=37411;st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var axis=Vector2(.41791,.90849).normalized();var side=Vector2(.90849,-.41791)
 for end in [-1.,1.]:
  for bank in [-1.,1.]:
   for j in 5:
    var t=34.5+float(j)*1.52;var w=2.76+.071*(t-34.)+.10*sin(t*1.5)
    var at=Vector2(-1062.2,-918)+axis*end*t+side*bank*w
    var tone=Color("#6c7768").lerp(Color("#786c54"),rng.randf())
    block(at,axis,1.67,.78+rng.randf()*.29,.36+rng.randf()*.24,0.,tone)
    if j<3:block(at+axis*.39+side*.08*bank,axis,1.24,.70,.22,.29,tone.darkened(.07))
 finish_patch("BridgeFootings")
 st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 # Small, discontinuous field margins stop well outside the protected arena.
 for row in [[1307.,1117.,8],[1315.,1154.,5],[1324.,1122.,6]]:
  var x=float(row[0]);var d=float(row[1]);var tang=Vector2(.94,.32).normalized()
  for j in int(row[2]):
   var v=Vector2(x,d)+tang*1.72*j+Vector2(-.32,.94)*.34*sin(j*.72)
   block(v,tang,1.9+rng.randf()*.2,.76+rng.randf()*.22,.30+rng.randf()*.18,0.,Color("#a79a76").lerp(Color("#9e8669"),rng.randf()))
   if j%4!=0:block(v+tang*.35,tang,1.21,.58,.18,.27,Color("#c2b596"))
 finish_patch("FieldMargins")
 print("map stonework ",built," stones / 2 independently culled groups")
func finish_patch(label_text):
 st.index()
 var mesh=st.commit();var n=MeshInstance3D.new();n.name=label_text;n.mesh=mesh
 var mat=StandardMaterial3D.new();mat.vertex_color_use_as_albedo=true;mat.vertex_color_is_srgb=true;mat.roughness=.95;n.material_override=mat;add_child(n)
 n.create_trimesh_collision()

