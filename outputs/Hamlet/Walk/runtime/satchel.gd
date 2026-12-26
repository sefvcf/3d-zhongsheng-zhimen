extends CanvasLayer
const Trail=preload("res://runtime/depth/trail.gd")
var page=-1
const Market=preload("res://runtime/market.gd")
const Data=preload("res://ui/lingli_data.gd")
const SITES=[
	[-3,16,"herb"],[4,21,"ore"],[-285,907,"herb"],[264,1130,"ore"],[-92,1430,"herb"],
	[-330,645,"herb"],[-334,1282,"ore"],[314,817,"herb"],[-1120,1236,"ore"],[42,2010,"ore"],
	[-409,360,"herb"],[409,360,"ore"]]
const GOLD=Color("f5d794")
const MINT=Color("99decb")
var host
var items
var nodes=[]
var message=""
var panel
var rows=[]
var prompt
var shops=[]
var area=""
var shop=""
var selected=-1
var shop_view=preload("res://runtime/shop_view.gd").new()
var bag_col
var bag_style
var blank=StyleBoxEmpty.new()
var previous_mouse=Input.MOUSE_MODE_CAPTURED
func set_open(opened):
	if not opened:page=-1
	panel.visible=opened
	if opened:
		previous_mouse=Input.mouse_mode
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode=previous_mouse
	message=""
	refresh()


static func fresh():
	return {"ore":0,"herb":0,"coin":0,"armor":false,"worn":false,"until":{}}

static func valid(b):
	if not b is Dictionary or not b.get("until") is Dictionary:return false
	for key in ["ore","herb","coin"]:
		var n=b.get(key)
		if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or n<0 or n>99999 or int(n)!=n:return false
	for key in ["armor","worn"]:
		if not b.get(key) is bool:return false
	for key in b.until:
		if not key.is_valid_int() or int(key)<0 or int(key)>=SITES.size():return false
		var n=b.until[key]
		if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or n<0 or n>1e11:return false
	return (b.armor or not b.worn) and (not b.has("trail") or Trail.valid(b.trail)) and Market.valid(b.get("markets",{}))

func setup(g):
	host=g
	items=g.vitals.bag
	Trail.init(items)
	layer=25
	var center=CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel=PanelContainer.new()
	center.add_child(panel)
	panel.add_theme_stylebox_override("panel",Data.make_panel_box(Color("#102b2bfa"),Color("#c4ae7b"),1,18,6,Color("#08141040"),32,23))
	var col=VBoxContainer.new()
	bag_col=col
	bag_style=panel.get_theme_stylebox("panel")
	panel.add_child(col)
	panel.add_child(shop_view)
	shop_view.setup(self)
	shop_view.hide()
	col.add_theme_constant_override("separation",13)
	for i in 9:
		if i in [1,4,7]:col.add_child(HSeparator.new())
		var line=Label.new()
		line.custom_minimum_size.x=465
		Data.style_label(line,25 if i==0 else (14 if i>=7 else 17),GOLD if i in [0,4,7] else (MINT if i in [1,8] else Data.PAPER),500)
		col.add_child(line)
		rows.append(line)
	panel.hide()
	prompt=Label.new()
	add_child(prompt)
	Data.style_label(prompt,16,Data.PAPER,500)
	prompt.add_theme_stylebox_override("normal",Data.make_panel_box(Color("#102b2bdc"),GOLD,1,10,0))
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.grow_horizontal=Control.GROW_DIRECTION_BOTH
	prompt.grow_vertical=Control.GROW_DIRECTION_BEGIN
	prompt.position.y-=100
	prompt.hide()
	if not g.vitals.field:
		counter(Vector3(0,0,4.5),"听溪客栈")
		refresh()
		return
	for entry in [[0,3,"青松城南铺"],[1,32,"赤沙城南铺"]]:
		var city=g.districts[entry[0]]
		var plot=city.plots[entry[1]]
		counter(city.position+Vector3(plot[0],0,-plot[1])+Basis(Vector3.UP,plot[2]).z*(plot[3]+1.1),entry[2])
	for s in SITES:
		var obj=Node3D.new()
		host.add_child(obj)
		obj.position=Vector3(s[0],host.prairie.surface(s[0],s[1]),-s[1])
		nodes.append(obj)
		var herb=s[2]=="herb"
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color("b3dc69") if herb else Color("5c888e")
		mat.metallic=.08 if herb else .76
		mat.roughness=.42
		for j in 9:
			var leaf=MeshInstance3D.new()
			obj.add_child(leaf)
			leaf.mesh=SphereMesh.new() if herb else PrismMesh.new()
			leaf.scale=Vector3(.15,.37,.055) if herb else Vector3(.18,.36,.24)
			leaf.rotation=Vector3(.5+.1*(j%4),j*2.4,0)
			leaf.position=leaf.basis.y*(.27 if herb else .18)+Vector3.UP*.18
			leaf.material_override=mat
		var glint=Sprite3D.new()
		glint.texture=Data.get_tex("res://ui/assets/dark/"+("wood" if herb else "metal")+".png")
		glint.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		glint.pixel_size=.42/maxi(1,glint.texture.get_width())
		glint.position.y=1.18
		var badge=Label3D.new()
		badge.text="●"
		badge.font_size=162
		badge.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		badge.modulate=GOLD
		badge.position.y=1.18
		obj.add_child(badge)
		obj.add_child(glint)
		glint.render_priority=3
	refresh()

