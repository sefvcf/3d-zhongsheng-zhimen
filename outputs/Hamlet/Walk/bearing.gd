extends RefCounted

static func hint(delta:Vector3, facing:Basis)->String:
 delta.y=0
 var v=facing.inverse()*delta
 var sector=posmod(roundi(atan2(v.x,-v.z)*4.0/PI),8)
 return "%s  %d 米"%[["正前","右前","右侧","右后","身后","左后","左侧","左前"][sector],roundi(delta.length())]
