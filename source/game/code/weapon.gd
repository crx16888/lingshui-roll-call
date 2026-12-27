extends Node3D
var rounds=0
var weapons=[]
var parts=[]
var materials=[]
var flash:MeshInstance3D
var flash_mat:ShaderMaterial
var loose:MeshInstance3D
var pump_time=2.
var shove=.0
var light:OmniLight3D
var socket:Node3D
var timer:=0.
var sway=Vector2.ZERO
var step_time:=0.
var kick:=0.
var aim:=0.
var equip:=0.
var index:=0
var empty:=false
var muzzle_time:=0.
var rushing:=0.
var max_recoil:=1.
var sink:=0.
var landing:=0.
var dry:=false
var visibility_weight:=1.
func build(models):
 scale=Vector3.ONE*.31
 for name in ["sidearm","scatter","compact"]:
  var gun=Node3D.new()
  add_child(gun)
  var mat=models.base_mat.duplicate()
  mat.set_shader_parameter("is_weapon",true)
  materials.append(mat)
  var mp=models.instantiate(name,gun,mat)
  for inst in mp.values():inst.layers=2
  parts.append(mp)
  weapons.append(gun)
  gun.visible=weapons.size()==1
 socket=Node3D.new()
 add_child(socket)
 flash=MeshInstance3D.new()
 var flare=QuadMesh.new()
 loose=MeshInstance3D.new()
 loose.mesh=models.bank("hull")["shell"]
 loose.material_override=materials[1]
 loose.layers=2
 loose.visible=false
 loose.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 weapons[1].add_child(loose)
 flash_mat=ShaderMaterial.new()
 flash_mat.shader=preload("res://shaders/combustion.gdshader")
 flare.size=Vector2.ONE
 flare.material=flash_mat
 flash.mesh=flare
 flash.layers=2
 flash.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 socket.add_child(flash)
 flash.visible=false
 light=OmniLight3D.new()
 light.light_color=Color("ffaf59")
 light.position=Vector3(.0,.14,-1.3)
 light.omni_range=6.0
 light.light_energy=0.
 light.visible=false
 add_child(light)
func select(k):
 index=k
 kick=0.
 shove=.0;pump_time=2.
 muzzle_time=0.;flash.visible=false;light.visible=false
 aim=0.
 equip=1.
 for j in weapons.size():
  weapons[j].visible=(j==index)
  materials[j].set_shader_parameter("heat",0.)
func fire():
 kick=1.
 pump_time=.0
 flash_mat.set_shader_parameter("jitter",fmod(timer*17.,6.28))
 muzzle_time=.067
