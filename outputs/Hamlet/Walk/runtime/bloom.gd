extends Node3D
var age=0.
var life=1.
var kind=""
var quake_sector=false
var quake_length=4.
var geo=ImmediateMesh.new()
var tone=Color(2.1,1.5,.36)
var shell
var tide
var rupture
var flame
var mat=StandardMaterial3D.new()

func spawn(parent,id,at,duration):
	parent.add_child(self)
	position=at
	kind=id
	life=duration
	if kind=="earth":
		rupture=preload("res://runtime/rupture.gd").new()
		add_child(rupture)
		rupture.setup(quake_length,not quake_sector)
		return
	if kind=="fire":
		flame=preload("res://runtime/plume.gd").new()
		add_child(flame)
		flame.setup()
	if kind=="guard":
		shell=MeshInstance3D.new()
		var sphere=SphereMesh.new()
		sphere.radius=1.28
		sphere.height=2.56
		shell.mesh=sphere
		var skin=ShaderMaterial.new()
		skin.shader=preload("res://runtime/jade_shell.gdshader")
		shell.material_override=skin
		shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shell.position=Vector3.UP*1.11
		add_child(shell)
	if kind=="water":
		tide=preload("res://runtime/strand.gd").new()
		add_child(tide)
		tide.setup(true)
	var view=MeshInstance3D.new()
	add_child(view)
	view.mesh=geo
	view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	view.material_override=mat
	if kind!="fire":_process(0.)

func radial(a,r,y):
	return Vector3(cos(a)*r,y,sin(a)*r)

func quad(a,b,c,d,col):
	geo.surface_set_color(col)
	for v in [a,b,c,a,c,d]:geo.surface_add_vertex(v)

func _process(dt):
	age+=dt
	if age>=life:
		queue_free()
		return
	var t=age/life
	var alpha=1.-smoothstep(.65,1.,t)
	var grow=smoothstep(0.,.17,t)
	geo.clear_surfaces()
	if kind=="water":
		if t<=0.:return
		tide.tide(t)
		if t>=.71:return
	if kind=="earth":
		rupture.roll(age,t)
		return
	if kind=="fire":
		flame.begin(age)
		for i in 32:
			var u=fposmod(i*.618+t*.95,1.)
			var p=radial(i*2.4,(.38+.98*u)*grow,(.38+u*2.6)*grow)
			var r=(.32+.72*sin(u*PI))*grow
			flame.puff(p,r,r*1.52,i,alpha*(1.-smoothstep(.68,1.,u)),radial(i*2.4,.28,0),1.-t)
		flame.lamp.position=Vector3.UP
		flame.lamp.light_energy=6.*alpha
		flame.geo.surface_end()
		if t>=.72:return
		geo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		sparks(t,true)
		geo.surface_end()
		return
	geo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	match kind:

		"water":
			sparks(t,false)
		"guard":
			shell.scale=Vector3.ONE*(.45+.55*grow)
			shell.material_override.set_shader_parameter("power",alpha)
			var owner_node=get_parent().get_parent()
			if owner_node.get("hurt")!=null:shell.material_override.set_shader_parameter("pulse",maxf(0.,owner_node.hurt*2.5))
			var scale_in=.42+.58*smoothstep(0.,.19,age)
			for i in 3:
				var axis=Basis(Vector3.UP,age*.83+i*TAU/3.)*Basis(Vector3.RIGHT,.82)
				var last
				var width
				for j in 73:
					var a=j*TAU/72.+age*1.2
					var p=axis*radial(a,1.34*scale_in,0.)+Vector3.UP*1.12
					var w=axis*radial(a,.048+.13*pow(absf(cos(4.*a-age*4.)),18.),0.)
					if j:
						ribbon(last,p,width*2.,w*2.,Color(1.65,.68,.05,alpha*.43))
						ribbon(last,p,width*.45,w*.45,Color(2.,1.75,.79,alpha))
					last=p
					width=w
		_:aura(t,alpha)
	geo.surface_end()

# Feather both sides of a continuous strip with interpolated vertex opacity.
func ribbon(a,b,w,v,col):
	var edge=Color(col,0.)
	for sign_side in [-1.,1.]:
		var c=a+w*sign_side
		var d=b+v*sign_side
		geo.surface_set_color(col)
		geo.surface_add_vertex(a)
		geo.surface_add_vertex(b)
		geo.surface_set_color(edge)
		geo.surface_add_vertex(c)
		geo.surface_add_vertex(c)
		geo.surface_add_vertex(d)
		geo.surface_set_color(col)
		geo.surface_add_vertex(b)

func sparks(t,hot):
	for i in 48:
		var u=(t-.19*(i%9)/9.)/(.53+.26*absf(sin(i)))
		if u<=0. or u>=1.:continue
		var a=i*2.39996+(.53*u if hot else 0.)
		var h=1.7+.92*sin(i*17.)
		var p=radial(a,(.32+u)*(1.35+.67*cos(i)) if hot else .3+4.55*u,.15+(h*1.85*u if hot else h*4.*u*(1.-u)))
		var dir=Vector3.UP if hot else radial(a,1.,h*(1.-2.*u)).normalized()
		var w=radial(a+1.57,.043*sin(PI*u),0.)
		ribbon(p-dir*.14,p,w,w*.12,Color(2.6,1.23,.1,sin(PI*u)) if hot else Color(.71,1.68,2.,sin(PI*u)))



