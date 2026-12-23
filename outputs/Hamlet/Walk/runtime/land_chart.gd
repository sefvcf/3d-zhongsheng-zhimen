extends Control
const Data=preload("res://ui/lingli_data.gd")
const Rules=preload("res://runtime/territory.gd")
const PAPER=Color("#f9f3de")
const GOLD=Color("#ffda8e")
const MINT=Color("#8fe5c4")
var net
var mask:ImageTexture
var labels=[]
var side=0.
var origin=Vector2.ZERO

func _ready():
	mouse_filter=MOUSE_FILTER_IGNORE
	var rules=Rules.new()
	var img=Image.create(400,400,false,Image.FORMAT_RGBA8)
	var sums=[]
	var counts=[]
	for i in 81:
		sums.append(Vector2.ZERO)
		counts.append(0)
	for y in 400:
		for x in 400:
			var p=Vector2(x+.5,y+.5)/400.
			var idx=rules.region(Rules.BASE+Vector2(p.x,1.-p.y)*5000.)
			if idx:
				sums[idx]+=p
				counts[idx]+=1
				img.set_pixel(x,y,Color("#fdc66dbd") if idx in [25,26] else Color("#489580a0"))
			else:img.set_pixel(x,y,Color("#081d24a6"))
	for i in range(1,81):
		var uv=sums[i]/maxi(1,counts[i])
		if rules.region(Rules.BASE+Vector2(uv.x,1.-uv.y)*5000.)!=i:
			var anchor=(rules.plots[i-1][0]-Rules.BASE)/5000.
			uv=Vector2(anchor.x,1.-anchor.y)
		labels.append(uv)
	var edge=Color("#edd7a888")
	for y in 400:
		for x in 400:
			var k=(799-2*y)*800+2*x+1
			var id=Rules.borders[k]
			if id and ((x and Rules.borders[k-2]!=id) or (y and Rules.borders[k+1600]!=id)):
				img.set_pixel(x,y,Color("#62402df5") if id in [25,26] else edge)
	mask=ImageTexture.create_from_image(img)

func line(at,txt,fs=16,tint=PAPER):
	draw_string(Data.get_font(550),at,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,tint)

func _draw():
	if not net:return
	side=minf(size.y-64,size.x-370)
	origin=(size-Vector2(side+310,side))*.5
	draw_rect(Rect2(Vector2.ZERO,size),Color("#081c20f2"))
	var rect=Rect2(origin,Vector2.ONE*side)
	draw_texture_rect(Data.get_tex("res://ui/assets/world_map.jpg"),rect,false)
	draw_texture_rect(mask,rect,false)
	draw_rect(rect,GOLD,false,1.)
	for i in 80:
		var p=origin+labels[i]*side
		draw_circle(p,11,Color("#112924df"))
		line(p+Vector2(-7,4),"%02d"%(i+1),12,GOLD if i in [24,25] else PAPER)
	var right=origin+Vector2(side+32,34)
	line(right,"青岚溪谷   /   领地",23,GOLD)
	line(right+Vector2(0,36),"北向上    ·    25 km²    ·    80 区",15)
	line(right+Vector2(0,81),"金色   开放争夺     青色   规划中",15,MINT)
	line(right+Vector2(0,109),"深色   公共区域与保留地",15)
	for i in 2:
		var zone=[net.west,net.land][i]
		var y=right+Vector2(0,163+i*85)
		line(y,["25    风禾原西坪","26    风禾原东坪"][i],18,GOLD)
		var status="中立" if not zone.owner else "队伍 %d 持有"%zone.owner
		if zone.contested:status+="   ·   争夺中"
		elif zone.claimant:status+="   ·   T%d 占领 %d%%"%[zone.claimant,100*zone.progress/zone.HOLD]
		line(y+Vector2(0,29),status,15)
	line(right+Vector2(0,344),"T  互相组队    U  离队",15,MINT)
	line(right+Vector2(0,375),"独占圈内 4 秒即可占领。",15)
	line(right+Vector2(0,402),"其他队伍或散人进入将中断占领。",15)
	line(right+Vector2(0,445),"M  /  Esc    返回战场",15,GOLD)


