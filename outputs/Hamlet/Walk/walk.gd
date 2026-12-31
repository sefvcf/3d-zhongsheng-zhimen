extends Node3D
var devbench=preload("res://runtime/dev_bench.gd").new()
var pause_ui=preload("res://runtime/pause_menu.gd").new()
var sky_clock=preload("res://runtime/almanac.gd").new()
var showers
var evening=preload("res://evening.gd").new()
var wild=preload("res://field.gd").new()
var p=CharacterBody3D.new()
var cam=Camera3D.new()
var ui=Label.new()
var names=["听溪茶馆","青岚客栈","松风书铺"]
var quest=["沿溪采茶","送信到三楼","整理藏书"]
var state=[false,false,false]
var test=false
var direction=Vector3.ZERO
var jumping=preload("res://runtime/jump.gd").new()
var walking=Vector3.ZERO
var lingli_ui=null
var satchel
var vitals=preload("res://runtime/journey.gd").new()
func _exit_tree():
 if vitals.test_session:
  devbench.leave_scene()
  return
 vitals.checkpoint()
func wall(a):
 var body=StaticBody3D.new()
 add_child(body)
 body.position=Vector3(a[0],a[1],a[2])
 body.rotation.x=a[6]
 var col=CollisionShape3D.new()
 body.add_child(col)
 col.shape=BoxShape3D.new()
 col.shape.size=Vector3(a[3],a[4],a[5])
var mirror=SubViewport.new()
var eye=Camera3D.new()
var river_material=ShaderMaterial.new()
var bank_plants=preload("res://botany.gd").new()
var willows=[]
var backdrop=[]
var wildflowers:MeshInstance3D
var cull_meadow=false
var full_canopy:Mesh
var light_canopy:Mesh
var homes=[]
var lamps=[]
var last_name=""
func _process(_dt):
 if cam.is_inside_tree():
  update_reflection()
  if cull_meadow:update_meadow()
  last_name=""
  for a in lamps:
   a.visible=a.position.distance_squared_to(cam.global_position)<74
  for m in homes:
   if abs(p.position.x-m[1])<m[4] and abs(p.position.z-m[2])<m[5]:
    last_name=house_name(m)+"   ·   "+str(int((p.position.y+1.4)/3.13)+1)+" 楼"
func update_meadow():
 # The gate meadow starts beyond Z=-23. Its merged bounds also include submerged flowers.
 # Skip the 760k-triangle patch from the bridge and opposite bank in reduced presets.
 var z=cam.global_position.z
 if not cull_meadow or z<22.:wildflowers.show()
 elif z>26.:wildflowers.hide()

func update_reflection():
 if not cam.is_inside_tree() or mirror.render_target_update_mode==SubViewport.UPDATE_DISABLED:return
 eye.fov=cam.fov
 var pos=cam.global_position
 pos.y=-9.36-pos.y
 eye.global_position=pos
 var d=-cam.global_basis.z
 d.y=-d.y
 eye.look_at(pos+d)
func dress_bank_trees():
 var mats={}
 for tree in get_children():
  if tree.scene_file_path not in ["res://tree.glb","res://sapling.glb"]:continue
  for piece in tree.find_children("*","MeshInstance3D",true,false):
   for j in range(1,piece.mesh.get_surface_count()):
    var src=piece.mesh.surface_get_material(j)
    if not src is StandardMaterial3D:continue
    if not mats.has(src):
     var m=ShaderMaterial.new()
     m.shader=preload("res://bankleaf.gdshader")
     m.set_shader_parameter("base",src.albedo_color)
     mats[src]=m
    piece.set_surface_override_material(j,mats[src])
# Join the unfinished Dwellings rails to the offset first EastLane post.
func join_quay(section):
 var start=Vector3(39.60,0,13.92)
 var end=Vector3(42.37,0,13.79)
 var span=end-start
 var stone
 var wood
 for j in section.mesh.get_surface_count():
  match section.mesh.surface_get_material(j).resource_name:
   "706d64":stone=section.get_surface_override_material(j)
   "693926":wood=section.get_surface_override_material(j)
 quay_piece(section,start+Vector3.UP*.51,Vector3(.24,1.02,.24),0.,stone)
 for height in [.4195,.88]:
  quay_piece(section,(start+end)*.5+Vector3.UP*height,Vector3(span.length(),.119,.114),atan2(-span.z,span.x),wood)

func quay_piece(section,center,size_3d,yaw_angle,material):
 var piece=MeshInstance3D.new()
 var box=BoxMesh.new()
 box.size=size_3d
 box.material=material
 piece.mesh=box
 piece.position=center
 piece.rotation.y=yaw_angle
 section.add_child(piece)

