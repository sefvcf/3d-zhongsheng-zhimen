class_name LingliData
extends RefCounted

# Palette matching lingli-ui-v2 styles.css and icons.js
const INK := Color("#344c40")
const INK_DEEP := Color("#263b30")
const MUTED := Color("#6b775d")
const PAPER := Color("#f6f3df")
const PAPER_ALT := Color("#f1f0d9")
const CREAM := Color("#e9e8ca")
const PANEL_BG := Color("#f5f1ddf0")
const LINE := Color("#657854")
const SOFT_LINE := Color("#b7bf9a")
const GOLD := Color("#c5a15d")
const GOLD_LIGHT := Color("#e3ca85")
const SAGE := Color("#50674c")
const SAGE_HOVER := Color("#617b51")
const SAGE_DARK := Color("#344d39")
const TERRA := Color("#b88e70")
const BAR_HP := Color("#a6b77b")
const BAR_SP := Color("#d0af64")
const BAR_ST := Color("#88afa4")
const DANGER := Color("#975a47")
const LOCK_BG := Color("#d8d0bc")

const RUNE_COLORS := {
	"metal": Color("#796039"),
	"wood": Color("#48674b"),
	"water": Color("#466d77"),
	"fire": Color("#975a47"),
	"earth": Color("#78604b"),
	"spirit": Color("#526a4d"),
	"life": Color("#597148"),
	"mind": Color("#8c6265"),
	"space": Color("#53706a"),
	"guard": Color("#676652"),
	"creation": Color("#8a714b"),
	"lock": Color("#7c765b"),
}

const ELEMENTS_ORDER := ["metal", "wood", "water", "fire", "earth"]
const SCHOOLS_ORDER := ["spirit", "mind", "space", "guard", "creation", "life"]

const RUNE_DATA := {
	"metal": {
		"name": "金",
		"subtitle": "御灵五系 · 控制金属",
		"text": "御灵的一种属性，小黑和无限都能使用。其能力表现包括操控金属。",
		"source": "御灵系",
		"ref": "《蓝溪镇》第 67 话〈御灵〉",
	},
	"wood": {
		"name": "木",
		"subtitle": "御灵五系 · 关联生灵",
		"text": "古法御灵中的木系，与生灵有密切联系。风息、洛竹具有木属性能力。",
		"source": "御灵系",
		"ref": "《蓝溪镇》第 67 话〈御灵〉",
	},
	"water": {
		"name": "水",
		"subtitle": "御灵五系 · 柔和多变",
		"text": "古法御灵中的水系，性质柔和而多变。原截图中的图标标注为「冰／水」。",
		"source": "御灵系",
		"ref": "《蓝溪镇》第 67 话〈御灵〉",
	},
	"fire": {
		"name": "火",
		"subtitle": "御灵五系 · 难于驾驭",
		"text": "古法御灵中的火系，在五系中最难控制。哪吒、天虎具有火属性能力。",
		"source": "御灵系",
		"ref": "《蓝溪镇》第 67 话〈御灵〉",
	},
	"earth": {
		"name": "土",
		"subtitle": "御灵五系 · 与金相近",
		"text": "古法御灵中的土系。金、土两系性质接近，在能力运用上存在相通之处。",
		"source": "御灵系",
		"ref": "《蓝溪镇》第 67 话〈御灵〉",
	},
	"spirit": {
		"name": "御灵",
		"subtitle": "物质灵 · 基础能力",
		"text": "通过驾驭物质灵操控物质。古法分为金木水火土五系，是许多能力的基础。",
		"source": "御灵系",
		"ref": "《蓝溪镇》第 67 话〈御灵〉",
	},
	"mind": {
		"name": "心灵",
		"subtitle": "魂灵 · 思维",
		"text": "作用于生灵中的魂灵，与思维有关。已知能力包括传音、读心等。",
		"source": "心灵系",
		"ref": "《蓝溪镇》第 68 话〈生灵〉及相关能力条目",
	},
	"space": {
		"name": "空间",
		"subtitle": "灵质空间 · 天赋",
		"text": "能力与灵质空间相连，不能单靠修炼获得。小黑在 TV 时期使用的空间能力是传送。",
		"source": "空间系",
		"ref": "《罗小黑战记》（2019）；《蓝溪镇》第 92 话〈天真〉",
	},
	"guard": {
		"name": "锁御",
		"subtitle": "法宝 · 灵器 · 灵阵",
		"text": "借助法宝、灵器或灵阵，预先安排灵的运作方式，需要御灵能力作为基础。",
		"source": "锁御系",
		"ref": "《大电影官方设定集》第 5 页；《蓝溪镇》第 68 话",
	},
	"creation": {
		"name": "造物",
		"subtitle": "重构 · 创造物体",
		"text": "能够重构物体，也可用灵质空间内的物质灵创造物体，以御灵能力为基础。",
		"source": "造物系",
		"ref": "《大电影官方设定集》第 5 页；《蓝溪镇》第 68 话",
	},
	"life": {
		"name": "生灵",
		"subtitle": "生命变化 · 强化与治愈",
		"text": "作用于生灵，涉及生命的提升和变化。强化系、治愈系属于它的分支。",
		"source": "生灵系",
		"ref": "《蓝溪镇》第 67 话〈御灵〉；电影官方设定集第 5 页",
	},
}

