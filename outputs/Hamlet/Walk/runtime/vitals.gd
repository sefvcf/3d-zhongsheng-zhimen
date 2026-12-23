extends RefCounted

const Data = preload("res://ui/lingli_data.gd")
const PATH := "user://march_v3.cfg"
var profile := "trainee-metal"
var stats := Data.calc_stats(Data.initial_build("trainee-metal").training)
var stamina := 100.0
var spirit := 100.0
var stamina_delay := 0.0
var spirit_delay := 0.0
var exhausted := false
var training: Dictionary = Data.initial_build("trainee-metal").training
var metal := true
# Internal, offline developer session only. Never written to the role save.
var test_session := false
var test_invulnerable := false
var test_spirit := false
var test_stamina := false
var test_unlock := false

func test_has_spirit() -> bool:
	return test_session and test_spirit

func test_has_stamina() -> bool:
	return test_session and test_stamina

func test_is_invulnerable() -> bool:
	return test_session and test_invulnerable

func test_all_abilities() -> bool:
	return test_session and test_unlock

func apply_test_limits():
	if test_has_spirit():
		spirit = 100.0
		spirit_delay = 0.0
	if test_has_stamina():
		stamina = 100.0
		stamina_delay = 0.0
		exhausted = false

func apply_build(pid: String, build: Dictionary) -> bool:
	if not Data.PROFILES.has(pid) or build.get("profileId") != pid:
		return false
	if not build.get("training") is Dictionary or not build.get("branches") is Dictionary:
		return false
	var preview := Data.preview_build(pid,build,Data.initial_build(pid))
	if not preview.valid:
		return false
	profile = pid
	stats = preview.attributes
	training = build.training.duplicate()
	metal = "jin" in build.branches.get("yuling",[]) and int(training.get("yuling",0)) >= 4
	return true

func restore(state: Dictionary, path := PATH) -> int:
	var cfg := ConfigFile.new()
	var ok := FileAccess.file_exists(path) and cfg.load(path) == OK
	var pid := String(cfg.get_value("actor","profile",profile)) if ok else profile
	if not apply_build(pid,state.builds.get(pid,{})):
		apply_build("trainee-metal",Data.initial_build("trainee-metal"))
	if not ok:
		return 100
	stamina = clampf(float(cfg.get_value("actor","stamina",100)),0,100)
	spirit = clampf(float(cfg.get_value("actor","spirit",100)),0,100)
	exhausted = stamina < 1
	return clampi(int(cfg.get_value("actor","health",100)),1,100)

func save(hp: int, path := PATH) -> Error:
	if test_session:return OK
	var cfg := ConfigFile.new()
	cfg.set_value("actor","profile",profile)
	cfg.set_value("actor","health",clampi(hp,1,100))
	cfg.set_value("actor","spirit",spirit)
	cfg.set_value("actor","stamina",stamina)
	return cfg.save(path)

func evade() -> bool:
	if test_has_stamina():
		apply_test_limits()
		return true
	if stamina < 22 or exhausted:
		return false
	stamina -= 22
	stamina_delay = .85
	exhausted = stamina < 1
	return true

func fire(count: int) -> bool:
	var cost := 3.0 * count
	if (not metal and not test_all_abilities()) or count < 1 or count > 5 or (spirit < cost and not test_has_spirit()):
		return false
	if not test_has_spirit():
		spirit -= cost
		spirit_delay = .65
	else:apply_test_limits()
	return true

func tick(dt: float, sprint: bool) -> bool:
	apply_test_limits()
	if test_has_stamina():
		spirit_delay = maxf(0,spirit_delay-dt)
		if spirit_delay <= 0 and not test_has_spirit():spirit=minf(100,spirit+dt*(6.0+stats.mind*.12))
		return sprint
	stamina_delay = maxf(0,stamina_delay-dt)
	spirit_delay = maxf(0,spirit_delay-dt)
	if spirit_delay <= 0:
		spirit = minf(100,spirit+dt*(6.0+stats.mind*.12))
	if sprint and not exhausted and stamina > 0:
		stamina = maxf(0,stamina-15*dt)
		stamina_delay = .65
		exhausted = stamina <= 0
		return true
	if stamina_delay <= 0:
		stamina = minf(100,stamina+dt*19)
		if stamina >= 20:
			exhausted = false
	return false

func damage(raw: float) -> int:
	if test_is_invulnerable():return 0
	# Existing health is expressed in percent, including the atlas display.
	return maxi(1,roundi(raw*500.0/stats.maxHealth*130.0/(100.0+stats.defense)))

func strike() -> int:
	return maxi(1,roundi(stats.attack*.52))

