extends MeshInstance3D
var geo=ImmediateMesh.new()
var mat=StandardMaterial3D.new()

func setup(wet):
	mesh=geo
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.17 if wet else .86
	if wet:
		var stream=ShaderMaterial.new()
		stream.shader=preload("res://runtime/current.gdshader")
		material_override=stream
		cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		material_override=mat

func triangle(a,b,c,col):
	var normal=(b-a).cross(c-a)
	if normal.length_squared()<.000000000001:return
	geo.surface_set_normal(normal.normalized())
	geo.surface_set_color(col)
	geo.surface_add_vertex(a)
	geo.surface_add_vertex(b)
	geo.surface_add_vertex(c)

func tube(points,width,depth,col,twist=0.):
	var prev=[]
	var side=Vector3.RIGHT
	for i in points.size():
		var p=points[i]
		var axis=points[mini(i+1,points.size()-1)]-points[maxi(0,i-1)]
		if axis.length_squared()<.00001:continue
		axis=axis.normalized()
		var up=axis.cross(side)
		if up.length_squared()<.001:up=axis.cross(Vector3.UP)
		up=up.normalized()
		side=up.cross(axis).normalized()
		var ring=[]
		for j in 8:
			var a=j*TAU/8.+twist*i
			ring.append(p+side*width*cos(a)+up*depth*sin(a))
		if not prev.is_empty():
			for j in 8:
				var k=(j+1)%8
				triangle(prev[j],prev[k],ring[k],col)
				triangle(prev[j],ring[k],ring[j],col)
		prev=ring

func leaves(points):
	for j in range(1,points.size(),2):
		var p=points[j]
		var a=j*2.4
		var d=Vector3(cos(a),.3*sin(j*2.),sin(a))
		var tip=p+d*(.24+.07*sin(a))
		var mid=p.lerp(tip,.51)+Vector3.UP*.046
		var side=d.cross(Vector3.UP)*.119
		var color=Color("76ae40").lerp(Color("326230"),.5+.45*sin(j*1.7))
		for s in [-1.,1.]:
			var edge=mid+side*s-Vector3.UP*.037
			triangle(p,mid,edge,color)
			triangle(mid,tip,edge,color.lightened(.12))

func stem(tree):
	var points=PackedVector3Array()
	for j in 20:
		var angle=j*.29
		var q=Vector3(cos(angle)*.376,.16+j*.119,sin(angle)*.376)
		points.append(tree.global_transform*q)
	tube(points,.043,.042,Color("546b2b"))
	leaves(points)
	return points[-1]

func resting(tree):
	geo.clear_surfaces()
	geo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var top=stem(tree)
	var hanging=PackedVector3Array()
	for j in 13:
		hanging.append(top+Vector3(.14*sin(.4*j),-.14*j,.09*sin(j*.5)))
	tube(hanging,.026,.025,Color("536b2d"))
	leaves(hanging)
	geo.surface_end()

func grow(tree,path,t,tight):
	geo.clear_surfaces()
	geo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var top=stem(tree)
	for i in 2:
		var pts=PackedVector3Array([top])
		for j in path.size():
			var a=j*.8+t*2.+i*PI
			pts.append(path[j]+Vector3(0,cos(a),sin(a))*.084)
		var radius=.46 if tight else .87
		for j in 27:
			var u=j/26.
			var a=u*TAU*1.28+i*PI+t*.66+.23*sin(9.*u+2.*i)
			pts.append(path[-1]+Vector3(radius*cos(a)*(.93+.18*cos(a*3.)),u*1.77-.65+.095*sin(4.*a),radius*sin(a))*smoothstep(0.,.18,u))
		tube(pts,.104,.091,Color("698132") if i else Color("3b5a24"))
		leaves(pts)
		leaves(pts.slice(3))
	geo.surface_end()

func link_rings(a,b,closed=true):
	if a.is_empty():return
	for j in range(a.size() if closed else a.size()-1):
		var k=(j+1)%a.size()
		for v in [a[j],a[k],b[k],a[j],b[k],b[j]]:
			geo.surface_set_normal(v[1])
			geo.surface_set_color(Color(v[2],.85,1.))
			geo.surface_add_vertex(v[0])

func glob(p,r,t,steps,foam=0.):
	var prev=[]
	for i in range(steps+1):
		var b=PI*(i/float(steps)-.5)
		var row=[]
		for j in steps*2:
			var a=PI*j/steps
			var n=Vector3(cos(a)*cos(b),sin(b),sin(a)*cos(b))
			var bump=1.+.029*sin(n.x*6.+t*4.)*cos(n.z*8.+n.y*6.-t*3.)
			row.append([p+n*r*bump,n,foam])
		link_rings(prev,row)
		prev=row

