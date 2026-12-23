extends SceneTree
const Data=preload("res://ui/lingli_data.gd")
const V=preload("res://runtime/vitals.gd")
var failures=0
func check(ok,what):
	if not ok:
		failures+=1
	print("PASS " if ok else "FAIL ",what)
func _initialize():
	var v=V.new()
	var data=Data.default_state()
	var path="user://v3_test_%s.cfg"%Time.get_ticks_usec()
	check(v.restore(data,path)==100 and v.metal,"first boot")
	check(v.evade() and v.stamina==78,"dodge")
	for i in 265:v.tick(.02,true)
	check(v.exhausted and not v.evade(),"fatigue")
	for i in 400:v.tick(.02,false)
	check(v.stamina==100 and not v.exhausted,"recovery")
	for i in 6:v.fire(5)
	check(v.spirit==10 and not v.fire(5) and v.spirit==10,"volley cost")
	check(v.fire(2) and v.spirit==4,"partial volley")
	var bad=data.builds["trainee-metal"].duplicate(true)
	bad.training.yuling=99
	check(not v.apply_build("trainee-metal",bad) and v.metal,"reject overbudget")
	check(v.damage(24)<24 and v.strike()>20,"derived stats")
	check(v.apply_build("trainee-space",data.builds["trainee-space"]) and not v.fire(1),"affinity gate")
	check(v.save(73,path)==OK,"write")
	var v2=V.new()
	check(v2.restore(data,path)==73 and v2.profile=="trainee-space" and v2.spirit==4,"round trip")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(failures)


