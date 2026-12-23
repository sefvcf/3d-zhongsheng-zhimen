extends MultiMeshInstance3D
var exposure=0.
var wetness=0.
var sheltered=false
var wait=0.
var previous=Vector3.INF
var shader=ShaderMaterial.new()

static func strength(hour,p):
	var coast=1.-smoothstep(520.,1360.,p.x)
	var local=fposmod(hour+p.x*.0011+p.z*.0006,24.)
	var front=smoothstep(10.8,11.65,local)*(1.-smoothstep(12.4,13.3,local))
	var dusk=smoothstep(16.,17.1,local)*(1.-smoothstep(17.5,18.8,local))
	return clampf((front+.66*dusk)*coast,0.,1.)

static func under_roof(body,at):
	var start=at+Vector3.UP*1.28
	var ray=PhysicsRayQueryParameters3D.create(start,start+Vector3.UP*16.,1,[body.get_rid()])
	return not body.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func _ready():
	hide()
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb=AABB(Vector3(-12,-5,-12),Vector3(24,18,24))
	shader.shader=Shader.new()
	shader.shader.code="""
shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float amount;
varying float fade;
void vertex(){
 vec3 seed=INSTANCE_CUSTOM.xyz;
 vec3 base=MODEL_MATRIX[3].xyz;
 float velocity=13.+5.*seed.x;
 vec3 world=seed*vec3(22.,12.,22.)+vec3(1.65,-velocity,.48)*TIME;
 vec3 offset=mod(world-base+vec3(11.,3.,11.),vec3(22.,12.,22.))-vec3(11.,3.,11.);
 vec3 line=vec3(.11,-1.,.035)*VERTEX.y*(.17+.22*seed.z);
 VERTEX=offset+line+INV_VIEW_MATRIX[0].xyz*VERTEX.x*.016;
 fade=(1.-smoothstep(6.,11.,length(offset.xz)))*smoothstep(-.3,.3,offset.y)*smoothstep(.65,2.,distance(base+offset,CAMERA_POSITION_WORLD));
}
void fragment(){
 ALBEDO=vec3(.73,.88,1.);
 ALPHA=amount*fade*.56*sin(UV.y*3.14159);
}
"""
	material_override=shader
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=QuadMesh.new()
	batch.instance_count=3300
	var rng=RandomNumberGenerator.new()
	rng.seed=3911
	for i in batch.instance_count:
		batch.set_instance_transform(i,Transform3D.IDENTITY)
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf()))
	multimesh=batch

func follow(body,rain,dt,inside=false):
	position=body.position
	wait-=dt
	if inside:
		sheltered=true
		wait=0.
	elif rain>.001 and (wait<=0 or previous.distance_squared_to(position)>1.):
		sheltered=under_roof(body,position)
		previous=position
		wait=.12
	elif rain<=.001:sheltered=false
	exposure=0. if sheltered else rain
	wetness=move_toward(wetness,exposure,dt*(.55 if exposure>wetness else .048))
	visible=exposure>.001
	if visible:shader.set_shader_parameter("amount",exposure)