func flow(points,t,shape,amount,frozen):
	material_override.set_shader_parameter("frozen",float(frozen))
	material_override.set_shader_parameter("clock",t)
	geo.clear_surfaces()
	if points.size()<2:return
	geo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	var side=(points[-1]-points[points.size()/2]).cross(Vector3.UP).normalized()
	if side.length_squared()<.1:side=Vector3.RIGHT
	var last=side
	var end=points[-1]
	for i in points.size():
		var u=i/float(points.size()-1)
		var axis=(points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]).normalized()
		if axis.length_squared()<.5:axis=Vector3.FORWARD
		var up=axis.cross(last).normalized()
		if up.length_squared()<.1:up=Vector3.UP
		last=up.cross(axis).normalized()
		var curtain=smoothstep(.52,.97,u) if shape==1 else 0.
		var r=(.11+amount*.15)*(.96+.11*sin(21.*u-t*7.))
		var row=[]
		for j in 24:
			var a=j*TAU/24.
			var normal=(last*cos(a)+up*sin(a)).normalized()
			var p=points[i]+normal*r*(1.+.11*sin(a*3.+u*19.-t*8.))
			p+=last*curtain*1.48*cos(a)+Vector3.UP*curtain*(.94-.74*cos(a)*cos(a)+.1*sin(9.*cos(a)+t*4.))
			row.append([p,normal,.028+.37*pow(maxf(0.,sin(4.*a-u*5.+.55*sin(9.*u-t*4.)+t*1.9)),10.)*smoothstep(.05,.62,u)])
		link_rings(prev,row)
		prev=row
	if shape==2:glob(end,Vector3.ONE*amount*.98,t,24)
	elif shape==0:glob(end,Vector3(.31,.28,.31),t,7)
	for j in 31:
		var q=fposmod(t*.91+j*.618,1.)
		var a=j*2.4+t*1.2
		var off=Vector3(cos(a),sin(a),cos(2.*a))
		var p=points[mini(int(q*points.size()),points.size()-1)]+off*(.38+.1*sin(t*6.+a))
		if j%2==0:
			p=end+off*(.34+.6*q)+Vector3.UP*(q-1.65*q*q)
			if shape==2:p=end+off.normalized()*(1.+.42*q)
			if shape==1:p+=side*sin(a)*1.2
		glob(p,Vector3(.041,.073,.041)*(.45+.75*sin(PI*q)),t,5,.42)
	geo.surface_end()


func tide(t):
	material_override.set_shader_parameter("clock",t*1.25)
	geo.clear_surfaces()
	if t<=0. or t>=.839:return
	geo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 2:
		var u=clampf((t-.12*k)/(.76-.04*k),0.,1.)
		if u<=0. or u>=1.:continue
		var r=.14+(4.86-.52*k)*(1.-pow(1.-u,2.))
		var fade=sin(PI*u)
		var prev=[]
		for i in 113:
			var a=TAU*i/112.
			var dir=Vector3(cos(a),0,sin(a))
			var crest=.57+.10*sin(4.*a+t*5.)+.115*cos(7.*a-t*7.)+.045*sin(a*13.+t*9.)
			var lip=pow(maxf(0.,sin(a*13.-u*8.)),6.)
			var row=[]
			for j in 12:
				var v=j/11.
				var ridge=sin(PI*v)
				var h=ridge*ridge*(.58+.76*v)
				var p=dir*(r+((v-.73)*1.87+.23*h+.31*crest+.065*sin(9.*a))*fade)
				p.y=.018+h*fade*crest*(.95-.38*k+.16*lip)
				var slope=sin(TAU*v)*PI*(.58+.76*v)+ridge*ridge*.76
				var normal=(Vector3.UP*(1.87+.23*slope)-dir*slope*crest*(.95-.38*k)).normalized()
				row.append([p,normal,.035+.49*pow(h,4.)*(.57+.42*sin(a*27.))])
			link_rings(prev,row,false)
			prev=row
			if i%4==1:
				var drop=dir*(r+.61*fade)+Vector3.UP*(crest+.39+.27*sin(a*14.+t*8.))*fade
				glob(drop,Vector3(.036,.055,.036)*fade,t,5,.48)
	geo.surface_end()

