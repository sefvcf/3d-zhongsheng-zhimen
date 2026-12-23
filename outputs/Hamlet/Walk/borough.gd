extends Node3D
var plots=[]
var lum=[]
var base_x:float
var inside=false
var was_near=false
func build(east:bool):
 var town="SunFloors" if east else "PineFloors"
 base_x=405. if east else -405.
 position=Vector3(base_x,0,-432)
 var obj=load("res://"+town+".glb").instantiate()
 add_child(obj)
 var frontage=load("res://"+town+"Front.glb").instantiate()
 obj.add_child(frontage)
 if not east:
  var prototypes=load("res://ThreeHouses.glb").instantiate()
  obj.add_child(prototypes)
  for lot in [0,6,12]:
   for source in [obj,frontage]:
    for mesh in source.get_children():
     if mesh.name=="Cedar%d"%lot or mesh.name.begins_with("Bay_%02d_"%lot):
      mesh.hide()
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://borough.gdshader")
 var palm=mat.duplicate()
 palm.set_shader_parameter("fronds",true)
 var beds=[]
 var herbs=[]
 for part in obj.find_children("*","MeshInstance3D",true,false):
  part.material_override=palm if part.name.begins_with("DatePalm") else mat
  if not east:
   if part.name.begins_with("Garden"):
    beds.append(part.position)
    part.scale*=Vector3(.54,.84,.54)
    part.position.y+=.052
   elif part.name.begins_with("Herbs"):herbs.append(part)
  if part.name.begins_with("Terrace"):
   if east:part.create_trimesh_collision()
   else:part.hide()
 if not east and not beds.is_empty():
  for i in herbs.size():
   herbs[i].position=beds[i%beds.size()]+Vector3.UP*.052
   herbs[i].scale*=Vector3(.57,.86,.41)
  print("Pine beds ",beds.size()," relocated ",herbs.size())
 var layout=JSON.parse_string(FileAccess.get_file_as_string("res://"+town+".json"))
 plots=layout.doors
 var body=StaticBody3D.new()
 add_child(body)
 if not east:
  var hall=plots[6]
  var wing=CollisionShape3D.new()
  wing.shape=BoxShape3D.new()
  wing.shape.size=Vector3(2.65,5.59,5.65)
  wing.rotation.y=hall[2]
  wing.position=Vector3(hall[0],2.795,-hall[1])+wing.basis*Vector3(hall[4]+1.325,0,-.385)
  body.add_child(wing)
 for w in layout.walls:
  if w[3]==9 and w[5]==12:continue
  var shape=CollisionShape3D.new()
  shape.shape=BoxShape3D.new()
  shape.shape.size=Vector3(w[3],w[4],w[5])
  shape.position=Vector3(w[0],w[1],w[2])
  shape.rotation.y=w[6]
  body.add_child(shape)
 for b in layout.ramps:
  var slope=atan2(b[5]*.5,b[4])
  var c=CollisionShape3D.new()
  c.shape=BoxShape3D.new()
  c.shape.size=Vector3(b[6],.1,2.*sqrt(b[5]*b[5]*.25+b[4]*b[4]))
  c.basis=Basis(Vector3.UP,b[3])*Basis(Vector3.RIGHT,slope)
  c.position=Vector3(b[0],b[2]+b[5]*.5,-b[1])-c.basis.y*.05
  body.add_child(c)
 for p in layout.lamps:
  var light=OmniLight3D.new()
  light.position=Vector3(p[0],p[2],-p[1])
  light.light_color=Color(["ffcd87","ffe5bf","ffa660","ffc588","d6ebff","ffe2a3","ffd4ab","badeff","ffeeb8"][int(p[3])])
  light.omni_range=5.7
  light.light_energy=p[4]
  light.shadow_enabled=true
  light.shadow_bias=.05
  light.hide()
  add_child(light)
  lum.append(light)
 for t in layout.trees:
  var n=load("res://WindFir.glb" if int(abs(t[0])*5)%3==0 else "res://Camphor.glb").instantiate()
  var tz=float(t[1])
  if not east and maxf(absf(t[0]),absf(tz))<69.:
   var spot=Vector3(t[0],0,tz)
   if not beds.has(spot):beds.append(spot)
  if base_x<0 and t[0]>-4 and absf(tz-87.)<4.5:
   tz+=5. if tz>=87. else -5.
  n.position=Vector3(t[0],get_parent().prairie.surface(base_x+t[0],432.-tz)-.23,tz)
  n.rotation.y=t[0]*1.26
  n.scale=Vector3.ONE*t[2]/10.5
  add_child(n)
  n.reparent(get_parent().prairie)
  get_parent().prairie.field_tree(n)
  var hit=CollisionShape3D.new()
  hit.shape=CylinderShape3D.new()
  hit.shape.radius=.32
  hit.shape.height=4.
  hit.position=n.position-position+Vector3.UP*2
  body.add_child(hit)
 if not east:build_tree_wells(beds,mat)
 print(town," buildings ",plots.size()," lights ",lum.size())
func build_tree_wells(beds,mat):
 if beds.is_empty():return
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for center in beds:
  for j in 16:
   var a=Vector3(cos(j*TAU/16.),0,sin(j*TAU/16.))
   var b=Vector3(cos((j+1)*TAU/16.),0,sin((j+1)*TAU/16.))
   var soil=center+Vector3.UP*.054
   st.set_color(Color(.081,.045,.022))
   for v in [soil,soil+b*1.32,soil+a*1.32]:st.add_vertex(v)
   var profile=[Vector2(1.30,.04),Vector2(1.30,.144),Vector2(1.33,.174),Vector2(1.49,.174),Vector2(1.52,.135),Vector2(1.52,-.035)]
   st.set_color(Color(.24,.25,.235)*(.83+.16*sin(j*1.73)))
   for i in range(5):
    var p=profile[i]
    var q=profile[i+1]
    for v in [a*p.x+Vector3.UP*p.y,b*p.x+Vector3.UP*p.y,b*q.x+Vector3.UP*q.y,a*p.x+Vector3.UP*p.y,b*q.x+Vector3.UP*q.y,a*q.x+Vector3.UP*q.y]:st.add_vertex(center+v)
 st.generate_normals()
 st.index()
 var wells=MeshInstance3D.new()
 wells.mesh=st.commit()
 wells.material_override=mat
 add_child(wells)
func near_room(pos):
 var local=pos-position
 inside=false
 var blend=0.
 if abs(local.x)>90 or abs(local.z)>90:
  if was_near:
   for light in lum:light.hide()
   was_near=false
  return blend
 was_near=true
 var idx=0
 for i in plots.size():
  var p=plots[i]
  var q=(local-Vector3(p[0],0,-p[1])).rotated(Vector3.UP,-p[2])
  var gap=max(abs(q.x)-p[4],abs(q.z)-p[3])
  for lv in int(p[8]):
   lum[idx].visible=gap<2.4 and absf(q.y-lv*3.4-1.35)<2.53
   idx+=1
  if gap<0:inside=true
  blend=maxf(blend,1.-smoothstep(-1.,1.65,gap))
 return blend
