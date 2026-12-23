extends RefCounted
const Data=preload("res://ui/lingli_data.gd")
const BASE=Vector2(-2500,-1702)
const CELL=Vector2(500,625)
const POINT=Vector2(6,12)
const WEST=Vector2(-6,12)
var center_point=POINT
const RADIUS=2.7
const HOLD=240
const Anchors=preload("res://runtime/anchors.gd")
static var borders=preload("res://runtime/borders.res").get_data()
var plots=[]
var owner=0
var claimant=0
var progress=0
var contested=false
var revisions=0

static func reserved(p):
	for site in Data.SITES:
		if site.kind in ["city","meadow"] and p.distance_to(Vector2(site.x,site.d))<=165:return true
	for f in Data.FIELDS:
		if ((p-Vector2(f[0],f[1]))/Vector2(f[2]+16,f[3]+16)).length_squared()<=1:return true
	return absf(p.x-42)<180 and absf(p.y-2010)<134

func _init(point=POINT):
	center_point=point
	for i in 80:
		var kind=(i*37+13)%80
		var scale=1.0 if kind<48 else (1.2 if kind<68 else (1.36 if kind<76 else 1.43))
		var pair=Anchors.POINTS[i]
		var center=Vector2(pair[0],pair[1])
		plots.append([center,Vector2(166,204)*scale,kind])

func region(p):
	if not p.is_finite() or not Rect2(BASE,Vector2(5000,5000)).has_point(p) or reserved(p):return 0
	var grid=(p-BASE)/6.25
	return borders[mini(799,int(grid.y))*800+mini(799,int(grid.x))]

func update(net):
	var sides={}
	if owner:
		var exists=false
		for a in net.avatar.values():
			if a.team==owner:
				exists=true
				break
		if not exists:
			owner=0
			revisions+=1
	for id in net.positions:
		var a=net.avatar[id]
		if a.offline or a.down or net.frame_id-net.last_seen[id]>15:continue
		if net.positions[id].distance_squared_to(center_point)>RADIUS*RADIUS:continue
		sides[a.team if a.team else -a.uid]=true
	contested=sides.size()>1
	var single=sides.keys()[0] if sides.size()==1 else 0
	if single==owner or single==0 or single<0:
		claimant=0
		progress=0
		return
	if claimant!=single:
		claimant=single
		progress=0
	progress+=1
	if progress>=HOLD:
		owner=single
		claimant=0
		progress=0
		revisions+=1

func packet():
	return PackedInt32Array([owner,claimant,progress,int(contested),revisions])

func unpack(row):
	owner=row[0]
	claimant=row[1]
	progress=row[2]
	contested=bool(row[3])
	revisions=row[4]