func aura(t,alpha):
	var col={"spirit":Color(.35,1.65,.63),"life":Color(.39,1.88,.98),"mind":Color(1.58,.4,1.49),"space":Color(.28,1.19,2.7),"creation":Color(2.6,1.3,.12),"impact":tone,"dash":Color(.42,1.72,1.99),"metal":Color(1.8,1.36,.44)}.get(kind,tone)
	var pop=sin(PI*sqrt(t))
	if kind=="impact":
		for j in 23:
			var a=j*2.4
			var axis=Vector3(cos(a),sin(a),sin(a*3.)).normalized()
			var p=axis*(.2+.84*sqrt(t))*(1.+.37*cos(j*5.))
			var w=axis.cross(Vector3(.3,.89,.1))*.042*(1.-t)
			ribbon(p-axis*(.54-.43*t),p,w*2.,w*.05,Color(col,alpha))
		for j in 3:
			var d=radial(j*1.04,.87,.52).normalized()
			var w=d.cross(Vector3.UP)*.18*(1.-t)
			ribbon(-d*pop,d*pop,w,w,Color(2.7,2.3,1.5,(1.-t)*.95))
		return
	if kind=="wood":
		for i in 6:
			var last=radial(i*2.4,1.13,0.)
			for j in range(1,23):
				var u=j/22.*smoothstep(0.,.27,age)
				var a=i*2.4+u*5.6+.11*sin(t*8.)
				var p=radial(a,(1.21-.56*u)+.12*cos(a*3.),u*(2.14+.32*sin(i)))
				var w=radial(a+1.57,.13*(1.-u*.77),.045)
				quad(last-w,last+w,p+w,p-w,Color(.054,.17,.019,alpha))
				ribbon(last,p,w*.7,w*.6,Color(.4,.86,.073,alpha))
				if j%3==1:
					var tip=p+radial(a,.41,.29+.14*sin(a))
					quad(p,p.lerp(tip,.46)+w,tip,p.lerp(tip,.46)-w,Color(.18+.08*sin(i),.54,.045,alpha))
				last=p
		return
	if kind=="mind":
		var center=Vector3.UP*2.51
		for i in 2:
			var last
			for j in 65:
				var a=TAU*j/64.
				var n=Vector3(cos(a),sin(a),0.)
				var p=center+n*pop*(.16 if i==0 else .39)
				if i==1:p=center+Vector3(cos(a)*.86,sin(a)*.36*abs(sin(a)),0)*pop
				if j:ribbon(last,p,n*.047,n*.047,Color(col,alpha))
				last=p
		for j in 14:
			var n=Vector3(cos(TAU*j/14.),sin(TAU*j/14.),0.)
			var p=center+n*.63*pop
			var w=n.cross(Vector3.BACK)*.023
			quad(p-w,p+n*.095,p+w,p-n*.044,Color(1.48,.82,1.67,alpha))
		return
	if kind=="life":
		for j in 19:
			var a=j*2.4+t*2.
			var mid=radial(a,.76+.19*cos(j),.12+fposmod(t+j*.618,1.)*2.31)
			var axis=radial(a+.75,.13,.1*sin(j))
			var w=Vector3.UP*.054
			quad(mid-axis,mid+w,mid+axis,mid-w,Color(.52,1.69,.22,pop))
	for j in 4:
		var last
		for k in 49:
			var u=k/48.
			var a=u*TAU+age*(2.+j*.38)+j*1.57
			var p=radial(a,(.42+.82*pop)*(.72+j*.09),.08+.16*j)
			match kind:
				"life":p=radial(a,.64+.26*sin(u*PI),u*1.98+t*.36)
				"space":p=Vector3(cos(a)*.98,sin(a)*1.37,0.)*pop*(.85+j*.08)+Vector3.UP*1.28
				"creation":p=radial(a,.84+.14*cos(6.*a),.26+j*.36+t*.91)
				"spirit":p=radial(a,(1.-t)*1.22+.17,.15+u*.64+t)
				"dash":p=radial(a,1.31*sqrt(t),.16+.12*j)
				"metal":p=radial(a,1.25,.16+u*1.65)
			if k:
				var w=Vector3.UP*.066*pop if not kind in ["space","mind"] else Vector3(cos(a),sin(a),0)*.064
				ribbon(last,p,w,w,Color(col,alpha*(.36+.58*pow(abs(sin(2.*a-t*7.)),3.))))
			last=p
	for i in 28:
		var a=i*2.4
		var p=radial(a,(.32+.72*pop)*(.82+.36*cos(i)),.04+t*(1.65+.83*sin(i)))
		var w=radial(a+1.57,.046*pop,0.)
		var h=Vector3.UP*(.13*pop)
		quad(p-h,p+w,p+h,p-w,Color(col,alpha))

