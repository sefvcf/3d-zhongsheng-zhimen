extends Node
func _ready():
	var outside=false
	if OS.get_cmdline_user_args().is_empty() and DisplayServer.get_name()!="headless":
		outside=preload("res://runtime/journey.gd").latest().get("field",false)
	get_tree().change_scene_to_file.call_deferred("res://March.tscn" if outside else "res://Main.tscn")