func _ready():
 dress_bank_trees.call_deferred()
 add_child(evening)
 mirror.size=Vector2i(1024,576)
 mirror.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 add_child(mirror)
 mirror.add_child(eye)
 eye.cull_mask=1
 var hills=load("res://Range.glb").instantiate()
 add_child(hills)
 for obj in hills.get_children():
  var material=ShaderMaterial.new()
  material.shader=load("res://land.gdshader")
  material.set_shader_parameter("kind",{"Blades":1,"Bamboo":2,"Falls":3,"Karst":4,"Rice":5,"Prairie":7,"Outlands":6,"Wildflowers":7,"Horizon":4,"Pass":6}.get(obj.name,0))
  evening.track(material)
  obj.material_override=material
  if obj.name in ["Karst","Horizon"]:obj.scale.y=.67
  if obj.name=="Rice" or obj.name=="Falls":obj.scale.y=.67
  if obj.name in ["Blades","Falls"]:obj.hide()
  if obj.name=="Wildflowers":wildflowers=obj
  if obj.name in ["Wildflowers","Prairie","Horizon","Woods","Bamboo","Karst","Meadows","Rice"]:
   backdrop.append(obj)
  if obj.name=="Quays":material.set_shader_parameter("zone",7)
  if obj.name in ["Woods","Overlook","Bamboo","Meadows","Pass","Rice"]:material.set_shader_parameter("zone",["Woods","Overlook","Bamboo","Meadows","Pass","Rice"].find(str(obj.name))+1)
  if obj.name in ["Blades","Bamboo","Woods"]:obj.layers=2
 var bend=load("res://Bend.glb").instantiate()
 var samples=JSON.parse_string(FileAccess.get_file_as_string("res://bend.json"))
 add_child(bend)
 for piece in bend.get_children():
  var mat=ShaderMaterial.new()
  mat.shader=load("res://bend.gdshader")
  if piece.name=="Shingle":
   mat.set_shader_parameter("leafy",false)
   piece.material_override=mat
  else:
   piece.hide()
   var positions=samples[int(str(piece.name).trim_prefix("Spray"))]
   var group=MultiMeshInstance3D.new()
   group.multimesh=MultiMesh.new()
   group.multimesh.transform_format=MultiMesh.TRANSFORM_3D
   group.multimesh.mesh=piece.mesh
   group.multimesh.instance_count=positions.size()
   for i in positions.size():
    var q=positions[i]
    group.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,q[4]).scaled(Vector3.ONE*q[3]),Vector3(q[0],q[1],q[2])))
   group.material_override=mat
   group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   add_child(group)
 var falls=load("res://Cascade.glb").instantiate()
 add_child(falls)
 for section in falls.get_children():
  var cascade_mat=ShaderMaterial.new()
  if section.name=="Jet":
   cascade_mat.shader=load("res://jet.gdshader")
   section.layers=2
  elif section.name=="Drift":
   cascade_mat.shader=load("res://spray.gdshader")
   section.layers=2
  else:
   cascade_mat.shader=load("res://land.gdshader")
   cascade_mat.set_shader_parameter("kind",{"Impact":8,"SpillWater":3,"Shelves":9}.get(str(section.name),4))
  evening.track(cascade_mat)
  section.material_override=cascade_mat
 var lane=load("res://Street.glb").instantiate()
 add_child(lane)
 for part in lane.get_children():
  for j in part.mesh.get_surface_count():
   var c=part.mesh.surface_get_material(j).albedo_color.srgb_to_linear()
   if c.r>c.g*1.35 and c.g<.12 and c.r<.44:
    var wood=ShaderMaterial.new()
    wood.shader=load("res://timber.gdshader")
    wood.set_shader_parameter("tint",Vector3(c.r,c.g,c.b))
    part.set_surface_override_material(j,wood)
 for a in JSON.parse_string(FileAccess.get_file_as_string("res://boxes.json")):wall(a)
 var valley=load("res://Valley.glb").instantiate()
 add_child(valley)
 valley.rotation.y=PI/2
 valley.position=Vector3(0,-4.68,51)
 for obj in valley.get_children():
  if obj.name.begins_with("Grove") or obj.name.begins_with("Riverside") or obj.name.begins_with("Basin") or obj.name.begins_with("Peaks"):obj.visible=false
  elif obj.name=="River":
   obj.layers=2
   river_material.shader=load("res://water.gdshader")
   evening.track(river_material)
   river_material.set_shader_parameter("reflection",mirror.get_texture())
   obj.material_override=river_material
  else:
   for j in obj.mesh.get_surface_count():
    var sh=ShaderMaterial.new()
    sh.shader=load("res://timber.gdshader")
    var c=obj.mesh.surface_get_material(j).albedo_color.srgb_to_linear()
    evening.track(sh)
    sh.set_shader_parameter("tint",Vector3(c.r,c.g,c.b)*.86)
    obj.set_surface_override_material(j,sh)
 var building_data=JSON.parse_string(FileAccess.get_file_as_string("res://rooms.json"))
 var district=load("res://Dwellings.glb").instantiate()
 add_child(district)
 for section in district.get_children():
  for j in section.mesh.get_surface_count():
   var color=section.mesh.surface_get_material(j).albedo_color.srgb_to_linear()
   var shader=ShaderMaterial.new()
   shader.shader=load("res://quarter.gdshader")
   evening.track(shader)
   var lamp_name=section.mesh.surface_get_material(j).resource_name
   shader.set_shader_parameter("wick",["","ReedPaper","CrimsonLamp","HoneyLamp"].find(lamp_name))
   shader.set_shader_parameter("kiln",section.name.ends_with("type_4"))
   shader.set_shader_parameter("tint",Vector3(color.r,color.g,color.b))
   if section.name.begins_with("Room_"):
    var row=building_data[int(section.name.split("_")[1])]
    shader.set_shader_parameter("room",Vector4(row[1],row[2],row[4],row[5]))
    shader.set_shader_parameter("seed_id",float(row[0]))
   section.set_surface_override_material(j,shader)
  if section.name=="Stone quay and stalls":join_quay(section)
 wall([65.47,-.046,7.44,5.942,.22,5.92,0])
 for side in [-1,1]:
  wall([65.55,1,7.44+side*2.28,5.34,2.,.69,0])
 wall([67.84,.51,7.44,.23,1.16,4.87,0])
 var board=Label3D.new()
 board.text="听 松 亭"
 board.font_size=96
 board.outline_size=3
 board.pixel_size=.00367
 board.position=Vector3(62.676,3.16,7.44)
 board.rotation.y=-PI*.5
 board.modulate=Color("ffdd89")
 add_child(board)
 var verge=load("res://EastLane.glb").instantiate()
 add_child(verge)
 for part in verge.get_children():
  for j in part.mesh.get_surface_count():
   var leafmat=part.mesh.surface_get_material(j).duplicate()
   leafmat.cull_mode=BaseMaterial3D.CULL_DISABLED
   leafmat.roughness=.92
   if leafmat.albedo_color.r>.71 and leafmat.albedo_color.g<.68:evening.glass(leafmat)
   part.set_surface_override_material(j,leafmat)
 for block in JSON.parse_string(FileAccess.get_file_as_string("res://verge.json")):wall(block)
 for loc in [[44.4,12.45,.68],[48.27,2.7,.84],[54.8,12.33,.77],[59.72,1.52,.49],[62.33,12.94,.48]]:
  var shade=load("res://tree.glb").instantiate()
  add_child(shade)
  shade.position=Vector3(loc[0],-.06,loc[1])
  shade.rotation.y=loc[0]*1.74
  shade.scale=Vector3.ONE*loc[2]
  for branch in shade.get_children():branch.visibility_range_end=143
 var shore=load("res://Riverside.glb").instantiate()
 add_child(shore)
 for piece in shore.get_children():
  for idx in piece.mesh.get_surface_count():
   var mt=piece.mesh.surface_get_material(idx).duplicate()
   mt.cull_mode=BaseMaterial3D.CULL_DISABLED
   mt.roughness=.78
   if piece.name=="PineRest" and mt.albedo_color.r>.75 and mt.albedo_color.g<.31:evening.glass(mt)
   if piece.name=="Lotus":
    mt.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mt.albedo_color=mt.albedo_color.lerp(Color("336f54"),.18)
   if piece.name=="PineEscarpment":
    var ridgemat=ShaderMaterial.new()
    ridgemat.shader=load("res://ridge.gdshader")
    var rc=mt.albedo_color.srgb_to_linear()
    ridgemat.set_shader_parameter("tint",Vector3(rc.r,rc.g,rc.b))
    piece.set_surface_override_material(idx,ridgemat)
   else:piece.set_surface_override_material(idx,mt)
 for i in 9:
  var grove=load("res://sapling.glb").instantiate()
  var theta=i*2.4
  var radius=8.2+3.2*sin(i*3.8)
  grove.position=Vector3(78+radius*cos(theta),15.8-radius*.5,-11+radius*sin(theta))
  grove.rotation.y=theta
  grove.scale=Vector3.ONE*(.81+.25*sin(i*1.65))
  add_child(grove)
 var bluff_tree=load("res://sapling.glb")
 var bluff_rock=load("res://rock.glb")
 for i in 52:
  var angle=.12+i*2.4
  var rr=11.65+4.45*sin(i*1.83)
  var tx=78+rr*cos(angle)
  var tz=-11+rr*sin(angle)
  if tx<69.1:continue
  var foot=Vector3(tx,-.64,tz)
  var boulder=bluff_rock.instantiate()
  add_child(boulder)
  boulder.position=foot
  boulder.rotation.y=angle
  boulder.scale=Vector3(2.,2.4+1.4*sin(i*3.73),2.2)
  if i%3!=1:
   var sprout=bluff_tree.instantiate()
   add_child(sprout)
   sprout.position=foot
   sprout.rotation.y=angle
   sprout.scale=Vector3.ONE*(1.28+.67*cos(i*.85))
 add_child(bank_plants)
 for a in JSON.parse_string(FileAccess.get_file_as_string("res://walls.json")):wall(a)
 for bank in [0,102]:
  var sign_dir=1 if bank==0 else -1
  wall([0,-.21,bank-7*sign_dir,138,.4,44,0])
  for s in [-1,1]:
   wall([s*23,1,bank+14*sign_dir,40,3,.22,0])
   wall([s*69,1,bank,1,6,46,0])
   wall([s*56,1,bank+14*sign_dir,28,4,.2,0])
  if bank==102:wall([0,1,125,139,6,.3,0])
  else:
   wall([-40,1,-42,85,6,.3,0])
   wall([-10,1,-23,28,6,.3,0])
   wall([-53,1,-23,34,6,.3,0])
   wall([-36,1,-32.5,.25,6,19,0])
   wall([-24,1,-32.5,.25,6,19,0])
   wall([39,1,-23,61,6,.3,0])
 wall([0,-.217,-160.5,120,.4,279,0])
 for s in [-1,1]:wall([60*s,1,-160.5,.35,6,280,0])
 wall([0,1,-300,121,6,.35,0])
 for x in [-51,51]:wall([x,1,-22,18,6,.35,0])
 var gate=Label3D.new()
 add_child(gate)
 gate.position=Vector3(6,4.6,-21.64)
 gate.text="风  禾  原"
 gate.font_size=88
 gate.pixel_size=.006
 gate.modulate=Color("ffe392")
 for k in [-1,1]:
  wall([0,.018,51+k*36.75,5.96,.22,1.99,k*.18])
 for i in 36:
  var t=i*2-35
  wall([0,3.11-t*t/432.,51+t,6.15,.26,2.05,atan(t/216.)])
 for s in [-1,1]:wall([s*3,2,51,.24,8,72,0])
 seed(771)
 var tree=load("res://tree.glb")
 var stone=load("res://rock.glb")
 for bank in [0,102]:
  var step_dir=1 if bank==0 else -1
  for x in [-37,-25,-14,-6,6,14,25,37]:
   if abs(x)==6:continue
   var t=tree.instantiate()
   add_child(t)
   t.position=Vector3(x,-.1,bank+(12.2 if abs(x)>10 else 4.2)*step_dir)
   t.scale=Vector3.ONE*randf_range(.58,.94)
   t.rotation.y=randf()*TAU
   for part in t.get_children():part.visibility_range_end=100
   wall([x,1,t.position.z,.75,3,.75,0])
  for i in range(46):
   var x=(i-22.5)*1.77
   if abs(x)<4:continue
   var t=stone.instantiate()
   add_child(t)
   t.position=Vector3(x,randf_range(-4.28,-3.52),bank+step_dir*randf_range(16.8,19))
   t.scale=Vector3(randf_range(1,2),randf_range(.85,1.65),randf_range(.8,1.7))
   t.rotation.y=randf()*TAU
   t.rotation.z=randf_range(-.47,.47)
   for part in t.get_children():part.visibility_range_end=95
 var pine=tree.instantiate()
 add_child(pine)
 pine.position=Vector3(-79,18.84,18.4)
 pine.scale=Vector3.ONE*1.48
 pine.rotation.y=1.23
 var sap=load("res://sapling.glb")
 for bank in [0,102]:
  for k in range(58):
   var inst=sap.instantiate()
   var x=randf_range(-44,44)
   var z=randf_range(19,28)
   if k<16:
    x=(1 if k%2==0 else -1)*randf_range(37,44)
    z=randf_range(-12,17)
   z=max(z,29.5)
   if bank==0 and abs(x-6)<6: x=-17
   if bank==0 and abs(x+30)<10: x=-48
   add_child(inst)
   inst.position=Vector3(x,-.46,bank+(-z if bank==0 else z))
   inst.rotation.y=randf()*TAU
   inst.scale=Vector3.ONE*randf_range(.9,1.83)
 for k in range(79):
  var inst=sap.instantiate()
  add_child(inst)
  var x=randf_range(-61,61)
  var z=randf_range(-308,-301)
  if k<54:
   x=(1 if k%2==0 else -1)*randf_range(59,66)
   z=randf_range(-299,-32)
  if z> -46 and x< -21:z-=24
  inst.position=Vector3(x,-.34,z)
  inst.rotation.y=randf()*TAU
  inst.scale=Vector3.ONE*randf_range(.93,1.85)
 # Both willow assets share the same branch layout and five leaf materials.
 for item in get_children():
  if item.scene_file_path=="res://tree.glb":
   var crown=item.get_node("Arched willow leaves")
   willows.append(crown)
   full_canopy=crown.mesh
  elif item.scene_file_path=="res://sapling.glb" and not light_canopy:
   light_canopy=item.get_node("Arched willow leaves").mesh
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-46,-54,0)
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=195.0
 sun.light_energy=1.24
 sun.light_color=Color("fff1d5")
 sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
 var e=Environment.new()
 e.background_mode=Environment.BG_SKY
 e.sky=Sky.new()
 var sky_mat=ShaderMaterial.new()
 sky_mat.shader=load("res://clouds.gdshader")
 e.sky.sky_material=sky_mat
 evening.track(sky_mat)
 e.fog_enabled=true
 e.fog_density=.00124
 e.fog_light_color=Color("79b5e2")
 e.fog_sun_scatter=0.0
 e.fog_sky_affect=.27
 e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 e.ssao_enabled=true
 e.ssao_radius=.52
 e.ssao_intensity=2
 e.background_color=Color("b9dff6")
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color("ffecd4")
 e.ambient_light_energy=.35
 e.adjustment_enabled=true
 e.adjustment_contrast=1.065
 e.adjustment_saturation=1.18
 eye.environment=e
 cam.environment=e
 for i in 3:
  var x=(i-1)*12
  var title=Label3D.new()
  add_child(title)
  title.text=names[i]
  title.position=Vector3(x,2.96,4.24)
  title.font_size=70
  title.pixel_size=.005
  title.modulate=Color("ffe196")
  for k in 3:
   var signboard=Label3D.new()
   add_child(signboard)
   signboard.font_size=64
   signboard.pixel_size=.0042
   signboard.modulate=Color("ffeac2")
   if i==0:
    signboard.text=["听","溪","茶"][k]
    signboard.position=Vector3(x-1.75+k*.575,2.58,-2.69)
   elif i==1:
    signboard.text=["青","岚","宿"][k]
    signboard.position=Vector3(x+1.75+k*.53,2.16,4.43)
   else:
    signboard.text=["松","风","书"][k]
    signboard.position=Vector3(x+2.12+k*.33,2.47,4.57)
  for j in (3 if i==1 else 2):
   var light=OmniLight3D.new()
   add_child(light)
   light.position=Vector3(x,2.42+3.4*j,0)
   light.light_color=Color("ffcc88")
   light.light_energy=1.74
   light.omni_range=6
 add_child(wild)
 if not "--pathcheck" in OS.get_cmdline_user_args():
  for enemy in wild.units:enemy.node.hide()
  wild.reticle.hide()
 add_child(p)
 var c=CollisionShape3D.new()
 p.add_child(c)
 c.shape=CapsuleShape3D.new()
 c.shape.height=1.72
 c.shape.radius=.28
 c.position.y=.86
 p.floor_snap_length=.34
 p.floor_constant_speed=true
 p.add_child(cam)
 cam.position.y=1.57
 cam.fov=72
 p.position=Vector3(0,3.42,54)
 add_child(ui)
 ui.position=Vector2(24,24)
 ui.add_theme_font_size_override("font_size",23)
 ui.add_theme_constant_override("outline_size",7)
 homes=JSON.parse_string(FileAccess.get_file_as_string("res://rooms.json"))
 for m in homes:
  for level in int(m[6]):
   var glow=OmniLight3D.new()
   add_child(glow)
   glow.position=Vector3(m[1]-sign(m[7])*m[4]*.34,level*3.13+2.18,m[2]+m[3]*sin(float(m[0])+level)*.82)
   glow.light_color=Color(["ffcb86","ffdeb4","ffbd70","ffe3bf"][(int(m[0])+level)%4])
   glow.light_energy=1.04+.31*cos(level+float(m[0]))
   glow.omni_range=3.74
   if int(m[0])==29:
    var reed=OmniLight3D.new()
    add_child(reed)
    reed.position=Vector3(m[1]+1.64,2.14,m[2]+.66)
    reed.light_color=Color("ffce88")
    reed.light_energy=1.72
    reed.omni_range=3.45
    lamps.append(reed)
   lamps.append(glow)
 for m in homes:
  var cat=int(m[9])
  if cat not in [1,2,3,5,6,8]:continue
  var sg=m[3]
  var dir=(-1 if m[7]<0 else 1)*(1 if int(m[0])%2 else -1)
  var nameplate=Label3D.new()
  add_child(nameplate)
  nameplate.rotation.y=0 if sg>0 else PI
  nameplate.font_size=96
  nameplate.outline_size=3
  nameplate.modulate=Color("ffe2a0")
  nameplate.pixel_size=.00328
  nameplate.line_spacing=-13
  if cat==8:
   nameplate.text="青 岚 会 馆" if m[0]==18 else "溪 山 堂"
   nameplate.position=Vector3(m[1],2.72,m[2]+sg*(m[5]+(1.96 if m[0]==18 else 1.39)+.325))
  else:
   nameplate.text={1:"绣\n坊",2:"布\n行",3:"药\n庐",5:"染\n坊",6:"书\n楼"}[cat]
   nameplate.position=Vector3(m[1]+dir*(m[4]-.45),1.64,m[2]+sg*(m[5]+1.719))
 # Paper lamp on the recessed sill, in the mirrored third-floor study.
 for box_def in [[1.015,.088,.252,0],[1.208,.364,.215,1],[1.418,.069,.292,0]]:
  var lamp_piece=MeshInstance3D.new()
  var cuboid=BoxMesh.new()
  cuboid.size=Vector3(box_def[2],box_def[1],box_def[2])
  lamp_piece.mesh=cuboid
  lamp_piece.position=Vector3(-59.47,6.26+box_def[0],-11.284)
  var paper=StandardMaterial3D.new()
  paper.albedo_color=Color("ffe0a2" if box_def[3]==1 else "552a16")
  if box_def[3]==1:evening.glass(paper)
  lamp_piece.material_override=paper
  add_child(lamp_piece)
 evening.setup(sun,e,homes)
 if "--dusk" in OS.get_cmdline_user_args():evening.change(true)
 if "--streets" in OS.get_cmdline_user_args():
  test=true
  inspect_streets()
  return
 if "--gallery" in OS.get_cmdline_user_args():
  test=true
  ui.hide()
  wild.info.hide()
  wild.reticle.hide()
  gallery()
  return
 if "--audit" in OS.get_cmdline_user_args() or "--tour" in OS.get_cmdline_user_args():
  test=true
  ui.hide()
  wild.info.hide()
  wild.reticle.hide()
  survey()
  return
 if "--foothills" in OS.get_cmdline_user_args():
  test=true
  ui.hide()
  wild.info.hide()
  wild.reticle.hide()
  cam.fov=62
  await snap("Foothills",Vector3(4,1.57,-151),Vector3(0,2,-211))
  await snap("FoothillSky",Vector3(-32,39,-130),Vector3(6,0,-222))
  return
 if "--teacheck" in OS.get_cmdline_user_args():
  test=true
  ui.hide()
  wild.info.hide()
  wild.reticle.hide()
  cam.fov=60
  await snap("Weave",Vector3(25.13,1.52,114.03),Vector3(26.64,1.18,116))
  await snap("ReedBed",Vector3(24.18,1.45,114.17),Vector3(21.8,1,116.22))
  await snap("TeaWindow",Vector3(-14.64,4.73,.7),Vector3(-12,4.45,12))
  return
 if "--foam" in OS.get_cmdline_user_args():
  test=true
  ui.hide()
  wild.info.hide()
  wild.reticle.hide()
  cam.fov=60
  cam.global_position=Vector3(135,5.52,56)
  cam.look_at(Vector3(161,6.54,38))
  for warmup in 7:await RenderingServer.frame_post_draw
  for i in 24:
   for j in 2:await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../Pulse%02d.jpg"%i),.945)
  get_tree().quit()
  return
 if "--quarter" in OS.get_cmdline_user_args():
  test=true
  ui.hide()
  wild.info.hide()
  cam.fov=64
  await snap("Tide",Vector3(-37,4.5,31),Vector3(0,1.6,56))
  await snap("QuietStudy",Vector3(-59.73,7.85,-14.95),Vector3(-57.69,7.45,-13.27))
  await snap("PrintRoom",Vector3(47.56,7.84,116.25),Vector3(49.76,7.62,115.19))
  await snap("Embroidery",Vector3(36.43,4.49,-13.59),Vector3(37.4,4.15,-15.73))
  await snap("SeamLoft",Vector3(34.66,4.71,-12.53),Vector3(37.29,4.51,-14.89))
  evening.change(true)
  await snap("NightPines",Vector3(55.06,1.56,8.68),Vector3(65.47,3.47,7.44))
  await snap("NightMarket",Vector3(-21,1.62,10),Vector3(-6,2.7,4.41))
  await snap("NightArch",Vector3(-1.34,3.01,24),Vector3(.6,3.2,49))
  await snap("NightFalls",Vector3(71,15,52),Vector3(195,21,53))
  await snap("NightReed",Vector3(25.13,1.52,114.03),Vector3(26.64,1.18,116))
  await snap("NightTea",Vector3(-14.64,4.73,.7),Vector3(-12,4.45,12))
  await snap("NightBridge",Vector3(-37,4.5,31),Vector3(0,1.6,56))
  await snap("NightStudy",Vector3(-59.73,7.85,-14.95),Vector3(-57.69,7.45,-13.27))
  await snap("NightHall",Vector3(2,1.57,90.6),Vector3(0,3.,102))
  evening.change(false)
  await snap("EastSeat",Vector3(46.1,1.54,10.31),Vector3(50.6,.89,12.87))
  await snap("BambooWalk",Vector3(51.29,1.55,6.93),Vector3(56.87,1.13,2.14))
  await snap("PineRest",Vector3(55.06,1.56,8.68),Vector3(65.47,3.47,7.44))
  await snap("RestView",Vector3(65.61,1.64,7.29),Vector3(56,1.7,8.74))
  await snap("RidgePath",Vector3(52,1.61,7.25),Vector3(78,9,-8))
  await snap("Ford",Vector3(77,1.44,30),Vector3(98,-1.54,37))
  await snap("Meander",Vector3(86,10,52),Vector3(126,1,54))
  await snap("Weave",Vector3(25.13,1.52,114.03),Vector3(26.64,1.18,116))
  await snap("ReedBed",Vector3(24.18,1.45,114.17),Vector3(21.8,1,116.22))
  await snap("TeaWindow",Vector3(-14.64,4.73,.7),Vector3(-12,4.45,12))
  await snap("BasinEdge",Vector3(135,5.52,56),Vector3(161,6.54,38))
  await snap("Cascade",Vector3(71,15,52),Vector3(195,21,53))
  await snap("Hillside",Vector3(21,12.8,17),Vector3(78,22,-11))
  await snap("LotusReach",Vector3(-15,-1.65,22),Vector3(-17,-3.56,30))
  await snap("EastTower",Vector3(32,1.72,8.26),Vector3(78,19,-11))
  await snap("QuayGarden",Vector3(-3.32,1.55,11.86),Vector3(-10.76,.98,13.81))
  await snap("ArchWalk",Vector3(-1.34,3.01,24),Vector3(.6,3.2,49))
  await snap("Lane",Vector3(25,1.61,8),Vector3(42,1.78,5.1))
  await snap("BridgeView",Vector3(-20,6,18),Vector3(-2,3,51))
  await snap("Kiln",Vector3(-19,1.58,9.43),Vector3(-25,2.12,1))
  await snap("Dye",Vector3(-30,1.58,9.67),Vector3(-36,3,0))
  await snap("CourtGate",Vector3(33,1.57,9.2),Vector3(35,1.82,1))
  await snap("HallFront",Vector3(2,1.57,90.6),Vector3(0,3.,102))
  await snap("Verge",Vector3(-5.35,1.57,13.33),Vector3(-11,.08,16.7))
  await snap("Garden",Vector3(-6.78,1.56,13.51),Vector3(-7.87,.25,15.15))
  await snap("WaterLane",Vector3(-18,7.2,80),Vector3(0,3.9,102))
  cam.fov=48
  await snap("Vista",Vector3(-88,24,25),Vector3(0,13,34))
  get_tree().quit()
  return
 if "--pathcheck" in OS.get_cmdline_user_args():
  test=true
  ui.hide()
  wild.info.hide()
  wild.reticle.hide()
  trail()
  return
 if "--land" in OS.get_cmdline_user_args():
  test=true
  ui.hide()
  cam.fov=48
  await snap("Vista",Vector3(-88,24,25),Vector3(0,13,34))
  cam.fov=72
  await snap("BankDetail",Vector3(-4,1.57,13.25),Vector3(-1,.57,25))
  await snap("GateDetail",Vector3(6,1.57,-10),Vector3(6,2.29,-24))
  await snap("PlainDetail",Vector3(.5,1.57,-44),Vector3(-4,1.81,-72))
  await snap("HuntDetail",Vector3(-12,1.57,-57),Vector3(-15,.99,-66))
  cam.fov=46
  await snap("River",Vector3(-36,5,30),Vector3(0,1,55))
  await snap("Bamboo",Vector3(-58,4,23),Vector3(-57,4.5,12))
  await snap("Fields",Vector3(-30,17,77),Vector3(39,10,127))
  get_tree().quit()
  return
 test="--check" in OS.get_cmdline_user_args()
 if test:
  ui.hide()
  verify()
 else:
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  if DisplayServer.get_name()!="headless":
   lingli_ui=preload("res://ui/lingli_hud.gd").new()
   add_child(lingli_ui)
   lingli_ui.setup(self,"village")
   jumping.hints(lingli_ui)
   if OS.get_cmdline_user_args().is_empty():
    vitals.begin(self,false)
    showers=preload("res://runtime/showers.gd").new()
    add_child(showers)
    sky_clock.bind(sun,e,vitals.clock_hour)
    sync_weather(0.)
    satchel=preload("res://runtime/satchel.gd").new()
    add_child(satchel)
    satchel.setup(self)
    pause_ui.setup(self,false)
    devbench.setup(self,false)
   ui.modulate.a=0.
   wild.info.modulate.a=0.