func update(dt,walking,sprint,ads,reload_progress,interacting,quiet=false):
 timer+=dt
 pump_time+=dt
 shove=maxf(.0,shove-dt)
 var vm=weapons[index]
 var mp=parts[index]
 var long=index==1
 var fast=index==2
 step_time+=dt*(11. if sprint else 8.)*walking
 sway=sway.lerp(Vector2.ZERO,1.-exp(-dt*9.5))
 equip=move_toward(equip,0.,dt*3.2)
 kick=move_toward(kick,0.,dt*(3.55 if long else 10.87 if fast else 6.6))
 landing=lerpf(landing,0.,1.-exp(-dt*9.))
 rushing=move_toward(rushing,1. if sprint else 0.,dt*6.)
 sink=move_toward(sink,1.0 if interacting else 0.,dt*6.)
 var reloading=reload_progress>=0.
 var r=maxf(0.,reload_progress)
 aim=move_toward(aim,1. if ads and not sprint and not interacting and not reloading else 0.,dt*(4.65 if long else 6.85))
 var t=smoothstep(.0,1.,aim)
 var rest=Vector3(.155,-.159,-.224) if long else Vector3(.138,-.146,-.306)
 var target=Vector3(0,-.074,-.221) if long else Vector3(0,-.039,-.224)
 if fast:
  rest=Vector3(.168,-.185,-.249)
  target=Vector3(.0,-.099,-.227)
 var curve=kick*kick*max_recoil*(.446 if fast else 1.)
 var breath=sin(timer*2.3)*.0024
 var walk=Vector3(.011*sin(step_time*.5),.009*cos(step_time),.008*sin(step_time))*walking*(1.+.54*rushing)
 var bob=Vector3(sway.x*.00019+breath*.47,-sway.y*.00015+breath,0.)+walk
 vm.position=rest.lerp(target,t)+bob*lerpf(1.,.12,t)+Vector3(-.033*rushing,.015*curve-.051*rushing-.116*equip-.105*sink+landing,curve*(.051 if long else .033)+.048*equip)
 vm.rotation_degrees=Vector3(1.56,6.3,-2.3)*(1.-t)+Vector3(curve*(9.9 if long else 7.5),-curve*1.58,curve*3.8)+Vector3(-13.,21.,12.)*rushing+Vector3(-19.,16.,24.)*equip+Vector3(-16.,5.,4.)*sink
 var bash=sin(PI*pow(clampf(1.-shove/.35,.0,1.),.68))
 vm.position+=Vector3(-.115,.041,-.134)*bash
 vm.rotation_degrees+=Vector3(13.,-22.,18.)*bash
 var cycle=sin(r*PI)
 if fast:
  var drop=smoothstep(.108,.32,r)*(1.-smoothstep(.42,.59,r))
  var hold=smoothstep(.021,.14,r)*(1.-smoothstep(.751,1.,r))
  var clear=smoothstep(.579,.712,r)*(1.-smoothstep(.733,.891,r))
  var pull=smoothstep(.673,.749,r)*(1.-smoothstep(.761,.824,r))
  vm.rotation_degrees+=Vector3(8.,-13.,-37.)*cycle+Vector3(3.,3.,6.)*clear
  vm.position+=Vector3(-.038,.012,.011)*cycle+Vector3(.0,.0,.027)*pull
  mp.mag.position=Vector3(-.006,-.234,.03)*drop
  mp.slide.position.z=maxf(pull,minf(1.,curve*2.13))*.073
  mp.left.position=Vector3(-.026,-.043,.195)*hold+Vector3(-.003,-.216,.054)*drop+Vector3(-.086,.108,.102)*clear
  mp.reticle.visible=aim>.53
  for i in 6:mp["level"+str(i)].visible=rounds>4*i and (not reloading or r<.13 or r>.59)
 elif not long:
  vm.rotation_degrees+=Vector3(18.,-20.,-35.)*cycle
  vm.position+=Vector3(-.02,-.012,.025)*cycle
  mp.mag.position=Vector3(.025,-.28,.058)*smoothstep(.08,.32,r)*(1.-smoothstep(.44,.62,r))
  mp.left.position=Vector3(-.052,-.206,.065)*sin(PI*clampf(r*1.53,0.,1.))+Vector3(-.048,.071,-.071)*sin(PI*clampf((r-.66)*3.22,0.,1.))
  mp.slide.position.z=.038*maxf(curve,(1. if empty and r<.77 else sin(PI*clampf((r-.69)*5.,0.,1.))))
 else:
  var pump=smoothstep(.103,.227,pump_time)*(1.-smoothstep(.289,.47,pump_time))
  vm.rotation_degrees+=Vector3(9.,-12.,41.)*cycle
  vm.position+=Vector3(-.016,.018,.032)*cycle
  mp.pump.position.z=pump*.118
  mp.slide.position.z=pump*.078
  var insert=smoothstep(.021,.41,r)*(1.-smoothstep(.65,1.,r))
  var lift=smoothstep(.28,.59,r)*(1.-smoothstep(.58,.86,r))
  mp.left.position=Vector3(.013,-.091,.294)*insert+Vector3(.005,.098,-.086)*lift+Vector3(0,0,pump*.118)
  loose.visible=r>.17 and r<.63
  loose.rotation.x=-PI*.5
  loose.position=Vector3(-.012,-.235,-.102).lerp(Vector3(.0,-.041,-.18),smoothstep(.12,.62,r))
 socket.transform=vm.transform
 socket.position=vm.transform*(Vector3(0,.009,-.774) if long else Vector3(0,.0,-.588) if fast else Vector3(0,.012,-.295))
 muzzle_time=maxf(0.,muzzle_time-dt)
 var flash_level=muzzle_time/.067*(.16 if quiet else .72 if fast else 1.)
 flash.visible=flash_level>0.
 flash_mat.set_shader_parameter("pulse",flash_level)
 flash_mat.set_shader_parameter("width",(.213 if long else .133)*(.56+flash_level*.44))
 light.visible=flash.visible
 light.light_energy=flash_level*3.3
 materials[index].set_shader_parameter("heat",flash_level)
