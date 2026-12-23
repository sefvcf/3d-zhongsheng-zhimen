extends RefCounted
# A complete day takes 48 minutes of active exploration.
var time=9.0
var rain=0.
var last_rain=-1
var sun
var env
var night=0.
var mist=0.
var delay=0.
var last_sky=-1

func bind(light,environment,clock):
	sun=light
	env=environment
	time=clock
	update(0.,0.)

func update(dt,altitude,at=Vector3.ZERO):
	time=fposmod(time+dt/120.,24.)
	delay-=dt
	if delay>0:return
	delay=.2
	var elevation=sin((time-6.)*PI/12.)
	night=1.-smoothstep(-.18,.19,elevation)
	var orange=1.-smoothstep(.04,.38,absf(elevation))
	var valley=1.-smoothstep(24.,130.,altitude)
	mist=valley*smoothstep(4.5,6.5,time)*(1.-smoothstep(6.5,9.,time))
	var warmth=orange*(1.-night)
	sun.light_color=Color("ffedcc").lerp(Color("ffa373"),warmth).lerp(Color("98baff"),night)
	sun.light_energy=lerpf(.31,1.46,1.-night)*(1.-.25*mist)
	sun.rotation_degrees=Vector3(-20.-27.*absf(elevation),-128.-(time-9.)*15.,0.)
	env.ambient_light_color=Color("e0edff").lerp(Color("879ad9"),night)
	env.fog_light_color=Color("a5cce6").lerp(Color("efb098"),warmth).lerp(Color("4c5580"),night)
	env.fog_density=.00058+.0022*mist+.0003*night
	rain=preload("res://runtime/showers.gd").strength(time,at)
	sun.light_energy*=1.-rain*.54
	env.fog_density+=rain*.0018
	env.fog_light_color=env.fog_light_color.lerp(Color("8498a9"),rain*.68)
	var amount=roundi(rain*40.)
	if amount!=last_rain:
		last_rain=amount
		env.sky.sky_material.set_shader_parameter("cloud_cover",amount*.025)
	var level=roundi(night*100.)
	if level!=last_sky:
		last_sky=level
		env.sky.sky_material.set_shader_parameter("night_mix",level*.01)

func skip():
	time=fposmod(time+3.,24.)
	delay=0.
	return "%02d:%02d"%[int(time),int(fmod(time,1.)*60.)]

