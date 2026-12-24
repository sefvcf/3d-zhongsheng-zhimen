extends RefCounted
const West=preload("res://west.gd")
const Strand=preload("res://runtime/strand.gd")
var water=Vector3.INF
var tree:Node3D
var rest:Transform3D
var vine
var vines={}
var liquid
var stored=0.
var shape=0
var returning=Vector3.ZERO
var last=Vector3.INF
var halo=Vector2i(9999,9999)
var ice=[]
var ice_mat
var ice_delay=0.
var probe=0.
var engaged=false
var path=PackedVector3Array()
var progress=0.
var tangent=Vector3.ZERO
var forms=["束流","水幕","水球"]

func surface_at(p,q):
	var x=q.x
	var d=-q.z
	if absf(x)>2500 or d< -1702 or d>3298:return INF
	var h=p.surface(x,d)
	if h<-.14:
		if absf(x+285.)<109 and absf(d-1041.)<45 and p.bed(x,d)<-1.:return -.075
		if absf(x+92.)<32 and absf(d-1506.)<22 and p.pool_depth(x,d)>.42:return -.075
	if h<2.86:
		if x<=-850. and x>=-1714. and absf(d-West.river(-x))<West.width(-x):return 3.
		if d< -238. or x>820. or (x< -1714. and absf(d-1039.)<278.):
			var k=clampi(roundi((d+1722.)/6.),0,840)*841+clampi(roundi((x+2520.)/6.),0,840)
			if p.atlas[4*k+3]<0.:return 3.
	return INF

func find_water(g,c):
	var best=INF
	var found=Vector3.INF
	for r in range(1,13):
		if float(r)>best+2.:break
		for j in 20:
			var dir=c.forward.rotated(Vector3.UP,j*TAU/20.)
			var q=c.origin+dir*r
			q.y=surface_at(g.prairie,q)
			if not q.is_finite() or absf(q.y-c.origin.y)>5.:continue
			var score=q.distance_to(c.origin)+3.*(1.-dir.dot(c.forward))+.95*maxf(0.,2.8-r)
			if score>=best or not g.clear_line(c.origin,q+Vector3.UP*.13):continue
			found=q
			best=score
	return found

func nearby(g):
	var p=g.prairie
	var here=g.player.position
	if here.distance_squared_to(last)<9. and halo==p.halo_cell:return
	halo=p.halo_cell
	last=here
	for obj in vines.keys():
		if not is_instance_valid(obj) or (obj!=tree and obj.global_position.distance_to(here)>21.):
			vines[obj].queue_free()
			vines.erase(obj)
	var cell=Vector2i(floori(here.x/24.),floori(here.z/24.))
	for x in range(cell.x-1,cell.x+2):
		for z in range(cell.y-1,cell.y+2):
			for obj in p.root_grid.get(Vector2i(x,z),[]):
				attach(p,obj,here)
	for obj in p.live_trees:attach(p,obj,here)

func attach(p,obj,here):
	if not is_instance_valid(obj) or vines.has(obj) or obj.global_position.distance_to(here)>16.:return
	var stem=Strand.new()
	p.add_child(stem)
	stem.name="LivingVine"
	stem.setup(false)
	stem.resting(obj)
	vines[obj]=stem

func choose_tree(g,c,skip=null):
	var score=INF
	for obj in vines:
		if obj==skip or not is_instance_valid(obj) or not obj.is_visible_in_tree():continue
		var delta=obj.global_position-c.origin
		delta.y=0
		var dist=delta.length()
		if dist>13. or dist<.35:continue
		var cost=dist*.46+5.*(1.-c.forward.dot(delta.normalized()))
		var contact=obj.global_position+Vector3.UP*2.-delta.normalized()*maxf(.8,obj.scale.x*.66)
		if cost>=score or not g.clear_line(c.origin,contact):continue
		tree=obj
		score=cost
	if tree:
		rest=tree.transform
		vine=vines[tree]

func ripple(g,pos,strength):
	var p=g.prairie
	if pos.y>0. or p.rings.is_empty():return
	for i in range(6,0,-1):p.rings[i]=p.rings[i-1]
	p.rings[0]=Vector4(pos.x,pos.z,0.,strength)
	p.timer=1.8
	p.water.set_shader_parameter("rings",p.rings)

func start(g,c,skip=null):
	progress=0.
	probe=0.
	shape=0
	if c.id=="water":
		water=find_water(g,c)
		if water.is_finite():
			liquid=Strand.new()
			g.add_child(liquid)
			liquid.setup(true)
			g.inform("引水 · 中键变形 · 左键凝冰 · 滚轮调距")
	else:
		choose_tree(g,c,skip)
		if not tree and skip:choose_tree(g,c)
		if tree:g.inform("借木 · 移动引藤 · 左键牵引 · 中键换树")
	engaged=tree!=null or water.is_finite()

func finish(g):
	if is_instance_valid(tree):
		tree.transform=rest
		vine.resting(tree)
	if is_instance_valid(liquid):
		ripple(g,water,1.)
		if water.y<0.:returning=Vector3(water.x,water.z,.103*stored)
		liquid.queue_free()
	tree=null
	vine=null
	liquid=null
	water=Vector3.INF
	stored=0.
	shape=0
	progress=0.
	path.clear()
	engaged=false

func cycle(g,c):
	if c.id=="water" and engaged:
		shape=(shape+1)%3
		g.inform("引水 · "+forms[shape]+" · 左键凝冰")
	elif c.id=="wood":
		c.caught={}
		var old=tree
		finish(g)
		start(g,c,old)
	elif c.id=="water":start(g,c)

