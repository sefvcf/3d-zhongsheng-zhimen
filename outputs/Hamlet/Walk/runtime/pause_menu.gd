extends CanvasLayer
const D=preload("res://ui/lingli_data.gd")
const FILE="user://qinglan_options.cfg"
const DEFAULTS={"volume":100,"sense":100,"invert":false,"shake":true,"full":false,"sync":true,"cap":0,"quality":2,"resolution":0}
const INK=Color("203e37")
const JADE=Color("29564c")
const GOLD=Color("edce8b")
const MILK=Color("f6f3e4")
const DIM=Color("607468")
const LINE=Color("cdd4be")
const CAPS=[0,30,60,90,120,144,165,240]
const RESOLUTIONS=[0,50,67,75,85,100]
const PRESET_RESOLUTION=[75,85,100]
var applied_quality=-1
var prefs=DEFAULTS.duplicate()
var g
var field=false
var online=false
var opened=false
var page=0
var section=0
var dev=false
var metrics=false
var clean=false
var slow=false
var marker=null
var veil=ColorRect.new()
var card=Control.new()
var sheet=Control.new()
var monitor=Label.new()
var notice=Label.new()
var feedback
var ttl=0.
var refresh=0.
var was_visible=true
var base_visible=true
var previous_mouse
var old_pause
var last_usec=0
var frames=[]
var keys=[]
var save_problem=false
var write_delay=0.
var default_scale=1.
var dev_tab=0
var dev_place=0
var dev_spawn_kind=0
var dev_message=""

func setup(host,world,network=false):
 g=host
 field=world
 online=network
 layer=110
 process_mode=Node.PROCESS_MODE_ALWAYS
 g.add_child(self)
 default_scale=Engine.time_scale
 var cfg=ConfigFile.new()
 if cfg.load(FILE)==OK:
  for key in prefs:
   var val=cfg.get_value("play",key,prefs[key])
   if typeof(val)==typeof(prefs[key]):prefs[key]=val
 if prefs.quality<0 or prefs.quality>2:prefs.quality=DEFAULTS.quality
 prefs.sense=clampi(prefs.sense,25,250)
 prefs.volume=clampi(prefs.volume,0,100)
 if not prefs.cap in CAPS:prefs.cap=0
 if prefs.resolution not in RESOLUTIONS:prefs.resolution=0
 apply_settings()
 add_child(veil)
 veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 veil.color=Color("071c20af")
 veil.hide()
 veil.add_child(card)
 card.size=Vector2(960,560)
 card.add_child(sheet)
 sheet.size=card.size
 get_viewport().size_changed.connect(layout)
 for l in [monitor,notice]:
  add_child(l)
  D.style_label(l,15,MILK,550)
  l.add_theme_stylebox_override("normal",D.make_panel_box(Color("102c2ce8"),Color("b2ae78"),1,7,0,Color.TRANSPARENT,13,8))
  l.mouse_filter=Control.MOUSE_FILTER_IGNORE
  l.hide()
 layout()
 keys=[
 ["移动与战斗",["W A S D","移动"],["Ctrl / Shift","慢走 / 疾跑"],["空格","跳跃"],["Alt","闪避"],["左键连点","横斩、回斩、重劈"],["Q / E","轻按施术，长按控物"],["右键 / R","取消操控或收剑"],["Esc","关闭面板 / 打开菜单"]],
 ["五行操控",["鼠标 / 滚轮","改方向 / 调距离"],["金 · 左 / 右键","追击 / 格挡"],["1–5 / 0 / 中键","单剑 / 全选 / 轮换"],["F / G / R","悬停 / 绕行 / 收剑"],["木 · 左键 / 中键","牵引 / 换树"],["水 · 左键 / 中键","凝冰 / 束流、水幕、水球"],["火 · 左键 / 中键","聚火 / 束流、扇形"],["土 · 左键 / 中键","抛岩 / 筑障"]],
 ["界面与行囊",["Tab / U","图鉴 · 加入快捷收藏，栏 1 / 2 对应 Q / E"],["图鉴 1 / 2","五行 / 六系，方向键切换，R 共鸣"],["K / F2","修行 / 切换角色预设（野外）"],["M / F1","野外地图 / 操作提示"],["地图","滚轮缩放，左键拖动或选地标"],["I / F","背包与交易 / 野外采集"],["行囊 1 / 2","敷药 / 切换护腕"],["商铺 3–6","卖药、卖矿、买护腕、买药"]],
 ["城镇与原野",["V / E","村中全景 / 店前交互演示"],["N","推进时段"],["山门","走出前往原野，按住 Shift 去近郊"],["H / B","返回村庄 / 狼王区域"],["1 / 2","青松城 / 赤沙城"],["3 / 4 / 5","青芒甸 / 日照坪 / 回风泽"],["6 / 7 / 8","青樟林 / 鹿鸣坡 / 北松岭"],["数字键优先级","御剑、背包打开时优先用于当前操作"]]]
 if online:keys.insert(0,["联机预览",["W A S D","移动"],["空格 / Alt","跳跃 / 闪避"],["Q","长按控火"],["左键 / 中键","聚焦 / 切换形态"],["右键 / 滚轮","停止 / 调距离"],["Esc","本地菜单，世界继续运行"]])
 section=0 if field else 3