func counter(at,title):
	var sign=Label3D.new()
	sign.position=at+Vector3.UP*2.25
	sign.text=title+"    ·    I"
	sign.font=Data.get_font(600)
	sign.font_size=34
	sign.outline_size=12
	sign.modulate=GOLD
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	host.add_child(sign)
	shops.append([at,title,sign])

func in_reach(at,radius):
	var body=host.vitals.body
	if body.position.distance_to(at)>radius:return false
	var ray=PhysicsRayQueryParameters3D.create(body.position+Vector3.UP*1.32,at+Vector3.UP*.86,1,[body.get_rid()])
	return body.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func refresh():
	var p=host.vitals.body.position
	var now=Time.get_unix_time_from_system()
	var d=3.1
	selected=-1
	for i in nodes.size():
		var gap=p.distance_to(nodes[i].position)
		nodes[i].visible=gap<55 and now>=items.until.get(str(i),0)
		if nodes[i].visible and gap<d and in_reach(nodes[i].position,d):
			d=gap
			selected=i
	shop=""
	area="野外" if host.vitals.field else "听溪村落"
	for entry in shops:
		var gap=p.distance_to(entry[0])
		entry[2].visible=3.6<=gap and gap<36 and not panel.visible
		if gap<100:area=entry[1]
		if gap<3.6 and in_reach(entry[0],3.6):shop=entry[1]
	prompt.visible=not panel.visible and not host.lingli_ui.is_modal_open() and not (host.touring if host.vitals.field else host.vista) and (selected>=0 or shop!="")
	if prompt.visible:
		prompt.text=("F   采集"+("草药" if SITES[selected][2]=="herb" else "矿石") if selected>=0 else shop+"   ·   市集")+"     I   行囊"
	if panel.visible:draw_rows()

func draw_rows():
	if page>=0:
		bag_col.show()
		shop_view.hide()
		panel.add_theme_stylebox_override("panel",bag_style)
		draw_trail()
		return
	var town=shop!=""
	if bag_col.visible==town:
		bag_col.visible=not town
		panel.add_theme_stylebox_override("panel",blank if town else bag_style)
	shop_view.refresh(shop)
	if town:return
	rows[0].text="行囊    /    "+(shop if town else (area.trim_suffix("南铺") if host.vitals.field else "听溪村落"))
	rows[1].text="草药   %d          矿石   %d          铜钱   %d"%[items.herb,items.ore,items.coin]
	rows[2].text="1     敷药                   消耗 1 草药，恢复 20 气血"
	rows[3].text="2     青铜护腕            "+("已佩戴  ·  减伤 20%    卸下" if items.worn else ("已持有    佩戴" if items.armor else "未持有"))
	rows[4].text="采集与交易"
	rows[5].text="靠近草药或矿石，按 F 采集。"
	rows[6].text="前往两城南铺或听溪客栈门前，按 I 交易。"
	rows[7].text=message if message else "气血  %d / 100"%host.vitals.health_now()
	rows[8].text="J  工坊与商路                              I  /  Esc    收起行囊"

