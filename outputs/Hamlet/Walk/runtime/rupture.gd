extends Node3D
const ROCKS=[preload("res://Schist0.glb"),preload("res://Schist1.glb"),preload("res://Schist2.glb")]
var blocks=[]
var cloud
var size=0.
var ring=false
var seed_rng=RandomNumberGenerator.new()
var cracks=ImmediateMesh.new()
var seams=[]
func setup(distance,circle):
	size=distance
	ring=circle
	seed_rng.seed=321
	cloud=preload("res://runtime/plume.gd").new()
	add_child(cloud)
	cloud.setup(true)
	var stone=StandardMaterial3D.new()
	stone.albedo_texture=preload("res://west_rock_albedo.png")
	stone.normal_enabled=true
	stone.normal_texture=preload("res://west_rock_normal.png")
	stone.uv1_triplanar=true
	stone.uv1_scale=Vector3.ONE*1.4
	stone.albedo_color=Color("ad8867")
	stone.roughness=.92
	for j in 46:
		var holder=Node3D.new()
		add_child(holder)
		var rock=ROCKS[j%3].instantiate()
		holder.add_child(rock)
		var box=AABB()
		for m in rock.find_children("*","MeshInstance3D",true,false):
			m.material_override=stone
			var b=(holder.global_transform.affine_inverse()*m.global_transform)*m.get_aabb()
			box=box.merge(b) if box.has_volume() else b
		var sc=1./box.size[box.get_longest_axis_index()]
		rock.scale*=sc
		rock.position=-box.get_center()*sc
		var angle=seed_rng.randf_range(-.9,.9) if not ring else j*2.4
		var d=size*sqrt(seed_rng.randf_range(.04,.99))
		var dir=Vector3(sin(angle),0,-cos(angle))
		var big=j<19
		var radius=seed_rng.randf_range(.72,1.77) if big else seed_rng.randf_range(.12,.46)
		var base=dir*d
		var world=get_parent().get_parent()
		if world.get("prairie")!=null:
			var p=to_global(base)
			base.y=world.prairie.surface(p.x,-p.z)-global_position.y
		blocks.append([holder,base,dir,radius,d/16.,big,seed_rng.randf_range(.65,1.45)])
	var v=MeshInstance3D.new()
	add_child(v)
	v.mesh=cracks
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo=true
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	v.material_override=m
	for j in 6:
		var path=[]
		var angle=(j-2.5)*.31+seed_rng.randf_range(-.09,.09) if not ring else j*2.4
		var axis=Vector3(sin(angle),0,-cos(angle))
		var flank=axis.cross(Vector3.UP)
		var start=seed_rng.randf_range(.05,.37)
		for k in 16:
			var u=start+(1.-start)*k/15.
			var p=axis*u*size+flank*(seed_rng.randf_range(-.16,.16)+.16*sin(k*.86+j))
			var world=get_parent().get_parent()
			if world.get("prairie")!=null:
				var q=to_global(p)
				p.y=world.prairie.surface(q.x,-q.z)-global_position.y
			path.append(p+Vector3.UP*.048)
		seams.append(path)
		for k in [5,10]:
			var p=path[k]
			seams.append([p,p+flank*.24+axis*.12,p+flank*.38+axis*.07,p+flank*.49+axis*.31])

func roll(age,t):
	cloud.begin(age)
	for i in blocks.size():
		var b=blocks[i]
		var u=clampf((age-b[4])/.52,0.,1.)
		var lift=sin(u*PI)
		var obj=b[0]
		obj.visible=u>0. and u<1.
		var r=b[3]
		obj.scale=Vector3(1.,1.22,.82)*r*maxf(.001,smoothstep(0.,.1,u)*(1.-smoothstep(.71,1.,u)))
		obj.position=b[1]+b[2]*u*(.32 if b[5] else 1.2)
		obj.position.y+=(-.34+.62*lift*b[6]) if b[5] else lift*1.8*b[6]
		obj.rotation=Vector3(-.54*lift,b[6]*11.,.38*cos(i)+u*(.26 if b[5] else 6.))
		cloud.puff(b[1]+b[2]*u*.8+Vector3.UP*u*.9,.45+u,.24+u*.84,i,lift*.89)
	cloud.geo.surface_end()
	cracks.clear_surfaces()
	if age<.045:return
	cracks.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for path in seams:
		for i in path.size()-1:
			var a=path[i]
			var b=path[i+1]
			var u=age-a.length()/16.
			var w=(b-a).cross(Vector3.UP).normalized()*(.014+.028*abs(sin(i*2.1)))
			cracks.surface_set_color(Color(2.45,.79,.08,1.) if u<.13 else Color(.11,.052,.026,.84*(1.-smoothstep(.6,1.,t))))
			if u<0.:w=Vector3.ZERO
			for p in [a-w,a+w,b+w,a-w,b+w,b-w]:cracks.surface_add_vertex(p)
	cracks.surface_end()
