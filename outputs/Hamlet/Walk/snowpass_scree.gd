extends Node3D
# Three geological groups on the mountain toe. Reuse the terrain's professionally
# cut boulder silhouettes, and fit their bedding plane and collision to the slope.
var world
var rng=RandomNumberGenerator.new()
var stone_count=0
var reserved:Array=[]
var assets:Array=[]
var shapes:Array=[]
var group_data:Array=[]
var material=ShaderMaterial.new()
func road_clear(x,d,rad):
 var i=clampi(roundi((x+2520.)/6.),0,840);var j=clampi(roundi((d+1722.)/6.),0,840)
 if world.atlas[4*(j*841+i)+3]<12.+rad:return false
 for p in reserved:
  if Vector2(x,d).distance_to(Vector2(p.x,p.y))<p.z+rad:return false
 return true
func block(p,span,depth,tall,angle,body):
 var radius=clampf(depth*.46,1.,3.)
 var dx=(world.surface(p.x+radius,p.y)-world.surface(p.x-radius,p.y))/(2.*radius)
 var dz=(world.surface(p.x,p.y+radius)-world.surface(p.x,p.y-radius))/(2.*radius)
 var tilt=Vector3.UP.lerp(Vector3(-dx,1.,dz).normalized(),.83).normalized()
 var long=Vector3(cos(angle),0,-sin(angle));long=(long-tilt*tilt.dot(long)).normalized()
 var axes=Basis(long,tilt,long.cross(tilt)).scaled_local(Vector3(span,tall,depth))
 var which=rng.randi_range(0,2);var xf=Transform3D(axes,Vector3(p.x,world.surface(p.x,p.y)-tall*.30,-p.y))*assets[which][1]
 group_data[which].append(xf)
 var col=CollisionShape3D.new();col.shape=shapes[which];col.transform=xf;body.add_child(col);stone_count+=1
func outcrop(cx,cz,angle,length,strength):
 group_data=[[],[],[]];var f=Vector2(cos(angle),sin(angle));var side=Vector2(-f.y,f.x);var body=StaticBody3D.new();body.name="TalusCollision"+str(stone_count);add_child(body)
 for row in [[-.46,.6,5.8,3.0,1.9],[-.25,-.55,7.0,3.6,2.6],[.02,.52,8.4,4.1,2.7],[.28,-.5,5.9,3.3,2.1],[.43,1.0,4.3,2.7,1.6]]:
  var p=Vector2(cx,cz)+f*row[0]*length+side*row[1]
  if road_clear(p.x,p.y,row[3]*.63):block(p,row[2]*strength,row[3]*strength,row[4]*strength,angle+rng.randf_range(-.18,.21),body)
 for i in 13:
  var p=Vector2(cx,cz)+f*rng.randf_range(-length*.56,length*.58)+side*rng.randf_range(-3.,8.)
  var w=rng.randf_range(.9,2.5)*strength
  if road_clear(p.x,p.y,.8*w):block(p,w*(1.2+.66*rng.randf()),w,w*rng.randf_range(.35,.70),angle+rng.randf_range(-.83,.71),body)
 for j in 3:
  if group_data[j].is_empty():continue
  var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=assets[j][0];mm.instance_count=group_data[j].size()
  for k in mm.instance_count:mm.set_instance_transform(k,group_data[j][k])
  var draw=MultiMeshInstance3D.new();draw.multimesh=mm;draw.material_override=material;add_child(draw)
func build(p):
 world=p;rng.seed=78431;material.shader=preload("res://snowpass_rock.gdshader");material.set_shader_parameter("strata_map",preload("res://west_rock_albedo.png"))
 var lib=preload("res://west.gd").new()
 for name in ["WestBoulder1","WestCliff2","WestBoulder3"]:
  var pair=lib.extract_mesh_info(load("res://"+name+".glb"));var raw=pair[1]*pair[0].get_aabb()
  var b=Basis().scaled(Vector3(1.,1.,1.)/raw.size)
  var anchor=Vector3(raw.position.x+raw.size.x*.5,raw.position.y,raw.position.z+raw.size.z*.5)
  assets.append([pair[0],Transform3D(b,-(b*anchor))*pair[1]]);shapes.append(pair[0].create_trimesh_shape())
 lib=null
 var items=preload("res://AtlasItems.res").get_data().to_float32_array()
 for j in range(0,items.size(),6):
  var x=items[j+1];var d=items[j+2]
  if x< -455. or x> -127. or d<2731. or d>3060.:continue
  var r=items[j+3];reserved.append(Vector3(x,d,(.31*r+1.15) if items[j]<2 else r*.9))
 outcrop(-337.,2846.,1.25,40.,1.);outcrop(-350.,2888.,1.92,33.,.94);outcrop(-217.,2946.,1.16,31.,.77)
 print("Snow saddle: ",stone_count," fitted glacial blocks, three independently culled locations")