func apply_quality(level):
 # A live reflection draws the valley again, including its shadow passes.
 mirror.render_target_update_mode=SubViewport.UPDATE_ALWAYS if level==2 else SubViewport.UPDATE_DISABLED
 river_material.set_shader_parameter("live_reflection",level==2)
 if level==2:update_reflection()
 for crown in willows:
  crown.mesh=full_canopy if level==2 else light_canopy
 for part in backdrop:
  part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if level==2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 cull_meadow=level!=2
 update_meadow()
 evening.keylight.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if level==2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 bank_plants.apply_quality(level)
 evening.keylight.shadow_enabled=level>0
 evening.keylight.directional_shadow_max_distance=195. if level==2 else 55.
 evening.env.ssao_enabled=level==2
 evening.allow_glow=level>0
 evening.env.glow_enabled=evening.dusk and evening.allow_glow

var vista=false
func _input(ev):
 if pause_ui.is_inside_tree() and pause_ui.handle(ev):return
 if test:return
 if satchel and not vista and not lingli_ui.is_modal_open() and satchel.handle(ev):
  get_viewport().set_input_as_handled()
  return
 if lingli_ui and lingli_ui.handle_input(ev):
  get_viewport().set_input_as_handled()
  return
 if lingli_ui and lingli_ui.is_modal_open():return
 if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_N:
  if vitals.enabled:
   sky_clock.skip()
   sync_weather(0.)
  else:evening.change(not evening.dusk)
 if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_V:
  vista=not vista
  if satchel:satchel.visible=not vista
  ui.visible=not vista
  wild.info.visible=not vista
  wild.reticle.visible=false
  if vista:
   cam.fov=48
   cam.global_position=Vector3(-88,24,25)
   cam.look_at(Vector3(0,13,34))
  else:
   cam.fov=72
   cam.position=Vector3(0,1.57,0)
   cam.rotation=Vector3.ZERO
 if vista:return
 if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_SPACE and not devbench.world.flying:jumping.request()
 if ev.is_action_pressed("ui_cancel"):Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 if ev is InputEventMouseButton and ev.pressed:
  if lingli_ui and lingli_ui.is_point_on_hud(ev.position):return
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 if ev is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
  var motion=pause_ui.mouse(ev)
  p.rotate_y(-motion.x*.002)
  cam.rotation.x=clamp(cam.rotation.x-motion.y*.002,-1.4,1.4)