# 25 km^2 world geometry from 3D众生之门-项目交接文档.md §4
const WORLD_MIN_X := -2500.0
const WORLD_MIN_D := -1702.0
const WORLD_SIZE := 5000.0

const SITES := [
	{"name": "青松城", "x": -405.0, "d": 432.0, "kind": "city", "desc": "西南主城，留有广场、摊位带与可入户三层样板宅。"},
	{"name": "赤沙城", "x": 405.0, "d": 432.0, "kind": "city", "desc": "东南主城，紧邻东部沙地与湖盆通道。"},
	{"name": "青樟林", "x": -330.0, "d": 645.0, "kind": "forest", "desc": "中部阔叶林带，密林土路与蕨类林下。"},
	{"name": "鹿鸣坡", "x": 314.0, "d": 817.0, "kind": "forest", "desc": "东侧混交林坡，连接风车磨坊方向。"},
	{"name": "北松岭", "x": -334.0, "d": 1282.0, "kind": "forest", "desc": "北侧针叶林岭，衔接北隘南麓。"},
	{"name": "青芒甸", "x": -285.0, "d": 907.0, "kind": "meadow", "desc": "开阔草场，近浅水洼与芦苇溪。"},
	{"name": "日照坪", "x": 264.0, "d": 1130.0, "kind": "meadow", "desc": "中部日照开阔坪，视野通透。"},
	{"name": "回风泽", "x": -92.0, "d": 1430.0, "kind": "meadow", "desc": "回风泽畔浅草场，北望北隘石门。"},
]

const LANDMARKS := [
	{"name": "北部雪山垭口", "x": -302.0, "d": 2893.0, "kind": "landmark", "desc": "SnowPass 独立局部高程，背风积雪与 54 块迎风碎岩。"},
	{"name": "西岭峡谷", "x": -1120.0, "d": 1236.0, "kind": "landmark", "desc": "West4 凿切崖岩、双出口过山洞、双阶瀑布与跨河主拱。"},
	{"name": "西南湿地栈桥", "x": -1062.2, "d": -918.0, "kind": "landmark", "desc": "MapPass 干岸泥径与双岸木栈桥（F9 快捷试玩点）。"},
	{"name": "风车磨坊", "x": 1343.0, "d": 1141.0, "kind": "landmark", "desc": "农田麦行与可步行风车磨坊（F10 快捷试玩点）。"},
	{"name": "北隘", "x": 42.0, "d": 2010.0, "kind": "landmark", "desc": "北部高地山口，330×236 m 保护平地（Y=13）。"},
]

# Eight reserved flat ovals: [center_x, center_d, rx, rd, y]
const FIELDS := [
	[1110.0, 1100.0, 189.0, 133.0, 26.0],
	[1600.0, 1276.0, 150.0, 95.0, 23.0],
	[-1990.0, 1660.0, 152.0, 121.0, 58.0],
	[-711.0, -1340.0, 156.0, 100.0, 24.0],
	[2100.0, -342.0, 157.0, 107.0, 33.0],
	[360.0, 2520.0, 174.0, 111.0, 88.0],
	[-405.0, -650.0, 137.0, 104.0, 13.0],
	[-1230.0, 2627.0, 159.0, 102.0, 128.0],
]

