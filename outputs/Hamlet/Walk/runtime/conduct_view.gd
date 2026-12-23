extends Node3D
var mesh=ImmediateMesh.new()
var rock
var plume
var fallback
func setup(id):
	if id=="fire":
		plume=preload("res://runtime/plume.gd").new()
		add_child(plume)
		plume.setup()
		return
	if id=="water":
		fallback=preload("res://runtime/strand.gd").new()
		add_child(fallback)
		fallback.setup(true)
		return
	if id=="earth":
		rock=preload("res://Schist0.glb").instantiate()
		add_child(rock)
		var stone=StandardMaterial3D.new()
		stone.albedo_texture=preload("res://west_rock_albedo.png")
		stone.normal_enabled=true
		stone.normal_texture=preload("res://west_rock_normal.png")
		stone.uv1_triplanar=true
		stone.uv1_scale=Vector3.ONE*1.6
		stone.roughness=.92
		var box=AABB()
		for part in rock.find_children("*","MeshInstance3D",true,false):
			part.material_override=stone
			var b=part.global_transform*part.get_aabb()
			box=box.merge(b) if box.has_volume() else b
		var size=2.65/maxf(.1,box.size[box.get_longest_axis_index()])
		rock.scale*=size
		rock.position=-box.get_center()*size
		return
	var node=MeshInstance3D.new()
	add_child(node)
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo=true
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	node.material_override=mat

func strip(a,b,width,col):
	mesh.surface_set_color(col)
	for v in [a-width,b-width,a+width,b-width,b+width,a+width]:mesh.surface_add_vertex(v)

func paint(c):
	var t=c.elapsed
	if c.id=="earth":
		position=c.center
		rotation.y=t*.62
		return
	if c.id=="fire":
		plume.jet(c)
		return
	if c.id=="water":
		var path=PackedVector3Array()
		for i in 25:
			var u=i/24.
			path.append(c.origin.lerp(c.center,u)+Vector3.UP*.33*sin(u*PI))
		fallback.flow(path,t,0,1.,c.focus)
		return
	var side=c.forward.cross(Vector3.UP)
	mesh.clear_surfaces()
	if c.id=="metal" and (not c.rack.units.any(func(u):return u.trail.size()>=2)):return
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var tint=Color(1.8,1.3,.43,.82)
	match c.id:
		"wood":tint=Color(.56,1.16,.23,.95)
		"water":tint=Color(.72,1.62,2.,.84) if c.focus else Color(.17,1.29,1.84,.61)
		"fire":tint=Color(2.4,.69,.09,.82)
	if c.id=="metal":
		for i in c.rack.units.size():
			var u=c.rack.units[i]
			var line=u.trail
			if line.is_empty():continue
			var col=Color(.45,1.7,2.) if u.ready else tint
			if not c.rack.chosen(i):col*=.52
			for j in range(1,line.size()):
				var w=Vector3.UP*(1.-j*.09)
				strip(line[j-1],line[j],w*.135,Color(col,.28-j*.026))
				strip(line[j-1],line[j],w*.039,Color(col,.96-j*.092))
			if c.rack.selected==i or u.ready:
				for j in 16:
					var a=j*TAU/16.
					var b=(j+1)*TAU/16.
					strip(line[0]+(side*cos(a)+Vector3.UP*sin(a))*.33,line[0]+(side*cos(b)+Vector3.UP*sin(b))*.33,(side*cos(a)+Vector3.UP*sin(a))*.022,col)
	elif c.id=="wood":
		for k in 5:
			var last=c.center-Vector3.UP*.87
			for i in range(1,22):
				var u=i/21.
				var a=k*TAU/5.+u*4.+t
				var radial=Vector3(cos(a),0,sin(a))
				var p=c.center+radial*(.22+sin(u*PI)*1.17)+Vector3.UP*(u*2.5-.87)
				strip(last,p,radial*(.095-.065*u),tint.darkened(.5*(1.-u)))
				if i%4==0:strip(p,p+radial*.38+Vector3.UP*.24,Vector3.UP*.075,tint)
				last=p
		if c.focus and not c.caught.is_empty():strip(c.center,c.caught.node.position+Vector3.UP,Vector3.UP*.04,tint)
	mesh.surface_end()