func layout():
 var size=get_viewport().get_visible_rect().size
 var f=minf(1.45,minf((size.x-36.)/960.,(size.y-36.)/560.))
 card.scale=Vector2.ONE*maxf(.2,f)
 card.position=(size-card.size*card.scale)*.5
 monitor.position=Vector2(18,size.y*.28)
 notice.position=Vector2(size.x*.5-150,size.y-84)

func apply_settings():
 var view=get_viewport()
 view.scaling_3d_scale=(prefs.resolution if prefs.resolution else PRESET_RESOLUTION[prefs.quality])*.01
 if applied_quality!=prefs.quality:
  applied_quality=prefs.quality
  view.mesh_lod_threshold=([5.,3.,1.] if field else [4.,2.,1.])[prefs.quality]
  view.msaa_3d=Viewport.MSAA_4X if prefs.quality==2 else Viewport.MSAA_DISABLED
  g.apply_quality(prefs.quality)
 AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.0001,prefs.volume*.01)))
 AudioServer.set_bus_mute(0,prefs.volume==0)
 Engine.max_fps=prefs.cap
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if prefs.sync else DisplayServer.VSYNC_DISABLED)
 var full=DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
 if full!=prefs.full:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if prefs.full else DisplayServer.WINDOW_MODE_WINDOWED)

func save():
 write_delay=0.
 var c=ConfigFile.new()
 for k in prefs:c.set_value("play",k,prefs[k])
 save_problem=c.save(FILE)!=OK
 if save_problem:toast("设置写入失败，本次仍生效")

func mouse(ev):
 var d=ev.relative*(prefs.sense*.01)
 if prefs.invert:d.y=-d.y
 return d

func _exit_tree():
 if write_delay>0:save()
 if opened:get_tree().paused=old_pause
 if slow:Engine.time_scale=default_scale

func toast(txt):
 notice.text=txt
 notice.reset_size()
 notice.show()
 ttl=2.6

func _process(_dt):
 var now=Time.get_ticks_usec()
 var dt=(now-last_usec)*.000001 if last_usec>0 else .016
 last_usec=now
 if write_delay>0:
  write_delay-=dt
  if write_delay<=0:save()
 if ttl>0:
  ttl-=dt
  if ttl<=0:notice.hide()
 if not metrics or opened:return
 frames.append(dt*1000)
 if frames.size()>120:frames.pop_front()
 refresh-=dt
 if refresh>0:return
 refresh=.25
 # Use the same post-resume frame window for FPS, average time and P95.
 var times=frames.duplicate()
 times.sort()
 var total_ms=0.
 for ms in times:total_ms+=ms
 var mean_ms=total_ms/times.size()
 var body=g.player if field else g.p
 var p=body.position
 var view=get_viewport()
 var main_primitives=view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
 monitor.text="%d FPS    %.1f ms    P95 %.1f ms\nXYZ   %.1f   %.1f   %.1f\n速度 %.1f m/s   %s   ×%.2f\n绘制调用 %d    总图元 %d\n主视图图元 %d    3D %d%%"%[
  roundi(1000./maxf(mean_ms,.001)),mean_ms,times[ceili(times.size()*.95)-1],
  p.x,p.y,p.z,body.velocity.length(),"地面" if body.is_on_floor() else "空中",Engine.time_scale,
  Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
  Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
  main_primitives,roundi(view.scaling_3d_scale*100)]