# Growth rules (ported from growth-rules.js)
const GROWTH_VERSION := "growth-proposal-v1"
const SYSTEMS := [
	["yuling", "御灵", "spirit"],
	["xinling", "心灵", "mind"],
	["kongjian", "空间", "space"],
	["suoyu", "锁御", "guard"],
	["zaowu", "造物", "creation"],
	["shengling", "生灵", "life"],
]
const ELEMENTS := [
	["jin", "金"],
	["mu", "木"],
	["shui", "水"],
	["huo", "火"],
	["tu", "土"],
]
const NODE_NAMES := {
	"yuling": ["御灵基础", "御灵进阶", "御灵高阶"],
	"xinling": ["心灵基础", "心灵进阶", "心灵高阶"],
	"kongjian": ["传送基础", "传送进阶", "传送高阶"],
	"suoyu": ["锁御基础", "锁御进阶", "锁御高阶"],
	"zaowu": ["造物基础", "造物进阶", "造物高阶"],
	"shengling": ["生灵基础", "生灵进阶", "生灵高阶"],
}
const PROFILE_ORDER := ["xiaohei-tv", "trainee-metal", "trainee-space"]
const PROFILES := {
	"xiaohei-tv": {
		"id": "xiaohei-tv",
		"name": "小黑 · TV 演武模板",
		"mainSystem": "kongjian",
		"defaultSecondary": "yuling",
		"allowedSystems": ["yuling", "kongjian"],
		"allowedElements": ["jin"],
		"level": 20,
		"description": "当前模板开放御灵·金与空间·传送。领域作为历史能力，不在本模板开放。",
		"sourceLabel": "演武培养值",
		"note": "修行点为游戏模拟数据，不是原作能力评分。空间·领域（历史记录，本模板不可用）",
		"initial": {"kongjian": 24, "yuling": 18},
	},
	"trainee-metal": {
		"id": "trainee-metal",
		"name": "演武学员 · 御灵",
		"mainSystem": "yuling",
		"defaultSecondary": "shengling",
		"allowedSystems": ["yuling", "suoyu", "zaowu", "xinling", "shengling"],
		"allowedElements": ["jin", "mu", "shui", "huo", "tu"],
		"level": 20,
		"description": "本命御灵，可辅修其他可学系。空间天赋未开放。",
		"sourceLabel": "游戏规则示例",
		"note": "这是自创身份的模拟修行数据。",
		"initial": {"yuling": 18, "shengling": 10, "suoyu": 4},
	},
	"trainee-space": {
		"id": "trainee-space",
		"name": "演武学员 · 空间",
		"mainSystem": "kongjian",
		"defaultSecondary": "xinling",
		"allowedSystems": ["yuling", "xinling", "kongjian", "suoyu", "zaowu", "shengling"],
		"allowedElements": ["jin", "mu", "shui", "huo", "tu"],
		"level": 20,
		"description": "本命空间，先天分支为传送；修行不会自动授予领域或吞噬。",
		"sourceLabel": "游戏规则示例",
		"note": "传送资格与空间投入分别验证。",
		"initial": {"kongjian": 18, "xinling": 10, "suoyu": 4},
	},
}

const SAVE_PATH := "user://lingli_ui_v2.json"

static var _font_cache: Dictionary = {}
static var _tex_cache: Dictionary = {}
static var _sound_cache: Dictionary = {}

static func region_name(x: float, d: float) -> String:
	var p := Vector2(x, d)
	if p.distance_to(Vector2(-405.0, 432.0)) < 115.0:
		return "青松城"
	if p.distance_to(Vector2(405.0, 432.0)) < 115.0:
		return "赤沙城"
	if p.distance_to(Vector2(-302.0, 2893.0)) < 260.0:
		return "北部雪山垭口"
	if p.distance_to(Vector2(42.0, 2010.0)) < 210.0:
		return "北隘"
	if p.distance_to(Vector2(-1062.2, -918.0)) < 210.0:
		return "西南湿地栈桥"
	if p.distance_to(Vector2(1343.0, 1141.0)) < 180.0:
		return "风车磨坊"
	if p.distance_to(Vector2(-1395.0, 1177.0)) < 150.0:
		return "西岭主拱"
	if p.distance_to(Vector2(-773.0, 1200.0)) < 95.0:
		return "西岭过山洞"
	if p.distance_to(Vector2(-1025.0, 695.0)) < 180.0:
		return "西岭原始林"
	if p.distance_to(Vector2(-1120.0, 1236.0)) < 250.0:
		return "西岭峡谷"
	for i in 3:
		var site := SITES[2 + i] as Dictionary
		if p.distance_to(Vector2(site.x, site.d)) < 130.0:
			return String(site.name)
	for i in 3:
		var site := SITES[5 + i] as Dictionary
		if p.distance_to(Vector2(site.x, site.d)) < 145.0:
			return String(site.name)
	if d > 2350.0:
		return "北部雪山"
	if x < -660.0 and d >= 200.0 and d <= 2200.0:
		return "西部峡谷"
	if x < -250.0 and d < -250.0:
		return "西南湿地"
	if x >= -250.0 and x <= 1450.0 and d < -350.0:
		return "南部湖群"
	if x > 950.0 and d >= 700.0 and d <= 1650.0:
		return "农田与磨坊"
	if x > 700.0:
		return "东部沙地与湖盆"
	if d > 720.0:
		return "长风丘"
	return "风禾原"

