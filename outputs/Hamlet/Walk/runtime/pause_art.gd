extends Control
func _draw():
 var bg=StyleBoxFlat.new()
 bg.bg_color=Color("173c38")
 bg.corner_radius_top_left=12
 bg.corner_radius_bottom_left=12
 draw_style_box(bg,Rect2(Vector2.ZERO,size))
 for j in 16:
  var points=PackedVector2Array()
  for i in 69:points.append(Vector2(i*4,103.+j*6.+17.*sin(i*.082+j*.05)+7.*cos(i*.15)))
  draw_polyline(points,Color("e5cf8920"),1.,true)
 draw_circle(Vector2(202,397),27.,Color("f1cd87"),true,-1.,true)
 for k in 3:
  var p=PackedVector2Array([Vector2(0,491)])
  for i in 137:
   var u=i*.046
   p.append(Vector2(2*i,407+k*23+sin(u*1.26+k*2.)*23+cos(u*3.2-k)*6+cos(u*8.)*1.8))
  p.append(Vector2(272,491))
  draw_colored_polygon(p,[Color("648874"),Color("416c5d"),Color("244e48")][k])
 for i in 6:
  draw_line(Vector2(0,487+i),Vector2(272,487+i),Color("b8c6a0",.16-i*.021))
 for j in 3:
  var x=54.+j*14
  var y=402.+abs(j-1)*15
  draw_line(Vector2(x,476),Vector2(x,y),INK,2.)
  for k in 6:
   var w=4.+k*1.7
   var h=y+7*k
   draw_colored_polygon(PackedVector2Array([Vector2(x,h),Vector2(x-w,h+15),Vector2(x+w,h+15)]),INK)
const INK=Color("193e38")