func _input(e):
 if opened and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE:
  get_viewport().set_input_as_handled()
  back()

func handle(e):
 if opened:
  if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE:
   back()
   get_viewport().set_input_as_handled()
  return true
 if not (e is InputEventKey and e.pressed and not e.echo):return false
 if clean and not field and e.keycode==KEY_V:toggle_clean()
 if g.lingli_ui.is_modal_open() or (g.satchel and g.satchel.panel.visible):return false
 if e.keycode==KEY_ESCAPE:
  open_menu()
 elif dev and e.keycode==KEY_F3:toggle_stats()
 elif dev and e.keycode==KEY_F6:capture()
 elif dev and e.keycode==KEY_F7 and not online:toggle_slow()
 elif dev and e.keycode==KEY_F8:toggle_clean()
 else:return false
 get_viewport().set_input_as_handled()
 return true

func open_menu():
 if opened:return
 opened=true
 old_pause=get_tree().paused
 previous_mouse=Input.mouse_mode
 if field:
  g.conduct.stop(g)
  g.weave.cancel(g)
  g.conduct.consumed_mouse=false
  g.fighter.cancel()
  if online:g.field_link.cancel_fire()
 g.jumping.pending=0.
 if not online:get_tree().paused=true
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 base_visible=g.ui.visible
 was_visible=g.lingli_ui.visible
 g.ui.hide()
 g.lingli_ui.hide()
 monitor.hide()
 veil.show()
 show_page(0)

func resume():
 if not opened:return
 if write_delay>0:save()
 opened=false
 veil.hide()
 g.ui.visible=base_visible and not clean
 g.lingli_ui.visible=was_visible and not clean
 monitor.visible=metrics
 get_tree().paused=old_pause
 Input.mouse_mode=previous_mouse
 frames.clear()
 refresh=0.

func back():
 if page==0:resume()
 else:show_page(0)

func toggle_stats():
 metrics=not metrics
 monitor.visible=metrics and not opened
 frames.clear()
 refresh=0.

func toggle_slow():
 slow=not slow
 Engine.time_scale=.35 if slow else default_scale
 if not opened:toast("动作慢放 ×0.35" if slow else "恢复正常速度")

func toggle_clean():
 clean=not clean
 var show_ui=not clean and (field or not g.vista)
 if not opened:
  g.ui.visible=show_ui
  g.lingli_ui.visible=show_ui
 else:
  base_visible=show_ui
  was_visible=show_ui

func capture():
 var path="user://captures"
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
 notice.hide()
 await RenderingServer.frame_post_draw
 var name=path+"/Qinglan_"+Time.get_datetime_string_from_system().replace(":","-")+"_"+str(Time.get_ticks_msec())+".png"
 var err=get_viewport().get_texture().get_image().save_png(name)
 toast("已保存截图 · 开发者模式中可打开目录" if err==OK else "截图保存失败")

func item(n,x,y,w,h):
 sheet.add_child(n)
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)
 return n

func box(x,y,w,h,color,r=0):
 var p=Panel.new()
 p.add_theme_stylebox_override("panel",D.make_panel_box(color,color,0,r,0,Color.TRANSPARENT,0,0))
 return item(p,x,y,w,h)

func text(txt,x,y,w,h,size=16,color=INK,weight=500):
 var l=Label.new()
 l.text=txt
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 D.style_label(l,size,color,weight)
 return item(l,x,y,w,h)

func btn(txt,x,y,w,h,cb,active=false):
 var b=Button.new()
 b.text=txt
 b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 D.style_button_font(b,16,600)
 D.apply_button_style(b,JADE if active else Color("ebeeda"),Color("38695d") if active else Color("d7e4cf"),Color("598477") if active else LINE,JADE if active else LINE,MILK if active else INK,7,0,1,9,4)
 b.pressed.connect(cb)
 return item(b,x,y,w,h)