func sync_weather(dt):
 sky_clock.update(dt,p.position.y,p.position)
 vitals.clock_hour=sky_clock.time
 if evening.dusk!=(sky_clock.night>.5):
  evening.change(sky_clock.night>.5)
  evening.env.sky.sky_material.set_shader_parameter("dusk",false)
  sky_clock.delay=0.
  sky_clock.update(0.,p.position.y,p.position)
 evening.env.ambient_light_energy=.35-.12*sky_clock.night
 var covered=absf(p.position.x)<3. and p.position.z>17. and p.position.z<92.
 if sky_clock.rain>.001 and not covered:
  for m in homes:
   if absf(p.position.x-m[1])<m[4] and absf(p.position.z-m[2])<m[5] and p.position.y<m[6]*3.13:
    covered=true
    break
 showers.follow(p,sky_clock.rain,dt,covered or vista)

func _physics_process(dt):
 if vitals.enabled:sync_weather(dt)
 if vista:return
 if satchel and satchel.panel.visible:
  walking=Vector3.ZERO
  return
 if p.position.y < -5:p.position=Vector3(0,1,9)
 if not test:
  if lingli_ui and lingli_ui.is_modal_open():direction=Vector3.ZERO
  else:direction=p.basis*Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
  ui.text="V 全景   ·   N 昼夜   ·   WASD 走动   ·   鼠标看向   ·   Esc 释放鼠标"
  for i in 3:
   if p.position.distance_to(Vector3((i-1)*12,0,-.2))<2:
    if Input.is_key_pressed(KEY_E) and not (lingli_ui and lingli_ui.is_modal_open()):state[i]=true
    ui.text=names[i]+"   ·   "+("已接取（演示）  " if state[i] else "按 E 试接委托  ")+quest[i]
 if not test:
  if not devbench.enabled and p.position.z < -24 and p.position.z > -27 and direction.z<0 and abs(p.position.x-6)<4 and not Input.is_key_pressed(KEY_SHIFT):
   get_tree().change_scene_to_file("res://March.tscn")
   return
  wild.info.text="出城进原野  ·  按住 Shift 穿门可走近郊    B  狼王"
  if last_name!="":wild.info.text=last_name
  if not (lingli_ui and lingli_ui.is_modal_open()) and not devbench.enabled and Input.is_key_pressed(KEY_B):
   get_tree().set_meta("boss",true)
   get_tree().change_scene_to_file("res://March.tscn")
   return
  if vitals.enabled:
   if not lingli_ui.is_modal_open():
    if vitals.tick(dt,Input.is_key_pressed(KEY_SHIFT) and direction.length_squared()>.01):direction*=1.95
   direction*=clampf(vitals.stats.speed/23.,.82,1.2)
  elif Input.is_key_pressed(KEY_SHIFT):direction*=1.95
 walking=walking.move_toward(direction*4,dt*43.) if vitals.enabled else direction*4
 p.velocity.x=walking.x
 p.velocity.z=walking.z
 if not devbench.tick(dt,lingli_ui and lingli_ui.is_modal_open()):jumping.move(p,dt,lingli_ui and lingli_ui.is_modal_open())
 vitals.sync(dt)
 if satchel:satchel.refresh()
 if lingli_ui:lingli_ui.sync_village(self,dt)
