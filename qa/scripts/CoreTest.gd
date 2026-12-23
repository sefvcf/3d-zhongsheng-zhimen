extends SceneTree
const Vitals=preload("res://runtime/vitals.gd")
const Journey=preload("res://runtime/journey.gd")
const Arts=preload("res://runtime/arts.gd")
const Data=preload("res://ui/lingli_data.gd")
class DummyUI extends RefCounted:
	var _state=Data.default_state()
	var _build_modal=Modal.new()
	func _refresh_quick_slots():pass
	class Modal extends RefCounted:
		var _profile_id=""
class DummyBody extends CharacterBody3D:
	pass
class DummyWild extends RefCounted:
	var hp=48
	var delay=2.0
	var safe=1.0
class DummyJump extends RefCounted:
	func reset(_body):pass
class DummyHost extends Node:
	var wild=DummyWild.new()
	var lingli_ui=DummyUI.new()
	var jumping=DummyJump.new()
	var sky_clock=null
var fail=0
func check(ok:bool,desc:String):
	print(("PASS " if ok else "FAIL ")+desc)
	if not ok:fail+=1
func _initialize():
	call_deferred("run")
func run():
	var qa_dir=OS.get_user_data_dir().replace("\\","/").to_lower()
	if OS.get_environment("DEV33_QA_ISOLATED")!="1" or not qa_dir.contains("/repo-qa-data/") or not qa_dir.ends_with("/qinglandev33repoqa"):
		push_error("Refusing QA; use the isolated test project and dedicated user-data directory")
		quit(90)
		return
	var v=Vitals.new()
	var spells=Arts.new()
	check(not v.test_all_abilities(),"defaults disabled")
	v.spirit=1.
	v.stamina=1.
	v.metal=false
	check(not v.fire(1),"ordinary fire constrained")
	check(not v.evade(),"ordinary evade constrained")
	v.test_session=true
	v.test_invulnerable=true
	v.test_stamina=true
	v.test_spirit=true
	v.test_unlock=true
	check(v.damage(75.)==0,"no damage")
	check(v.evade() and v.stamina==100.,"infinite dodge")
	check(v.tick(2.,true) and v.stamina==100.,"infinite sprint")
	check(v.fire(5) and v.spirit==100.,"infinite spirit metal cast")
	for id in ["metal","wood","water","fire","earth","spirit","space","life","mind","guard","creation"]:
		check(spells.rank(v,id)==4,"ability "+id)
	check(spells.rank(v,"invalid")==0,"unknown ability not invented")
	v.test_session=false
	check(v.damage(75.)>0,"ordinary damage restored")
	check(spells.rank(v,"invalid")==0,"ordinary invalid ability")
	var h=DummyHost.new()
	root.add_child(h)
	var b=DummyBody.new()
	h.add_child(b)
	var journey=Journey.new()
	journey.host=h
	journey.body=b
	journey.field=false
	journey.enabled=true
	journey.active_build=Data.initial_build(journey.profile)
	journey.spirit=31.
	journey.stamina=47.
	b.position=Vector3(2.,4.,7.)
	var bag=journey.bag
	var state=h.lingli_ui._state
	check(journey.begin_test_session(),"enter local sandbox")
	check(Data.developer_save_block,"HUD autosave disabled")
	check(journey.checkpoint(),"checkpoint skips writing")
	journey.refill_test_resources()
	journey.reset_test_cooldowns()
	check(journey.spirit==100. and journey.stamina==100. and h.wild.hp==100,"refill")
	check(h.wild.delay==0. and h.wild.safe==0.,"cooldown reset")
	journey.bag["coin"]=999
	state.slots[0]="water"
	b.position=Vector3(50.,50.,50.)
	check(journey.end_test_session(),"exit sandbox")
	check(journey.spirit==31. and journey.stamina==47. and h.wild.hp==48,"original vital restoration")
	check(b.position==Vector3(2.,4.,7.),"position restored")
	check(bag==journey.bag and bag.get("coin",0)!=999,"shared bag restored")
	check(state.slots[0]!="water","shared UI slots restored")
	check(not Data.developer_save_block and not journey.test_session,"save gate restored")
	h.queue_free()
	quit(fail)
