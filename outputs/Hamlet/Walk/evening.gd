extends Node
var dusk=false
var allow_glow=true
var keylight
var env
var shaders=[]
var lamps=[]
var lanterns=[]
func lantern(pos,range_m,power):
 var light=OmniLight3D.new()
 add_child(light)
 light.position=pos
 light.omni_range=range_m
 light.light_energy=power
 light.light_color=Color("ffb15e")
 light.omni_attenuation=1.39
 light.visible=false
 light.distance_fade_enabled=true
 light.distance_fade_begin=46
 light.distance_fade_length=23
 lamps.append(light)
func track(material):
 shaders.append(material)
func glass(material):
 lanterns.append(material)
func setup(sun,e,homes):
 keylight=sun
 env=e
 for home in homes:
  var extra=2.12 if home[9]==8 else .95
  lantern(Vector3(home[1],2.36,home[2]+home[3]*(home[5]+extra)),4.1,2.34)
 lantern(Vector3(-59.41,7.57,-11.68),2.55,1.23)
 for x in [-12,0,12]:lantern(Vector3(x,2.18,4.88),5.3,3.34)
 for i in range(10):
  var z=18.4+i*7.22
  var ht=3.24-(z-51.)*(z-51.)/432.
  for side in [-1,1]:
   lantern(Vector3(2.21*side,ht+2.21,z),5.68,2.91)
 for x in [44.47,52.87,61.27]:lantern(Vector3(x,1.89,13.51),4.3,1.65)
 for z in [5.1,9.77]:lantern(Vector3(62.82,2.31,z),4.4,2.92)
 for bank in [0,102]:
  for x in [-41.85,-29.85,-17.85,17.85,41.85]:
   lantern(Vector3(x,2.06,bank+(5.06 if bank==0 else -5.06)),3.71,2.54)
func change(enabled):
 dusk=enabled
 keylight.light_energy=.34 if dusk else 1.24
 keylight.light_color=Color("94bbff" if dusk else "fff1d5")
 keylight.rotation_degrees=Vector3(-34,65,0) if dusk else Vector3(-46,-54,0)
 env.fog_light_color=Color("526497" if dusk else "79b5e2")
 env.ambient_light_color=Color("8cadf4" if dusk else "ffecd4")
 env.ambient_light_energy=.23 if dusk else .35
 env.adjustment_saturation=1.07 if dusk else 1.18
 env.glow_enabled=dusk and allow_glow
 env.glow_intensity=.53
 env.glow_bloom=.024
 for mat in shaders:mat.set_shader_parameter("dusk",enabled)
 for mat in lanterns:
  mat.emission=Color("ff863b")
  mat.emission_energy_multiplier=1.31
  mat.emission_enabled=dusk
 for light in lamps:light.visible=dusk