func snap(file,pos,target):
 if "--route" in OS.get_cmdline_user_args():return
 cam.global_position=pos
 cam.look_at(target)
 for i in 4:await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../"+file+".png"))
func verify():
 await snap("Panorama",Vector3(-38,21,58),Vector3(-1,2,21))
 await snap("Quay",Vector3(1,3.5,14.7),Vector3(-2,4,0))
 await snap("Tea",Vector3(-11.11,1.65,3.34),Vector3(-13.71,1.21,-.52))
 await snap("Inn",Vector3(.62,1.57,2.49),Vector3(-.83,1.37,-2.24))
 await snap("Books",Vector3(12.76,1.59,3.26),Vector3(10.03,1.13,-.5))
 await snap("BridgeView",Vector3(-20,6,18),Vector3(-2,3,51))
 await snap("Market",Vector3(-23,2,13),Vector3(-13,2,4))
 await snap("Suite",Vector3(.96,8.36,2.84),Vector3(-1.75,7.82,-1))
 cam.position=Vector3(0,1.57,0)
 p.position=Vector3(0,.2,92)
 direction=Vector3.FORWARD
 for i in 1370:
  await get_tree().physics_frame
  if i%200==0:print("bridge ",p.position)
 print("reception ",p.position)
 for x in [0,-12,12]:
  p.position=Vector3(x,.03,6)
  for q in [[0,3],[3,3],[3,-3],[1,-3],[1,3],[3,3],[3,-3],[3,3],[1,3],[1,-3],[3,-3],[3,3]]:
   if x!=0 and q==[1,-3]:q=[3,3]
   elif x!=0 and q==[1,3]:break
   for i in 160:
    var d=Vector3(x+q[0],0,q[1])-p.position
    d.y=0
    if d.length()<.07:break
    direction=d.normalized()
    await get_tree().physics_frame
   print("walk ",p.position)
 get_tree().quit()