func show_page(id):
 page=id
 for n in sheet.get_children():
  sheet.remove_child(n)
  n.queue_free()
 box(0,0,960,560,MILK,12)
 var art=preload("res://runtime/pause_art.gd").new()
 item(art,0,0,272,560)
 text("青 岚 溪 谷",30,31,230,48,30,MILK,700)
 text("本地菜单   /   在线中" if online else "游 戏 已 暂 停",33,84,220,24,14,GOLD,600)
 var names=["旅途","游戏设置","键位指南","开发者模式"]
 for k in 4:
  var b=btn("  %02d     %s"%[k+1,names[k]],26,148+k*56,220,44,func():show_page(k))
  b.alignment=HORIZONTAL_ALIGNMENT_LEFT
  D.apply_button_style(b,Color("f1daa4") if k==id else Color("133c38ba"),Color("e8cd93") if k==id else Color("376b5e"),JADE,Color("ffffff20"),INK if k==id else MILK,6,0,1,12,5)
 text("ESC    "+("继续游戏" if id==0 else "返回旅途"),32,502,212,32,15,MILK)
 text(["旅途小憩","游戏设置","键位指南","开发者模式","退出游戏"][id],310,28,480,47,28,INK,700)
 btn("继续游戏" if id==0 else "返回",796,33,124,38,back,true)
 box(310,92,610,1,LINE)
 feedback=text("",310,505,610,32,14,DIM)
 match id:
  0:home()
  1:settings()
  2:guide()
  3:developer()
  4:
   text("确定退出游戏？",310,143,560,45,23)
   var testing=_dev_testing()
   var exit_hint="联机预览将断开连接。" if online else ("将先结束离线测试、恢复正式角色，再保存并退出。" if testing else "角色数据会保存，位置取最近一次安全落脚点。")
   text(exit_hint,310,202,610,40,17,DIM)
   btn("取消",310,318,176,48,back)
   btn("断开并退出" if online else ("恢复并退出" if testing else "保存并退出"),508,318,202,48,func():
    if online:
     get_tree().quit()
     return
    if _dev_testing():
     _dev_end()
     if _dev_testing():
      feedback.text="无法安全结束测试，请先在开发者模式中关闭测试。"
      return
    if checkpoint():get_tree().quit()
   ,true)

func checkpoint():
 if _dev_testing():
  feedback.text="离线测试不会保存。请先关闭开发者模式，恢复正式角色。"
  return false
 if not g.vitals.enabled:return false
 g.vitals.sync(0.)
 var ok=g.vitals.checkpoint()
 feedback.text="已保存到本地  ·  "+Time.get_time_string_from_system() if ok else "保存失败，请检查磁盘空间"
 return ok

func home():
 var pos=g.player.position if field else g.p.position
 var region=D.region_name(pos.x,-pos.z) if field else "青岚溪谷"
 var minute=int(g.sky_clock.time*60.)
 box(310,119,610,146,Color("dfe8d7"),9)
 text("当前所在",335,135,200,26,14,DIM)
 text(region,334,164,378,52,29,JADE,700)
 text("野外同行" if online else ("原野探索" if field else "村庄漫游"),335,220,270,28,15,DIM)
 text("%02d:%02d"%[minute/60,minute%60],757,161,150,55,32,JADE,600)
 if not online:
  var v=g.vitals
  for k in 3:
   var x=310+k*207
   box(x,291,195,86,Color("edeedc"),8)
   text(["气血","体力","灵力"][k],x+18,302,104,26,15,DIM)
   text(str(roundi([v.health_now(),v.stamina,v.spirit][k])),x+18,328,145,38,23,INK,650)
  var testing=_dev_testing()
  var save_btn=btn("测试中 · 禁止保存" if testing else "保存进度",310,416,286,52,checkpoint,not testing)
  save_btn.disabled=testing
  feedback.text="测试状态与临时能力不会保存。关闭测试后恢复正式进度。" if testing else "每 30 秒自动保存，位置取最近的安全落脚点。"
 else:
  text("世界仍在运行，其他玩家和荒原狼可以继续行动。",310,300,610,50,18,DIM)
 btn("退出游戏",624,416,296,52,func():show_page(4))

func change(key,value):
 prefs[key]=value
 apply_settings()
 write_delay=.3

