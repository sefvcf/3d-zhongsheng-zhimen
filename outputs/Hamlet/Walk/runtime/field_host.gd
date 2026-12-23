extends SceneTree
func _initialize():launch.call_deferred()
func launch():
	var scene=Node.new()
	scene.name="March"
	root.add_child(scene)
	var link=preload("res://runtime/field_link.gd").new()
	link.name="FieldNet"
	scene.add_child(link)
	var err=link.open(true)
	if err!=OK:
		push_error(error_string(err))
		quit(2)
		return
	print("FIELD READY 127.0.0.1 ",link.PORT)
	if "--test16" in OS.get_cmdline_user_args():
		var seen=false
		for i in 1300:
			await create_timer(.1).timeout
			if link.positions.size()==2:seen=true
			if seen and link.positions.is_empty():
				print("PASS both disconnected")
				quit()
				return
		quit(4)
