extends RefCounted
## Distant tree crowns for the outer map. Build each of the eight source shapes
## once. Keep its original branch geometry and cluster only its authored leaves.
static func install(arr: Array, levels: Dictionary) -> void:
 var pos: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
 var norm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
 var colors: PackedColorArray = arr[Mesh.ARRAY_COLOR]
 var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
 var tags: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2]
 var original := pos.size()
 var order: Array = levels.keys()
 order.sort()
 for tier in order.size():
  var scale_m: float = [0.78,1.15,1.66,2.08][mini(tier,3)]
  var bins := {}
  for i in original:
   if absf(tags[i].y-.5)>.25:continue
   var v := pos[i]
   var key := Vector3i((v/scale_m).floor())
   if not bins.has(key):bins[key]=[v,v,Vector3.ZERO,Color(0,0,0,0),0]
   var bin: Array = bins[key]
   bin[0]=bin[0].min(v)
   bin[1]=bin[1].max(v)
   bin[2]+=v
   bin[3]+=colors[i]
   bin[4]+=1
  var idx := PackedInt32Array()
  var original_ids: PackedInt32Array=levels[order[tier]]
  for j in range(0,original_ids.size(),3):
   if absf(tags[original_ids[j]].y-.5)>.25:
    idx.append(original_ids[j]);idx.append(original_ids[j+1]);idx.append(original_ids[j+2])
  for cell in bins:
   var b: Array = bins[cell]
   if b[4]<3:continue
   var mean: Vector3 = b[2]/float(b[4])
   var center: Vector3 = mean.lerp((b[1]+b[0])*.5,.55)
   var ext: Vector3 = ((b[1]-b[0])*.59).max(Vector3.ONE*.105*scale_m)
   var col: Color = b[3]/float(b[4])
   col.a=0.
   var first := pos.size()
   var rot := float(posmod(hash(cell),1331)) * TAU/1331.
   var stretch := .85+float(posmod(hash(cell+Vector3i(19,-5,43)),29))*.01
   for j in 7:
    var q: Vector3
    if j==0:q=Vector3(.10,.96,.12)
    elif j==6:q=Vector3(-.10,-.79,-.08)
    else:
     var a := rot+TAU*(j-1)/5.
     q=Vector3(cos(a)*stretch,.13*sin(2.*a+rot),sin(a)/stretch)
    pos.append(center+ext*q)
    norm.append((q+Vector3(.05,.5,0)).normalized())
    var c := col*(1.12 if j==0 else (.72 if j==6 else .92+.11*q.x))
    c.a=0.
    colors.append(c)
    uv.append(Vector2.ZERO)
    tags.append(Vector2(.5,.5))
   for j in 5:
    var r := first+1+j
    var s := first+1+(j+1)%5
    idx.append(first);idx.append(r);idx.append(s)
    idx.append(first+6);idx.append(s);idx.append(r)
  levels[order[tier]]=idx
 arr[Mesh.ARRAY_VERTEX]=pos
 arr[Mesh.ARRAY_NORMAL]=norm
 arr[Mesh.ARRAY_COLOR]=colors
 arr[Mesh.ARRAY_TEX_UV]=uv
 arr[Mesh.ARRAY_TEX_UV2]=tags