func settings():
 feedback.text="设置自动保存。3D 分辨率选「自动」时随画质调整，也可单独指定。"
 for i in 2:
  var key=["volume","sense"][i]
  var y=113+i*53
  text(["主音量","鼠标灵敏度"][i],310,y,150,36)
  var v=text(str(prefs[key])+"%",856,y,70,36)
  var slider=HSlider.new()
  slider.add_theme_stylebox_override("slider",D.make_panel_box(LINE,LINE,0,4,0,Color.TRANSPARENT,0,3))
  for style in ["grabber_area","grabber_area_highlight"]:
   slider.add_theme_stylebox_override(style,D.make_panel_box(JADE,JADE,0,4,0,Color.TRANSPARENT,0,3))
  slider.min_value=0 if i==0 else 25
  slider.max_value=100 if i==0 else 250
  slider.value=prefs[key]
  slider.value_changed.connect(func(n):change(key,int(n));v.text=str(int(n))+"%")
  item(slider,475,y+4,348,30)
 for i in 4:
  var key=["invert","shake","full","sync"][i]
  var y=220+i*47
  text(["反转镜头纵轴","受击与剑击镜头震动","全屏模式","垂直同步"][i],310,y,410,36)
  var b=btn("开启" if prefs[key] else "关闭",792,y,128,36,func():change(key,not prefs[key]);show_page(1),prefs[key])
  if key=="shake" and not field:b.tooltip_text="影响野外第三人称镜头"
 text("3D 分辨率",310,411,100,38)
 var resolution=video_option("resolution",RESOLUTIONS,417)
 resolution.tooltip_text="只影响 3D 画面，数值越高清晰度越高。选择自动可跟随画质切换。"
 text("帧率上限",635,411,105,38)
 video_option("cap",CAPS,741)
 text("画质",310,471,75,37)
 for i in 3:
  btn(["流畅","均衡","原画"][i],400+i*113,471,105,37,func():change("quality",i);show_page(1),prefs.quality==i)
 btn("恢复默认",790,471,130,37,func():prefs=DEFAULTS.duplicate();apply_settings();save();show_page(1))

func video_option(key,values,x):
 var opt=OptionButton.new()
 D.apply_button_style(opt,JADE,Color("38695d"),INK,JADE,MILK,7,0,1,12,4)
 D.style_button_font(opt,16,500)
 for n in values:
  if key=="cap":opt.add_item("不限" if n==0 else str(n)+" FPS")
  else:opt.add_item("自动 ("+str(PRESET_RESOLUTION[prefs.quality])+"%)" if n==0 else str(n)+"%")
 opt.select(values.find(prefs[key]))
 opt.item_selected.connect(func(i):change(key,values[i]))
 return item(opt,x,411,179,38)

func guide():
 var w=610./keys.size()
 for k in keys.size():
  btn(keys[k][0],310+w*k,112,w-6,36,func():section=k;show_page(2),k==section)
 for i in range(1,keys[section].size()):
  var row=keys[section][i]
  var y=164+(i-1)*42
  box(310,y,165,34,Color("e1e8d8"),6)
  text(row[0],322,y,153,34,15,JADE,650)
  text(row[1],494,y,432,34,16)
 feedback.text="按住 Q / E 时，鼠标和数字键优先操控当前能力。" if keys[section][0]=="五行操控" else "按场景查看键位。野外战斗操作仅在相应模式生效。"

func developer():
 if online:
  _developer_online()
  return
 var testing=_dev_testing()
 dev=testing
 text("单机离线测试",310,113,300,39,20,INK,650)
 var enabled_btn=btn("结束测试并恢复" if testing else "进入离线测试",724,114,196,38,_dev_toggle,testing)
 _dev_id(enabled_btn,"enable")
 if not testing:
  box(310,170,610,252,Color("dfe8d7"),9)
  text("离线测试专用 · 不影响正式角色",334,185,560,40,22,JADE,700)
  text("角色：无敌、无限灵力、无限体力、临时解锁能力",334,241,560,34,17)
  text("野外：自由飞行、地图传送、刷怪、训练靶",334,281,560,34,17)
  text("工具：恢复状态、重置冷却、性能监测与截图",334,321,560,34,17)
  text("开启后暂停游戏存档；关闭后恢复正式状态。",334,369,560,30,15,DIM)
  feedback.text=dev_message if not dev_message.is_empty() else "默认关闭，切换场景后自动退出；联机中不可使用。"
  return
 for k in 3:
  var names=["角色与能力","地图与敌人","观测工具"]
  var tab_ids=["tab_actor","tab_world","tab_tools"]
  var b=btn(names[k],310+k*206,163,198,37,func():
   dev_tab=k
   dev_message=""
   show_page(3)
  ,k==dev_tab)
  _dev_id(b,tab_ids[k])
 match dev_tab:
  0:_dev_actor()
  1:_dev_world()
  2:_dev_tools()
 feedback.text=dev_message if not dev_message.is_empty() else "仅单机本次测试。结束后恢复，测试数据不会保存。"