static func system_name(sys_id: String) -> String:
	for s in SYSTEMS:
		if s[0] == sys_id:
			return String(s[1])
	return sys_id

static func effective(t: float) -> float:
	return minf(t, 6.0) + 0.65 * minf(maxf(t - 6.0, 0.0), 6.0) + 0.35 * maxf(t - 12.0, 0.0)

static func calc_stats(t: Dictionary) -> Dictionary:
	var fy := effective(float(t.get("yuling", 0)))
	var fz := effective(float(t.get("zaowu", 0)))
	var fsu := effective(float(t.get("suoyu", 0)))
	var fsh := effective(float(t.get("shengling", 0)))
	var fk := effective(float(t.get("kongjian", 0)))
	var fx := effective(float(t.get("xinling", 0)))
	return {
		"attack": 40.0 + 1.2 * fy + 0.6 * fz,
		"defense": 30.0 + 0.8 * fsu,
		"maxHealth": 500.0 + 6.0 * fsh,
		"speed": 20.0 + 0.35 * fsh + 0.35 * fk,
		"mind": 20.0 + 0.8 * fx,
	}

static func calc_nodes(profile: Dictionary, training: Dictionary) -> Array:
	var res: Array = []
	var allowed: Array = profile.allowedSystems
	var main_sys: String = String(profile.mainSystem)
	for s in SYSTEMS:
		var sid: String = String(s[0])
		var thr := [4, 10, 18]
		for i in 3:
			var need: int = int(thr[i])
			var unlocked: bool = allowed.has(sid) and int(training.get(sid, 0)) >= need
			res.append({
				"id": "%s-%d" % [sid, need],
				"system": sid,
				"threshold": need,
				"name": String(NODE_NAMES[sid][i]),
				"unlocked": unlocked,
			})
	res.append({
		"id": "specialization",
		"system": main_sys,
		"threshold": 24,
		"name": system_name(main_sys) + "专精",
		"unlocked": int(training.get(main_sys, 0)) >= 24,
	})
	return res

static func initial_build(profile_id: String) -> Dictionary:
	var p: Dictionary = PROFILES.get(profile_id, PROFILES["xiaohei-tv"])
	var init_t: Dictionary = p.initial
	var training: Dictionary = {}
	for s in SYSTEMS:
		var sid: String = String(s[0])
		training[sid] = int(init_t.get(sid, 0))
	var space_branch: Array = ["transfer"] if p.allowedSystems.has("kongjian") else []
	return {
		"schemaVersion": 1,
		"rulesVersion": GROWTH_VERSION,
		"profileId": String(p.id),
		"level": int(p.level),
		"revision": 0,
		"secondarySystem": String(p.defaultSecondary),
		"training": training,
		"branches": {
			"yuling": ["jin"],
			"kongjian": space_branch,
		},
	}