func trail():
 p.position=Vector3(0,.1,10)
 for q in [[-5.15,13.22,"Shore",-10,25],[0,9],[6,8],[6,-9,"Gate",6,-24],[6,-25],[4,-35],[.5,-44,"Plain",-5,-78],[-12,-57,"Hunt",-15,-67]]:
  for i in 320:
   var d=Vector3(q[0],0,q[1])-p.position
   d.y=0
   if d.length()<.077:break
   direction=d.normalized()*1.8
   await get_tree().physics_frame
  direction=Vector3.ZERO
  print("path ",q," ",p.position)
  if q.size()>2 and DisplayServer.get_name()!="headless":
   cam.look_at(Vector3(q[3],2.18 if q[2]=="Gate" else .99,q[4]))
   if q[2]=="Hunt":
    wild.tick(0,p,cam,true)
    cam.look_at(wild.units[0].node.position+Vector3.UP*.84)
    wild.fire(cam)
    wild.tick(0,p,cam,true)
   for i in 4:await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../"+q[2]+".png"))
 var foe=wild.units[0]
 foe.hp=60
 for i in 3:
  cam.look_at(foe.node.position+Vector3.UP*.84)
  wild.delay=0
  wild.fire(cam)
 print("kill ",foe.hp," count ",wild.defeated)
 p.position=Vector3(0,.01,-47)
 for i in 1100:wild.tick(1./60,p,cam,false)
 print("respawn ",foe.hp," ",foe.node.visible)
 p.position=foe.home+Vector3(0,0,6)
 for i in 150:wild.tick(1./60,p,cam,false)
 print("chase and damage ",wild.hp)
 var boss=wild.units[-1]
 p.position=boss.home+Vector3(0,0,10)
 for i in 12:
  cam.look_at(boss.home+Vector3.UP*1.55)
  wild.delay=0.
  wild.fire(cam)
 print("boss ",boss.hp," cleared ",wild.cleared)
 get_tree().quit()







