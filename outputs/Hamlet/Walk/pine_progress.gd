extends RefCounted

static func directory(tree:SceneTree)->String:
 if tree.has_meta("pine_test_dir"):return tree.get_meta("pine_test_dir")
 if "--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args() or not OS.get_cmdline_user_args().is_empty():return ""
 return "user://pine_notice_v1"

static func restore(tree:SceneTree)->int:
 if tree.has_meta("pine_notice_stage"):return tree.get_meta("pine_notice_stage")
 var folder=directory(tree)
 var best=0
 if folder!="" and DirAccess.dir_exists_absolute(folder):
  for name in DirAccess.get_files_at(folder):
   if not name.begins_with("notice_") or not name.ends_with(".json"):continue
   var file=FileAccess.open(folder.path_join(name),FileAccess.READ)
   var parser=JSON.new()
   var data=parser.data if file and file.get_length()<512 and parser.parse(file.get_as_text())==OK else null
   if data is Dictionary and data.get("version")==1 and data.get("stage") in [1.0,2.0,3.0]:
    best=maxi(best,int(data.stage))
   else:tree.set_meta("pine_invalid",true)
 tree.set_meta("pine_notice_stage",best)
 return best

static func record(tree:SceneTree,stage:int):
 var previous=restore(tree)
 if stage<=previous and not tree.get_meta("pine_unsaved",false):return
 tree.set_meta("pine_notice_stage",stage)
 var folder=directory(tree)
 if folder=="":return
 tree.set_meta("pine_unsaved",true)
 if DirAccess.make_dir_recursive_absolute(folder)!=OK:return
 var path=folder.path_join("notice_%d_%d_%d.json"%[stage,OS.get_process_id(),Time.get_ticks_usec()])
 if FileAccess.file_exists(path) or FileAccess.file_exists(path+".tmp"):return
 var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
 if not file:return
 var payload=JSON.stringify({"version":1,"stage":stage})
 file.store_string(payload)
 file.close()
 if FileAccess.get_file_as_string(path+".tmp")!=payload:return
 if DirAccess.rename_absolute(path+".tmp",path)==OK:tree.set_meta("pine_unsaved",false)