static func preview_build(profile_id: String, draft: Dictionary, saved: Dictionary) -> Dictionary:
	var p: Dictionary = PROFILES.get(profile_id, PROFILES["xiaohei-tv"])
	var errors: Array = []
	var allowed: Array = p.allowedSystems
	var allowed_els: Array = p.allowedElements
	var level: int = int(p.level)
	var main_sys: String = String(p.mainSystem)
	var sec_sys: String = String(draft.get("secondarySystem", p.defaultSecondary))
	if not allowed.has(sec_sys) or sec_sys == main_sys:
		errors.append({"code": "INVALID_SECONDARY", "message": "请选择一个可学且不同于本命的辅修系。"})
	var raw_t: Dictionary = draft.get("training", {})
	var t: Dictionary = {}
	var spent: int = 0
	for s in SYSTEMS:
		var sid: String = String(s[0])
		var v: int = int(raw_t.get(sid, 0))
		if v < 0:
			errors.append({"code": "INVALID_POINTS", "message": system_name(sid) + "须为非负整数。"})
			v = 0
		t[sid] = v
		spent += v
	var stage: int = 6 if level < 5 else (10 if level < 10 else (18 if level < 15 else 24))
	var total: int = 6 + 2 * (level - 1)
	var remaining: int = total - spent
	if remaining < 0:
		errors.append({"code": "BUDGET_EXCEEDED", "message": "修行点超出额度 %d 点，请退回后应用。" % (-remaining)})
	var axes: Array = []
	for s in SYSTEMS:
		var sid: String = String(s[0])
		var sname: String = String(s[1])
		var icon_key: String = String(s[2])
		var is_allowed: bool = allowed.has(sid)
		var cap: int = 0
		if is_allowed:
			var limit_by_role: int = 24 if sid == main_sys else (18 if sid == sec_sys else 10)
			cap = mini(stage, limit_by_role)
		var reason := ""
		if not is_allowed:
			reason = "此身份没有开放的空间先天资格。" if sid == "kongjian" else "当前角色时期模板未开放此系能力。"
		var val: int = int(t[sid])
		if val > cap:
			errors.append({"code": "CAP_EXCEEDED", "message": "%s上限为 %d 点。" % [sname, cap] if is_allowed else (sname + reason)})
		var inc_reason := reason
		if inc_reason == "":
			if val >= cap:
				inc_reason = "%s已达到当前上限 %d 点。" % [sname, cap]
			elif remaining <= 0:
				inc_reason = "可用点数不足，可从其他系退回。"
		var next_thr: int = 0
		for n in [4, 10, 18, 24]:
			if n > val and n <= cap:
				next_thr = n
				break
		var role := "本命" if sid == main_sys else ("辅修" if sid == sec_sys else "基础")
		axes.append({
			"id": sid,
			"name": sname,
			"icon": icon_key,
			"value": val,
			"cap": cap,
			"allowed": is_allowed,
			"reason": reason,
			"increaseReason": inc_reason,
			"canIncrease": inc_reason == "",
			"canDecrease": val > 0,
			"role": role,
			"next": next_thr,
		})
	var branches: Dictionary = draft.get("branches", {})
	var els: Array = branches.get("yuling", ["jin"])
	var el_limit: int = 2 if int(t.get("yuling", 0)) >= 18 else 1
	if els.is_empty() or els.size() > el_limit:
		errors.append({"code": "INVALID_ELEMENT", "message": "御灵属性不符合当前修行门槛（18 点开放第二属性）。"})
	for el in els:
		if not allowed_els.has(el):
			errors.append({"code": "INVALID_ELEMENT", "message": "御灵属性不符合当前角色模板资格。"})
			break
	var all_nodes := calc_nodes(p, t)
	var base_t: Dictionary = saved.get("training", initial_build(profile_id).training)
	var before_nodes := calc_nodes(p, base_t)
	var newly_unlocked: Array = []
	var lost: Array = []
	for i in all_nodes.size():
		var cur_n: Dictionary = all_nodes[i]
		var old_n: Dictionary = before_nodes[i]
		if cur_n.unlocked and not old_n.unlocked:
			newly_unlocked.append(cur_n)
		elif not cur_n.unlocked and old_n.unlocked:
			lost.append(cur_n)
	var cur_stats := calc_stats(t)
	var old_stats := calc_stats(base_t)
	var diff := {}
	for k in cur_stats.keys():
		diff[k] = float(cur_stats[k]) - float(old_stats[k])
	var sec_opts: Array = []
	for s in SYSTEMS:
		var sid: String = String(s[0])
		if sid != main_sys and allowed.has(sid):
			sec_opts.append({"id": sid, "name": String(s[1])})
	var el_opts: Array = []
	for e in ELEMENTS:
		if allowed_els.has(e[0]):
			el_opts.append({"id": String(e[0]), "name": String(e[1])})
	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"budget": {"total": total, "spent": spent, "remaining": remaining},
		"axes": axes,
		"nodes": all_nodes,
		"newlyUnlocked": newly_unlocked,
		"lost": lost,
		"attributes": cur_stats,
		"attributeDiff": diff,
		"secondaryOptions": sec_opts,
		"elementOptions": el_opts,
		"elementLimit": el_limit,
	}

