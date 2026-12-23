extends Node3D
const AreaRules=preload("res://runtime/territory.gd")
var west=false
var label=Label3D.new()
var paint=StandardMaterial3D.new()

func _ready():
	position=Vector3(AreaRules.WEST.x if west else AreaRules.POINT.x,.055,-AreaRules.POINT.y)
	var outline=MeshInstance3D.new()
	var ring=TorusMesh.new()
	ring.inner_radius=AreaRules.RADIUS-.045
	ring.outer_radius=AreaRules.RADIUS+.045
	outline.mesh=ring
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	outline.material_override=paint
	add_child(outline)
	label.position.y=2.7
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.font=preload("res://ui/lingli_data.gd").get_font(550)
	label.font_size=38
	label.outline_size=10
	add_child(label)
	refresh(AreaRules.new())

func refresh(zone):
	var color=Color("e9d59d")
	var summary=("西坪 25   ·   " if west else "东坪 26   ·   ")+("中立" if not zone.owner else "队伍 %d"%zone.owner)
	if zone.contested:
		color=Color("ff916a")
		summary+="   争夺中"
	elif zone.claimant:
		color=Color("8ae6e0")
		summary+="   T%d  %d%%"%[zone.claimant,100*zone.progress/zone.HOLD]
	elif zone.owner:color=Color("aaf591")
	if label.text!=summary:
		paint.albedo_color=color
		label.modulate=color
		label.text=summary