func _dev_testing():
 # Never consult the offline test API in the network preview.
 if online:return false
 return g.devbench.enabled

func _dev_id(n,key):
 n.set_meta("dev_id",key)
 return n

func _dev_toggle():
 if online:return
 if _dev_testing():
  _dev_end()
 else:
  var ok=g.devbench.begin()
  dev=ok and g.devbench.enabled
  dev_message="已进入离线测试；正式角色已隔离。" if dev else "当前场景不能进入离线测试。"
  dev_tab=0
 show_page(3)

func _dev_end():
 if online:return
 g.devbench.end()
 dev=g.devbench.enabled
 if dev:
  dev_message="无法结束测试，正式存档仍受保护。"
  return
 if slow:toggle_slow()
 if clean:toggle_clean()
 if metrics:toggle_stats()
 marker=null
 dev_message="离线测试已结束，正式角色状态已恢复。"

func _dev_flag(key,title,desc,x,y,allowed=true):
 var flag=g.devbench.get_flag(key)
 box(x,y,298,71,Color("e7ebd9"),6)
 text(title,x+12,y+6,178,28,17,INK,650)
 text(desc,x+12,y+37,280,23,13,DIM)
 var b=btn("开" if flag else "关",x+215,y+9,70,29,func():
  dev_message=g.devbench.set_flag(key,not g.devbench.get_flag(key))
  show_page(3)
 ,flag)
 b.disabled=not allowed
 b.tooltip_text=title+" · "+desc
 _dev_id(b,"flag_"+key)

func _dev_action(id,title,x,y,w=190,h=39,value=0,allowed=true):
 var b=btn(title,x,y,w,h,func():
  if not _dev_testing():return
  dev_message=g.devbench.perform(id,value)
  show_page(3))
 b.disabled=not allowed
 b.tooltip_text=title
 return _dev_id(b,id)

func _dev_actor():
 _dev_flag("god","无敌","免受测试伤害",310,216)
 _dev_flag("spirit","无限灵力","施术消耗即时补足",622,216)
 _dev_flag("stamina","无限体力","闪避与疾跑无需等待",310,298)
 _dev_flag("all_arts","解锁全部能力","仅当前野外测试有效",622,298,field)
 _dev_action("restore","恢复气血 / 灵力 / 体力",310,393,298,44)
 _dev_action("cooldown","重置全部冷却",622,393,298,44,0,field)
 text("测试中的临时数值与能力不会写入角色进度。",310,453,610,27,15,DIM)

func _dev_option(x,y,w,h):
 var opt=OptionButton.new()
 D.apply_button_style(opt,JADE,Color("38695d"),INK,JADE,MILK,7,0,1,12,4)
 D.style_button_font(opt,16,500)
 item(opt,x,y,w,h)
 return opt

func _dev_world():
 _dev_flag("flight","自由飞行","WASD · 空格升 / Ctrl 降 · Shift 加速",310,214)
 if not field:
  box(310,300,610,148,Color("e7ebd9"),9)
  text("地图传送与测试敌人仅在野外可用",334,328,560,40,20,JADE,650)
  text("村庄中仍可自由飞行、恢复状态与观测。",334,381,560,33,17,DIM)
  return
 text("地图传送 · 选择安全预设点",622,214,298,29,17,INK,650)
 var places=g.devbench.places()
 var options=_dev_option(622,252,194,36)
 _dev_id(options,"places")
 for p in places:options.add_item(str(p))
 dev_place=clampi(dev_place,0,maxi(places.size()-1,0))
 if not places.is_empty():options.select(dev_place)
 options.item_selected.connect(func(i):dev_place=i)
 var teleport=btn("前往",826,252,94,36,func():
  dev_message=g.devbench.perform("teleport",dev_place)
  show_page(3))
 teleport.disabled=places.is_empty()
 _dev_id(teleport,"teleport")
 box(310,302,610,1,LINE)
 text("测试敌人",310,315,350,29,17,INK,650)
 text("怪物类型",310,348,104,32,15,DIM)
 var count=_dev_option(410,348,103,35)
 _dev_id(count,"spawn_kind")
 count.add_item("普通狼",0)
 count.add_item("狼王",1)
 count.select(dev_spawn_kind)
 count.item_selected.connect(func(i):dev_spawn_kind=count.get_item_id(i))
 var spawn=btn("刷出测试怪",524,348,178,35,func():
  dev_message=g.devbench.perform("spawn",dev_spawn_kind)
  show_page(3))
 _dev_id(spawn,"spawn")
 _dev_action("clear","清理测试怪",714,348,206,35)
 _dev_action("dummy","生成训练靶",310,402,298,42)
 text("传送、刷怪和清理在继续游戏后执行，可重复生成。",310,457,610,23,14,DIM)