func handle(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_J:
			page=(page+1)%3
			if not panel.visible:set_open(true)
			message=""
			refresh()
			return true
		if page>=0 and panel.visible and e.keycode>=KEY_1 and e.keycode<=KEY_8:
			refresh()
			if host.vitals.health_now()>0 and not (host.vitals.field and host.hurt>0):
				message=Trail.action(host,shop,page,e.keycode-KEY_1,int(Time.get_unix_time_from_system()))
				host.vitals.publish()
				if not host.vitals.checkpoint():message="保存失败，请检查磁盘"
			return true
	if panel.visible and shop_view.visible and (e is InputEventMouseMotion or e is InputEventMouseButton):
		var picked=shop_view.pointer(e)
		if picked==0:set_open(false)
		elif picked>0:
			message=act(picked)
			draw_rows()
		return true
	if not (e is InputEventKey and e.pressed and not e.echo):return panel.visible
	if e.keycode==KEY_I or (panel.visible and e.keycode==KEY_ESCAPE):
		set_open(not panel.visible)
		return true
	if panel.visible:
		if e.keycode>=KEY_1 and e.keycode<=KEY_6:
			message=act(e.keycode-KEY_0)
			draw_rows()
		return true
	if e.keycode==KEY_F and host.vitals.field:
		host.inform(act(0))
		return true
	return false

func act(k):
	refresh()
	if (host.vitals.field and host.hurt>0) or host.vitals.health_now()<=0:return "受击中，暂时无法操作"
	if k==0:
		if selected<0:return "附近没有可采集的物资"
		var key=SITES[selected][2]
		if items[key]>99997:return "行囊已满"
		items[key]+=2
		var t=Trail.init(items)
		if selected>=2:Trail.add(t,selected%3,1)
		items.until[str(selected)]=int(Time.get_unix_time_from_system())+180
		message=("草药" if key=="herb" else "矿石")+"  +2"+("   "+Trail.GOODS[selected%3]+" +1" if selected>=2 else "")
	elif k==1:
		if host.vitals.health_now()>=100 or items.herb<1:return "气血已满或没有草药"
		items.herb-=1
		if host.vitals.field:host.hp=mini(100,host.hp+20)
		else:host.wild.hp=mini(100,host.wild.hp+20)
		message="已敷药    气血 %d / 100"%host.vitals.health_now()
	elif k==2:
		if not items.armor:return "请先在市集购入护腕"
		items.worn=not items.worn
		message="已佩戴青铜护腕" if items.worn else "已卸下护腕"
	elif shop=="":return "请靠近商铺门前再交易"
	elif k in [3,4,5,6]:
		var row=Market.stock(items,shop,int(Time.get_unix_time_from_system()))
		var previous_coin=items.coin
		message=Market.trade(items,row,k)
		if items.coin==previous_coin:return message
	else:return "无效操作"
	host.vitals.publish()
	host.vitals.checkpoint()
	refresh()
	return message


func draw_trail():
	var t=Trail.init(items)
	var now=int(Time.get_unix_time_from_system())
	rows[0].text=["行装工坊","三地商路","行旅身份"][page]+"    ·    "+Trail.ROLES[int(t.role)]+"    %d 文"%items.coin
	for j in range(1,9):rows[j].text=""
	if page==0:
		for i in 6:
			rows[i+1].text="%d   %s   %-12s   "%[i+1,Trail.GEAR[i],Trail.EFFECT[i]]+ (("已装备 · 卸下" if i in t.wear else "可装备") if i in t.owned else Trail.recipe(i))
		rows[7].text="7 凝露散 "+Trail.recipe(6)+"    8 回气丹 "+Trail.recipe(7)
	elif page==1:
		for i in 3:
			var town=Trail.TOWNS[i]
			var a=Trail.stock(t,town,now)
			var line=("◆ " if town==shop else "    ")+town+"   "
			for j in 3:line+=Trail.GOODS[j]+("买" if i==j else "卖")+str(Trail.price(t,town,j,a))+"   "
			rows[i+1].text=line
		rows[4].text="门前按 1 松脂  /  2 赤铜  /  3 溪绢     每次一件"
		rows[5].text="本地特产可买，其余可卖。每四分钟调货一次。"
		rows[6].text="草药 %d   矿石 %d   松脂 %d   赤铜 %d   溪绢 %d"%[items.herb,items.ore,t.goods[0],t.goods[1],t.goods[2]]
		rows[7].text="霜牙 %d    月髓 %d    ·    采集远郊物资或狩猎狼群"%[t.goods[3],t.goods[4]]
	else:
		for i in 4:
			rows[i+1].text="%d   %s     %s    %s"%[i+1,Trail.ROLES[i],["自由行旅","狩猎 · 攻击 +10%","卖货 · 异地售价 +1","制作 · 药效 +20"][i],"可选" if t.xp[i]>=Trail.NEED[i] else "%d / %d"%[t.xp[i],Trail.NEED[i]]]
		rows[5].text="5   凝露散 ×%d  回灵45      6   回气丹 ×%d  回体45"%[t.goods[5],t.goods[6]]
		rows[6].text="在城镇商铺或听溪客栈门前更换身份"
		rows[7].text="狩猎 %d    异地售货 %d    制作 %d"%[t.xp[1],t.xp[2],t.xp[3]]
	rows[8].text=message+"    J 下一页   ·   数字键操作   ·   Esc 收起"