func house_name(m):
 return ["竹居","绣楼","布行","药铺","陶坊","染坊","藏书楼","花院","会馆","钟楼"][int(m[9])]+" · %02d"%(m[0]+1)
func survey():
 var photos="--tour" in OS.get_cmdline_user_args()
 var count=0
 var levels=0
 await get_tree().physics_frame
 for m in homes:
  var x=m[1]
  var z=m[2]
  var s=m[3]
  var b=m[5]
  var stair=m[7]
  var land=m[8]+.52
  var n=int(m[6])
  if photos and int(m[0]) not in [2,3,5,9,18,33,4]:continue
  var street=b+(4.21 if m[9]==7 else 2.17)
  var pts=[[0,0,0]]
  for l in n-1:
   pts.append_array([[0,land,l],[stair,land,l],[stair,-land,l+1],[0,-land,l+1],[0,0,l+1]])
  for l in range(n-1,0,-1):
   pts.append_array([[0,-land,l],[stair,-land,l],[stair,land,l-1],[0,land,l-1],[0,0,l-1]])
  pts.append([0,street,0])
  p.position=Vector3(x,.045,z+s*street)
  p.velocity=Vector3.ZERO
  direction=Vector3.ZERO
  cam.position=Vector3(0,1.57,0)
  var good=true
  for q in pts:
   var goal=Vector3(x+q[0],3.13*q[2],z+s*q[1])
   for j in 109:
    var d=goal-p.position
    d.y=0
    if d.length()<.072:break
    direction=d.normalized()*min(2.1,d.length()*12.)
    await get_tree().physics_frame
   direction=Vector3.ZERO
   if goal.distance_to(p.position)>.19:
    print("BLOCK ",int(m[0])," goal ",goal," actual ",p.position)
    good=false
    break
   if photos and q[0]==0 and q[1]==0 and q[2]==0:
    cam.fov=78
    await snap("Door%02d"%int(m[0]),Vector3(x,1.57,z+s*(b-.32)),Vector3(x-.51,1.31,z-s*.76))
    photos=false
   if int(m[0])==4 and q[2]==2 and q[0]==0 and q[1]==0 and "--tour" in OS.get_cmdline_user_args():
    await snap("Upper",Vector3(x+.44,7.83,z+s*2.24),Vector3(x-1.58,7.54,z-s*.47))
  photos="--tour" in OS.get_cmdline_user_args()
  if good:
   count+=1
   levels+=n
   print("OK ",house_name(m)," FLOORS ",n)
 print("PASSED ",count," FLOORS ",levels)
 get_tree().quit()