func maintain(g,dt):
	nearby(g)
	if returning.z>0.:
		returning.z=move_toward(returning.z,0.,dt*.32)
		g.prairie.water.set_shader_parameter("intake",returning)
	ice_delay-=dt
	for j in range(ice.size()-1,-1,-1):
		var slab=ice[j]
		slab.life-=dt
		if slab.life<=0:
			slab.body.queue_free()
			ice.remove_at(j)
		elif slab.life<1.:slab.body.position.y=slab.y-.22*(1.-slab.life)

func clear_ice():
	for slab in ice:slab.body.queue_free()
	ice.clear()

func freeze(g,q):
	if ice_delay>0:return
	var y=surface_at(g.prairie,q)
	if not is_finite(y) or absf(q.y-y)>2.2:return
	q.y=y+.025
	for slab in ice:
		if slab.body.position.distance_to(q)<1.2:
			slab.life=7.
			slab.body.position.y=slab.y
			return
	if ice.size()>=14:return
	if not g.clear_line(g.player.position+Vector3.UP,q+Vector3.UP*.14):return
	ice_delay=.14
	var body=StaticBody3D.new()
	g.add_child(body)
	body.position=q
	body.name="RiverIce"
	var collision=CollisionShape3D.new()
	var cylinder=CylinderShape3D.new()
	cylinder.radius=1.26
	cylinder.height=.19
	collision.shape=cylinder
	body.add_child(collision)
	var block=MeshInstance3D.new()
	var form=CylinderMesh.new()
	form.radial_segments=10
	form.top_radius=1.28
	form.bottom_radius=1.39
	form.height=.2
	block.mesh=form
	if not ice_mat:
		ice_mat=StandardMaterial3D.new()
		ice_mat.albedo_color=Color(.39,.82,.96,.82)
		ice_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		ice_mat.roughness=.19
		ice_mat.rim_enabled=true
		ice_mat.rim=.72
		ice_mat.normal_enabled=true
		ice_mat.normal_texture=preload("res://west_rock_normal.png")
		ice_mat.normal_scale=.21
	block.material_override=ice_mat
	body.add_child(block)
	ice.append({"body":body,"life":7.,"y":q.y})

func flow(g,c,dt):
	progress=minf(1.,progress+dt*2.7)
	path.clear()
	if c.id=="wood" and not is_instance_valid(tree):
		c.stop(g)
		return
	if tree:
		if c.origin.distance_to(tree.global_position)>18. or not tree.is_visible_in_tree():
			c.stop(g)
			return
		var toward_tree=tree.global_position-c.origin
		toward_tree.y=0.
		var contact=tree.global_position+Vector3.UP*2.-toward_tree.normalized()*maxf(.8,tree.scale.x*.66)
		if not g.clear_line(c.origin,contact):
			c.stop(g)
			return
		var root=rest.origin
		var dir=c.center-root
		dir.y=0
		var pull=minf(.165,dir.length()*.019)*progress
		if dir.length()>.1:tree.basis=rest.basis.rotated(Vector3.UP.cross(dir.normalized()),pull)
		var joint=tree.global_transform*Vector3(0,2.35,0)
		var lead=joint+dir.normalized()*maxf(.78,tree.scale.x*.66)
		path.append(lead)
		var dest=lead.lerp(c.center,progress)
		for i in range(1,13):
			var u=i/12.
			var pt=lead.lerp(dest,u)
			pt.y=maxf(g.prairie.surface(pt.x,-pt.z)+.24,pt.y-.78*sin(PI*u))
			var clipped=c.clip(g,path[-1],pt)
			path.append(clipped)
			if clipped.distance_to(pt)>.03:break
		vine.grow(tree,path,c.elapsed,c.focus)
		return
	probe-=dt
	if c.origin.distance_to(water)>16. or not g.clear_line(c.origin,water+Vector3.UP*.13):
		c.stop(g)
		return
	if probe<=0.:
		ripple(g,water,.9)
		probe=.32
	stored=minf(1.,stored+dt*2.)
	if water.y<0.:
		g.prairie.water.set_shader_parameter("intake",Vector3(water.x,water.z,stored*.103))
	var elbow=c.origin+c.forward.cross(Vector3.UP)*.61
	var tip=c.center
	var obstructed=false
	for i in 25:
		var u=i/24.*progress
		var part=minf(1.,u*2.)
		var pt=water.lerp(elbow,part)
		pt.y+=sin(PI*part)*.62
		pt.y-=pow(1.-part,5.)*stored*.11 if water.y<0. else 0.
		if u>.5:
			var v=u*2.-1.
			pt=elbow.lerp(tip,v)
			pt.y+=sin(PI*v)*(.36+.18*sin(c.elapsed*4.+v*7.))
		if i>0:
			var clipped=c.clip(g,path[-1],pt)
			if clipped.distance_to(pt)>.03:
				obstructed=true
				path.append(clipped)
				break
		path.append(pt)
	liquid.flow(path,c.elapsed,shape,stored,c.focus)
	if c.focus and progress>=1. and not obstructed and path.size()==25:freeze(g,path[-1])

func closest(pos):
	tangent=Vector3.ZERO
	var near=Vector3.INF
	if path.size()<2:return near
	if water.is_finite() and shape==2:return path[-1]
	for j in range(1,path.size()):
		var a=path[j-1]
		var b=path[j]
		if a.distance_squared_to(b)<.00001:continue
		var pt=Geometry3D.get_closest_point_to_segment(pos,a,b)
		if pt.distance_squared_to(pos)<near.distance_squared_to(pos):
			near=pt
			tangent=Vector3(b.x-a.x,0.,b.z-a.z).normalized()
	return near