func _dev_tools():
 var labels=["F3     性能与坐标","F8     隐藏主界面","F7     动作慢放 ×0.35"]
 for k in 3:
  text(labels[k],310,215+42*k,370,36)
  var flag=[metrics,clean,slow][k]
  var b=btn("开启" if flag else "关闭",790,215+42*k,130,36,func():
   if k==0:toggle_stats()
   elif k==1:toggle_clean()
   else:toggle_slow()
   show_page(3)
  ,flag)
  _dev_id(b,["metrics","clean","slow"][k])
 text("F6     保存当前画面为 PNG",310,346,345,36)
 _dev_id(btn("截图目录",754,346,166,36,func():
  var dir=ProjectSettings.globalize_path("user://captures")
  DirAccess.make_dir_recursive_absolute(dir)
  OS.shell_open(dir)),"captures")
 if field:
  _dev_id(btn("记录落脚点",310,402,184,41,func():
   if not g.player.is_on_floor():feedback.text="请在落地后记录位置。";return
   marker=g.player.position
   show_page(3)),"mark")
  var b=btn("返回记录点",510,402,184,41,func():
   g.travel_to(marker.x,-marker.z)
   g.player.position=marker
   resume())
  b.disabled=marker==null
  _dev_id(b,"return_mark")
  if marker!=null:text("记录点    X %.1f    Z %.1f"%[marker.x,marker.z],310,455,600,32,15,DIM)

# Retain the original network-preview developer page. No offline API calls.
func _developer_online():
 text("开发者模式",310,118,240,40,20,INK,650)
 btn("已开启" if dev else "开启",790,118,130,40,func():
  dev=not dev
  if not dev:
   if slow:toggle_slow()
   if clean:toggle_clean()
   if metrics:toggle_stats()
   marker=null
  show_page(3)
 ,dev)
 if not dev:
  text("用于检查动作、定位场景问题和记录性能。",310,205,600,32,18)
  text("默认关闭。切换场景后会重置，不写入角色存档。",310,249,600,32,16,DIM)
  text("可用工具",310,326,230,32,16,JADE,650)
  text("实时帧耗时与坐标     /     无界面截图     /     动作慢放",310,374,600,36,16,DIM)
  return
 var labels=["F3     性能与坐标","F8     隐藏主界面","F7     动作慢放 ×0.35"]
 for k in (2 if online else 3):
  text(labels[k],310,178+46*k,370,36)
  var flag=[metrics,clean,slow][k]
  btn("开启" if flag else "关闭",790,178+46*k,130,36,func():
   if k==0:toggle_stats()
   elif k==1:toggle_clean()
   else:toggle_slow()
   show_page(3)
  ,flag)
 text("F6     保存当前画面为 PNG",310,320,345,36)
 btn("截图目录",754,320,166,36,func():
  var dir=ProjectSettings.globalize_path("user://captures")
  DirAccess.make_dir_recursive_absolute(dir)
  OS.shell_open(dir))
 if field and not online:
  btn("记录落脚点",310,388,184,41,func():
   if not g.player.is_on_floor():feedback.text="请在落地后记录位置。";return
   marker=g.player.position
   show_page(3))
  var b=btn("返回记录点",510,388,184,41,func():g.travel_to(marker.x,-marker.z);g.player.position=marker;resume())
  b.disabled=marker==null
  if marker!=null:text("记录点    X %.1f    Z %.1f"%[marker.x,marker.z],310,441,600,32,15,DIM)
 feedback.text="快捷键在游戏中使用。退出本场景后开发工具自动关闭。"