static func default_state() -> Dictionary:
	var builds := {}
	for pid in PROFILE_ORDER:
		builds[pid] = initial_build(pid)
	return {
		"mode": "elements",
		"selected": {"elements": "metal", "schools": "spirit"},
		"values": {
			"metal": 72, "wood": 48, "water": 64, "fire": 35, "earth": 56,
			"spirit": 68, "mind": 35, "space": 78, "guard": 42, "creation": 53, "life": 61,
		},
		"status": {"health": 86, "spirit": 72, "stamina": 64},
		"slots": ["metal", "space"],
		"theme": "forest",
		"sound": false,
		"resonances": 0,
		"builds": builds,
	}

static func load_state() -> Dictionary:
	var st := default_state()
	if not FileAccess.file_exists(SAVE_PATH):
		return st
	var raw := FileAccess.get_file_as_string(SAVE_PATH)
	var parsed = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		return st
	var d: Dictionary = parsed
	if d.get("mode", "") in ["elements", "schools"]:
		st.mode = d.mode
	if d.get("selected", null) is Dictionary:
		if d.selected.get("elements", "") in ELEMENTS_ORDER:
			st.selected.elements = d.selected.elements
		if d.selected.get("schools", "") in SCHOOLS_ORDER:
			st.selected.schools = d.selected.schools
	if d.get("values", null) is Dictionary:
		for k in st.values.keys():
			if d.values.has(k):
				st.values[k] = clampi(int(d.values[k]), 0, 100)
	if d.get("status", null) is Dictionary:
		for k in st.status.keys():
			if d.status.has(k):
				st.status[k] = clampi(int(d.status[k]), 0, 100)
	if d.get("slots", null) is Array and d.slots.size() == 2:
		if RUNE_DATA.has(d.slots[0]) and RUNE_DATA.has(d.slots[1]):
			st.slots = [String(d.slots[0]), String(d.slots[1])]
	if d.get("theme", "") in ["forest", "live", "white"]:
		st.theme = d.theme
	st.sound = bool(d.get("sound", false))
	st.resonances = int(d.get("resonances", 0))
	if d.get("builds", null) is Dictionary:
		for pid in PROFILE_ORDER:
			if d.builds.get(pid, null) is Dictionary:
				var b: Dictionary = d.builds[pid]
				if b.get("training", null) is Dictionary and b.get("branches", null) is Dictionary:
					st.builds[pid] = b.duplicate(true)
	return st

static var developer_save_block := false

static func save_state(st: Dictionary) -> void:
	if developer_save_block:return
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(st))
		f.close()

static func get_font(weight: int = 400) -> SystemFont:
	if _font_cache.has(weight):
		return _font_cache[weight]
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Noto Sans SC", "Microsoft YaHei", "PingFang SC", "SimHei"])
	f.font_weight = weight
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
	_font_cache[weight] = f
	return f

static func get_tex(res_path: String) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path]
	if ResourceLoader.exists(res_path):
		var t = load(res_path)
		if t is Texture2D:
			_tex_cache[res_path] = t
			return t
	return null

static func make_panel_box(bg: Color, border: Color, bw: int = 2, radius: int = 12, shadow_y: int = 4, shadow_col: Color = Color(0.20, 0.30, 0.24, 0.16), pad_h: int = 14, pad_v: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = shadow_col
	sb.shadow_size = 0 if shadow_y == 0 else 2
	sb.shadow_offset = Vector2(0, shadow_y)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.anti_aliasing = true
	return sb

static func apply_button_style(btn: Button, normal_bg: Color, hover_bg: Color, pressed_bg: Color, border_col: Color, text_col: Color, radius: int = 8, shadow_y: int = 3, bw: int = 2, pad_h: int = 12, pad_v: int = 6) -> void:
	btn.add_theme_stylebox_override("normal", make_panel_box(normal_bg, border_col, bw, radius, shadow_y, Color(0.20, 0.30, 0.24, 0.18), pad_h, pad_v))
	btn.add_theme_stylebox_override("hover", make_panel_box(hover_bg, border_col, bw, radius, maxi(shadow_y + 1, 2), Color(0.20, 0.30, 0.24, 0.22), pad_h, pad_v))
	btn.add_theme_stylebox_override("pressed", make_panel_box(pressed_bg, border_col, bw, radius, 1, Color(0.20, 0.30, 0.24, 0.12), pad_h, pad_v))
	btn.add_theme_stylebox_override("disabled", make_panel_box(Color(normal_bg.r, normal_bg.g, normal_bg.b, normal_bg.a * 0.55), Color(border_col.r, border_col.g, border_col.b, 0.4), bw, radius, 0, Color.TRANSPARENT, pad_h, pad_v))
	var focus_box := make_panel_box(normal_bg, GOLD, 2, radius, shadow_y, Color.TRANSPARENT, pad_h, pad_v)
	btn.add_theme_stylebox_override("focus", focus_box)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_focus_color", text_col)
	btn.add_theme_color_override("font_disabled_color", Color(text_col.r, text_col.g, text_col.b, 0.45))

static func style_label(lbl: Label, size: int, color: Color = INK, weight: int = 400) -> void:
	lbl.add_theme_font_override("font", get_font(weight))
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)

