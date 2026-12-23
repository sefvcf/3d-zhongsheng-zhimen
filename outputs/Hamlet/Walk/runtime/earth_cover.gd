extends RefCounted
var body
var life=0.
func clear():
	if is_instance_valid(body):
		body.collision_layer=0
		body.queue_free()
	body=null
	life=0.

func tick(g,dt):
	if body==null:return
	life-=dt
	if life<=0 or g.hp<=0:
		g.spark(body.position,Color("cfa56b"))
		clear()
	elif life<1.5:body.get_child(1).position.y=-.05*abs(sin(life*10.))

func blocks(a,b,r):
	if body==null:return false
	var p=Vector2(body.position.x,body.position.z)
	var x=Vector2(a.x,a.z)
	var y=Vector2(b.x,b.z)
	if absf(a.y-body.position.y)>3.:return false
	var d=x.distance_to(p)
	if d<1.+r and y.distance_to(p)>d:return false
	return (Geometry2D.get_closest_point_to_segment(p,x,y) if x!=y else x).distance_to(p)<1.+r

func plant(g,c):
	if g.vitals.spirit<8.:
		g.inform("筑障需要 8 灵力")
		return
	var p=c.center
	var floor_y=g.prairie.surface(p.x,-p.z)
	p.y=floor_y+1.1
	var flat=Vector2(p.x,p.z)
	var bad=flat.distance_to(Vector2(g.player.position.x,g.player.position.z))<2.45 or not g.clear_line(c.origin,p)
	for e in g.pack:
		if e.hp>0 and flat.distance_to(Vector2(e.node.position.x,e.node.position.z))<(3.1 if e.boss else 2.2):bad=true
	for s in g.swords.slice(0,g.blade_count):
		if s.obj.position.distance_to(p)<2.7:bad=true
	for i in 8:
		var edge=flat+Vector2.from_angle(i*PI/4.)*1.25
		if absf(g.prairie.surface(edge.x,-edge.y)-floor_y)>.29:bad=true
	var water=c.nature.surface_at(g.prairie,p)
	if is_finite(water) and water>floor_y:bad=true
	var q=PhysicsShapeQueryParameters3D.new()
	var zone=CylinderShape3D.new()
	zone.radius=2.15
	zone.height=3.
	q.shape=zone
	q.collision_mask=1
	q.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.75)
	var space=g.get_world_3d().direct_space_state
	if bad or not space.intersect_shape(q,1).is_empty() or c.rock_clip(g,c.center,p).distance_to(p)>.03:
		g.inform("落点受阻，请移到空旷平地")
		return
	clear()
	body=StaticBody3D.new()
	g.add_child(body)
	body.position=p
	var hit=CollisionShape3D.new()
	var hull=CylinderShape3D.new()
	hull.radius=1.
	hull.height=2.6
	hit.shape=hull
	body.add_child(hit)
	var model=c.visual
	c.visual=null
	model.reparent(body)
	model.transform=Transform3D.IDENTITY
	var bounds=AABB()
	for part in model.find_children("*","MeshInstance3D",true,false):
		var box=(body.global_transform.affine_inverse()*part.global_transform)*part.get_aabb()
		bounds=bounds.merge(box) if bounds.has_volume() else box
	if bounds.has_volume():
		model.scale=Vector3(2.45,2.78,2.45)/bounds.size
		model.position=-bounds.get_center()*model.scale
	life=9.
	g.vitals.spirit-=8.
	c.stop(g)
	g.spark(p,Color("cfa56b"))
	var plume=preload("res://runtime/bloom.gd").new()
	plume.quake_length=1.75
	plume.spawn(g,"earth",p-Vector3.UP*1.1,.81)
	g.inform("岩障已立 · 9 秒")