func gallery():
 cam.fov=76
 for m in homes:
  var s=m[3]
  await snap("Door%02d"%int(m[0]),Vector3(m[1]+.26,1.57,m[2]+s*(m[5]-.32)),Vector3(m[1]-.51,1.23,m[2]-s*.76))
  for lv in range(1,int(m[6])):
   var yy=lv*3.13
   await snap("Floor%02d_%d"%[int(m[0]),lv+1],Vector3(m[1]+.48*sign(m[7]),yy+1.57,m[2]+s*1.99),Vector3(m[1]-1.67*sign(m[7]),yy+1.14,m[2]-s*.49))
  if m[0]==4 or m[0]==33:
   var h=(m[6]-1)*3.13
   await snap("Top%02d"%int(m[0]),Vector3(m[1]+.36,h+1.57,m[2]+s*1.92),Vector3(m[1]-1.4,h+1.42,m[2]-s*.55))
 cam.fov=69
 for q in [["Tea",-12,0],["TeaUpper",-12,1],["Books",12,0],["BooksUpper",12,1],["Inn",0,0],["InnUpper",0,1],["Suite",0,2]]:
  await snap(q[0],Vector3(q[1]+.66,q[2]*3.4+1.59,3.28),Vector3(q[1]-1.57,q[2]*3.4+1.27,-.82))
 await snap("Moon",Vector3(35.32,1.57,5.87),Vector3(35.32,1.22,-2))
 await snap("TowerEntry",Vector3(-30,1.57,-19.3),Vector3(-30,4.1,-30))
 get_tree().quit()

func inspect_streets():
 await get_tree().physics_frame
 var count=0
 for m in homes:
  var s=m[3]
  var bank=0 if s==1 else 102
  var route=[[6,bank+s*8]]
  if abs(m[2]-bank)>9:route.append([6,bank-s*7.2])
  if m[0]==33:
   route.append([-29.7,-7.2])
   route.append([-29.7,-20])
  route.append([m[1],route.back()[1]])
  route.append([m[1],m[2]])
  p.position=Vector3(0,.03,bank+s*8)
  p.velocity=Vector3.ZERO
  direction=Vector3.ZERO
  var good=true
  for q in route:
   for t in 630:
    var d=Vector3(q[0],0,q[1])-p.position
    d.y=0
    if d.length()<.083:break
    direction=d.normalized()*min(2.35,d.length()*11.)
    await get_tree().physics_frame
   direction=Vector3.ZERO
   if Vector3(q[0],0,q[1]).distance_to(p.position)>.24:
    print("BLOCK ",m[0]," ",q," ",p.position)
    good=false
    break
  if good:count+=1
 print("Street passed ",count)
 p.position=Vector3(.0,.049,8.)
 p.velocity=Vector3.ZERO
 for goal in [Vector3(65.64,.064,7.44),Vector3(66.89,.064,6.18),Vector3(66.89,.064,8.7),Vector3(65.19,.064,7.44),Vector3(.0,.04,8.)]:
  for i in 1800:
   var diff=goal-p.position
   diff.y=0
   if diff.length()<.081:break
   direction=diff.normalized()*min(1.87,diff.length()*9.)
   await get_tree().physics_frame
  direction=Vector3.ZERO
  if goal.distance_to(p.position)>.19:
   print("BLOCK PineRest ",goal," at ",p.position)
   break
  print("REST OK ",p.position)
 get_tree().quit()






