static func style_button_font(btn: Button, size: int, weight: int = 400) -> void:
	btn.add_theme_font_override("font", get_font(weight))
	btn.add_theme_font_size_override("font_size", size)

static func _make_chime_wav(freqs: Array) -> AudioStreamWAV:
	var rate := 22050
	var note_step := 0.095
	var note_len := 0.21
	var total_sec: float = note_step * float(maxi(freqs.size() - 1, 0)) + note_len + 0.02
	var total_samples := int(total_sec * rate)
	var samples := PackedFloat32Array()
	samples.resize(total_samples)
	for i in freqs.size():
		var freq: float = float(freqs[i])
		var start_s := int(float(i) * note_step * rate)
		var len_s := int(note_len * rate)
		for k in len_s:
			var idx := start_s + k
			if idx >= total_samples:
				break
			var t := float(k) / float(rate)
			var env := minf(t / 0.012, 1.0) * exp(-t * 14.0)
			samples[idx] += sin(TAU * freq * t) * 0.22 * env
	var data := PackedByteArray()
	data.resize(total_samples * 2)
	for i in total_samples:
		var v := clampi(int(samples[i] * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav

static func play_chime(player: AudioStreamPlayer, kind: String = "tap") -> void:
	if player == null or not is_instance_valid(player):
		return
	if not _sound_cache.has(kind):
		var freqs := [480.0]
		if kind == "resonate":
			freqs = [392.0, 523.25, 659.25]
		elif kind == "error":
			freqs = [180.0, 150.0]
		_sound_cache[kind] = _make_chime_wav(freqs)
	player.stream = _sound_cache[kind]
	player.volume_db = -10.0
	player.play()

static func ellipse_pts(center: Vector2, rx: float, ry: float, segs: int = 24) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(segs)
	for i in segs:
		var a := TAU * float(i) / float(segs)
		pts[i] = center + Vector2(cos(a) * rx, sin(a) * ry)
	return pts

static func cubic_pts(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, segs: int = 10) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segs + 1:
		var t := float(i) / float(segs)
		var u := 1.0 - t
		pts.append(u*u*u*p0 + 3.0*u*u*t*p1 + 3.0*u*t*t*p2 + t*t*t*p3)
	return pts

static func quad_pts(p0: Vector2, p1: Vector2, p2: Vector2, segs: int = 8) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segs + 1:
		var t := float(i) / float(segs)
		var u := 1.0 - t
		pts.append(u*u*p0 + 2.0*u*t*p1 + t*t*p2)
	return pts

static func draw_fan(ctrl: Control, center: Vector2, poly: PackedVector2Array, color: Color) -> void:
	var n := poly.size()
	if n < 3:
		return
	for i in n:
		var tri := PackedVector2Array([center, poly[i], poly[(i + 1) % n]])
		ctrl.draw_colored_polygon(tri, color)

static func draw_closed_outline(ctrl: Control, poly: PackedVector2Array, color: Color, width: float = 2.0) -> void:
	if poly.size() < 2:
		return
	var closed := poly.duplicate()
	closed.append(poly[0])
	ctrl.draw_polyline(closed, color, width, true)

static func draw_star_sparkle(ctrl: Control, center: Vector2, r: float, fill: Color, stroke: Color) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var a := -PI * 0.5 + float(i) * PI * 0.25
		var rad := r if i % 2 == 0 else r * 0.34
		pts.append(center + Vector2(cos(a) * rad, sin(a) * rad))
	draw_fan(ctrl, center, pts, fill)
	draw_closed_outline(ctrl, pts, stroke, 1.2)
