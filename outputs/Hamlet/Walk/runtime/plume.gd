extends MeshInstance3D
var geo=ImmediateMesh.new()
var mat=ShaderMaterial.new()
var lamp
var axis=Vector3.RIGHT
var up=Vector3.UP
func setup(soil=false):
	mesh=geo
	mat.shader=preload("res://runtime/plume.gdshader")
	mat.set_shader_parameter("dust",soil)
	material_override=mat
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not soil:
		lamp=OmniLight3D.new()
		add_child(lamp)
		lamp.light_color=Color("ff8028")
		lamp.omni_range=4.
		lamp.light_energy=1.75
func begin(t):
	mat.set_shader_parameter("clock",t)
	var cam=get_viewport().get_camera_3d()
	if cam:
		axis=global_basis.inverse()*cam.global_basis.x
		up=global_basis.inverse()*cam.global_basis.y
	geo.clear_surfaces()
	geo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
func puff(p,w,h,seed,alpha,lean=Vector3.ZERO,hot=0.):
	var u=axis*w
	var v=up*h+lean
	geo.surface_set_color(Color(fposmod(seed*.618,1.),hot,0.,clampf(alpha,0.,1.)))
	for k in [0,1,2,0,2,3]:
		geo.surface_set_uv(Vector2(1 if k==1 or k==2 else 0,1 if k>=2 else 0))
		geo.surface_add_vertex(p+u*(1 if k==1 or k==2 else -1)+v*(1 if k>=2 else -1))
func jet(c):
	var t=c.elapsed
	begin(t)
	var paths=c.flame.paths
	var wide=paths.size()>5
	var side=c.forward.cross(Vector3.UP)
	var start=c.origin+side*.21+c.forward*.31+Vector3.UP*.12
	var mid=paths[paths.size()>>1]
	lamp.position=start.lerp(mid,.59)
	lamp.light_energy=2.4+.36*sin(t*33.)
	var count=92 if wide else 46
	for k in count:
		var u=fposmod(k*.618+t*(1.24 if c.focus else .87)+.038*sin(k*13.),1.)
		var lane=(k*k*7+k*3+int(37.*absf(sin(k*14.))))%paths.size()
		var endpoint=paths[lane]
		var dir=endpoint-start
		var dist=dir.length()
		var f=sin(u*PI)
		var span=(.24+.18*f+.22*u)*(.69 if c.focus else 1.)*minf(1.,dist*.57)
		var p=start.lerp(endpoint,u)+Vector3.UP*(.32*u+.18*f*sin(k*4.+t*4.))
		var rise=(1.17+.53*sin(k*8.1+t*3.))*span
		puff(p,span*1.15,rise,k,smoothstep(0.,.12,u)*(1.-smoothstep(.82,1.,u)),dir.normalized()*span*(1.48 if c.focus else 1.04),1.-u)
	for k in 26:
		var u=fposmod(k*.723+t*.94,1.)
		var p=start.lerp(paths[k%paths.size()],u)+Vector3.UP*u*(.6+.92*abs(sin(k)))
		puff(p,.031,.073,k,sin(PI*u),c.forward*.044,1.)
	geo.surface_end()
