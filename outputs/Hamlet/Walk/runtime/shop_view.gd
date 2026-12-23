extends Control
const D=preload("res://ui/lingli_data.gd")
const Market=preload("res://runtime/market.gd")
const INK=Color("26463b")
const PAPER=Color("f7f2de")
const GOLD=Color("eaca88")
const MUTED=Color("687664")
const PINE=Color("284e44")
var bag
var signature=[]
var row={}
var price={}
var left=0
var hover=-1
var region=0
var boxes={1:Rect2(28,367,140,40),2:Rect2(180,367,140,40),3:Rect2(666,147,115,40),4:Rect2(666,229,115,40),5:Rect2(535,311,117,40),6:Rect2(535,147,117,40),0:Rect2(764,15,40,40)}

func setup(owner_bag):
	bag=owner_bag
	custom_minimum_size=Vector2(824,478)
	mouse_filter=MOUSE_FILTER_IGNORE

func refresh(town):
	visible=town!=""
	if not visible:return
	region=["青松城南铺","赤沙城南铺","听溪客栈"].find(town)
	var now=int(Time.get_unix_time_from_system())
	row=Market.stock(bag.items,town,now)
	price=Market.prices(row)
	left=maxi(0,row.stamp+Market.TOWNS[town][3]-now)
	var i=bag.items
	var state=[town,left,i.coin,i.herb,i.ore,i.armor,i.worn,row.herb,row.ore,row.bracer,bag.message,bag.host.vitals.health_now()]
	if state!=signature:
		signature=state
		queue_redraw()

func pointer(event):
	var local=get_global_transform_with_canvas().affine_inverse()*event.position
	var pick=-1
	for k in boxes:
		if boxes[k].has_point(local):pick=k
	if hover!=pick:
		hover=pick
		queue_redraw()
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:return pick
	return -1

func rect(x,y,w,h,c,r=8):
	var box=StyleBoxFlat.new()
	box.bg_color=c
	box.set_corner_radius_all(r)
	draw_style_box(box,Rect2(x,y,w,h))

func txt(x,y,value,px=16,c=INK,weight=500):
	draw_string(D.get_font(weight),Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func item(x,y,k):
	draw_set_transform(Vector2(x,y))
	draw_circle(Vector2.ZERO,26,[Color("d6e4c4"),Color("d4dfdf"),Color("efdfbc")][k])
	if k==0:
		draw_line(Vector2(-9,16),Vector2(9,-15),INK,2,true)
		for j in 5:
			var p=Vector2(-8,12)+Vector2(3,-5)*j
			var d=Vector2(15 if j%2 else -11,-7)
			draw_colored_polygon([p,p+d*.55+Vector2(0,-6),p+d,p+d*.55+Vector2(0,4)],Color("458055") if j%2 else Color("72964e"))
	elif k==1:
		for j in 3:
			var p=Vector2(-12+10*j,12)
			var peak=p+Vector2(j*4-2,-29 if j==1 else -19)
			draw_colored_polygon([p+Vector2(-6,0),peak,p],Color("517681"))
			draw_colored_polygon([peak,p,p+Vector2(8,-2),peak+Vector2(5,4)],Color("84a8ac"))
	else:
		draw_colored_polygon([Vector2(-16,-12),Vector2(16,-12),Vector2(12,12),Vector2(-12,12)],Color("825d36"))
		for yy in [-12,0,12]:draw_arc(Vector2(0,yy),14,.28,PI-.28,18,GOLD,3,true)
		draw_colored_polygon([Vector2(0,-8),Vector2(6,0),Vector2(0,8),Vector2(-6,0)],Color("76bba5"))
	draw_set_transform(Vector2.ZERO)

func action(k,label,enabled=true):
	var b=boxes[k]
	var buy=k in [5,6]
	var col=Color("c6c8b7") if not enabled else (PINE if buy else Color("e2e6ce"))
	if hover==k and enabled:col=Color("42745c") if buy else GOLD
	rect(b.position.x,b.position.y,b.size.x,b.size.y,col,7)
	var ink=PAPER if buy and enabled else INK
	rect(b.position.x+7,b.position.y+9,21,22,Color(1,1,1,.34),4)
	txt(b.position.x+13,b.position.y+25,str(k),13,ink,600)
	txt(b.position.x+35,b.position.y+26,label,15,ink,600)

func _draw():
	if row.is_empty():return
	var i=bag.items
	var main=[PINE,Color("81472f"),Color("35576a")][region]
	rect(0,0,824,478,PAPER,15)
	rect(0,0,824,80,main,15)
	draw_rect(Rect2(0,62,824,18),main)
	for j in 3:
		var ridge=PackedVector2Array([Vector2(204,80)])
		for x in range(204,615,3):
			var height=sin((x-204)*PI/411.)*(27+8*j+10*sin(x*.037+j)+6*cos(x*.077+j))
			ridge.append(Vector2(x,80-height))
		ridge.append(Vector2(615,80))
		draw_colored_polygon(ridge,Color(1.,.94,.71,.09))
	txt(27,37,bag.shop,25,PAPER,700)
	txt(29,62,["松林药材充足  ·  收购矿石","赤沙矿藏丰富  ·  收购草药","溪畔歇脚  ·  补给行装"][region],14,GOLD)
	txt(623,45,"铜钱   "+str(int(i.coin)),18,GOLD,600)
	txt(777,43,"×",26,PAPER)
	rect(16,96,316,325,Color("ebe9d2"),12)
	txt(31,125,"我的行囊",19,INK,700)
	txt(219,125,"气血  %d"%bag.host.vitals.health_now(),14,MUTED)
	txt(369,122,"店中货物",19,INK,700)
	txt(641,122,"调货  %02d 分 %02d 秒"%[int(left/60.),left%60],14,MUTED)
	for j in 3:
		var y=166+j*82
		item(60,161+j*65,j)
		txt(101,168+j*65,["草药","矿石","青铜护腕"][j],17,INK,600)
		txt(232,168+j*65,["× "+str(int(i.herb)),"× "+str(int(i.ore)),"佩戴中" if i.worn else ("已拥有" if i.armor else "未拥有")][j],16,MUTED)
		rect(355,y-30,448,66,Color("fffbee"),9)
		txt(371,y-4,["草药","矿石","青铜护腕"][j],17,INK,600)
		var stock=[row.herb,row.ore,row.bracer][j]
		txt(371,y+20,"余 %d  ·  "%stock+["恢复 20 气血","仅收购","减伤 20%"][j],14,MUTED)
	txt(31,345,"随身使用",14,MUTED)
	action(1,"敷药  +20",i.herb>0 and bag.host.vitals.health_now()<100)
	action(2,"卸下护腕" if i.worn else "佩戴护腕",i.armor)
	action(6,"买 %d 文"%price[6] if row.herb else "已售罄",row.herb>0 and i.coin>=price[6])
	action(5,"已拥有" if i.armor else ("买 %d 文"%price[5] if row.bracer else "已售罄"),not i.armor and row.bracer>0 and i.coin>=price[5])
	action(3,"卖 %d 文"%price[3] if row.herb<14 else "暂停收购",i.herb>0 and row.herb<14)
	action(4,"卖 %d 文"%price[4] if row.ore<14 else "暂停收购",i.ore>0 and row.ore<14)
	txt(369,402,"每次交易 1 件   ·   价格随本店库存变化",15,MUTED)
	draw_line(Vector2(22,430),Vector2(802,430),Color("c8c9ae"))
	txt(29,459,bag.message if bag.message else "点击按钮或按数字键交易",16,INK,600)
	txt(673,459,"I  /  Esc   离开",15,MUTED)

