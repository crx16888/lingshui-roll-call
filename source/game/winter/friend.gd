extends Node3D
var parts={}
var gait=preload("res://winter/gait.gd").new()
var speech=Vector2.ZERO
var expression=0
var question=false
var expression_value=Vector3.ZERO
var lip_curve=.0
var blink_time=1.28
var blink_count=0
var blink_clock=.0
var dart=Vector2.ZERO
var fixation=.1
var peer=0
var seated=false
var posing=false
var wave=false
var relaxed=false
var height=.0
var elapsed=.0
var frozen=false
var physiognomy:ShaderMaterial
var hair:ShaderMaterial
var wind=.0
var lips=.0
var gesture=0
var attention=1.
var gaze=Vector2.ZERO
var phase=0.
var mood=.0
func joint(k,parent,at):
 var mesh=parts[k]
 if parent!="":mesh.reparent(parts[parent],false)
 mesh.position=at
func setup(models,id:int,sitting=false):
 peer=id;seated=sitting
 var cloth=models.base_mat.duplicate()
 if id in [0,5,6]:
  var pattern=cloth.get_shader_parameter("pattern")
  cloth.shader=preload("res://winter/outerwear.gdshader")
  cloth.set_shader_parameter("pattern",pattern)
 parts=models.instantiate("winter7" if sitting and id==0 else "winter"+str(id),self,cloth)
 if parts.has("hem"):joint("hem","coat",Vector3(0,.074,0))
 height=.531 if seated else .925
 joint("coat","",Vector3.UP*height)
 joint("face","coat",Vector3(0,.633 if id in [0,5,6] else .65,-.018))
 physiognomy=ShaderMaterial.new()
 physiognomy.shader=preload("res://winter/portrait.gdshader")
 physiognomy.set_shader_parameter("faces",{0:preload("res://winter/lin.png"),5:preload("res://winter/shen.png"),6:preload("res://winter/tang.png")}.get(id,preload("res://winter/portraits.png")))
 physiognomy.set_shader_parameter("complexion",Color(["efc0a8","d9a382","d99b7d","e4af91","e6ad90","e7b095","efb69d"][id]))
 parts.face.material_override=physiognomy
 hair=ShaderMaterial.new()
 hair.shader=preload("res://winter/strand.gdshader")
 joint("trim","face",Vector3.ZERO)
 parts.face.scale=Vector3([1.084,1.034,1.034,1.034,1.034,1.06,1.09][id],.942 if id in [0,5,6] else .976,1.)
 joint("hair","face",Vector3.ZERO)
 parts.hair.material_override=hair
 if parts.has("locks"):
  joint("locks","face",Vector3.ZERO)
  parts.locks.material_override=hair
 for j in [-1,1]:
  var s=str(j)
  joint("arm"+s,"coat",Vector3(j*[.164,.205,.198,.210,.185,.17,.162][peer],.439,0))
  joint("hand"+s,"arm"+s,Vector3.DOWN*.295)
  joint("leg"+s,"",Vector3([.084,.093,.09,.094,.089,.086,.082][peer]*j,height,0))
  joint("shin"+s,"leg"+s,Vector3.DOWN*.44)
  if seated:
   parts["leg"+s].rotation.x=1.49
   parts["shin"+s].rotation.x=-1.54
 scale=Vector3.ONE*([.987,1.042,.998,1.026,.954,1.038,.976][peer] if not sitting else 1.)
 models.contact(self,Vector3(0,.015,-.146 if seated else -.04),Vector2(.82,.79),.58)
 phase=peer*2.178+1.27
 elapsed=1.5*peer
 blink_time+=fmod(phase*.683,2.18)
 tick(.1,position+Vector3(0,1.4,-1.))
 return self
func tick(dt:float,at:Vector3,speaking=false,speed=0.):
 if frozen:return
 elapsed+=dt
 var t=elapsed
 var breath=sin(t*2.78)
 var turn=sin(t*.47+phase)*.63+.37*sin(t*.86+phase)
 var pulse=.5+.5*sin(4.33*t+phase)
 mood=lerpf(mood,1. if speaking else .0,1.-exp(-dt*6.))
 var nod=(.044*sin(7.47*t+phase)+.022*sin(t*4.87)-.022*pulse)*mood+.011*sin(2.06*t+phase)
 var woman=peer in [0,5,6] and not seated
 var signum=-1. if peer in [0,2,6] else 1.
 var shift=(.034 if woman else .006)*signum*(1.+.23*turn)
 if seated:shift=.0
 var q=to_local(at)-Vector3.UP*(height+.64)
 var glance=-atan2(q.x,-q.z)
 if absf(glance)>2.1 or q.length()>10.:glance=sin(t*.6)*.26
 var tracking=attention*(1.-.75*smoothstep(.1,1.2,speed))
 var yaw=clampf(glance*tracking+.081*turn+sin(t*.86)*.019,-.93,.93)
 var tilt=clampf(atan2(q.y,Vector2(q.x,q.z).length()),-.165,.17)*tracking
 var smile=clampf(sin(t*.86+phase)*.31+.49+mood*.24,0.,1.)
 var sway=sin(t*1.26)*.025
 var slant=.043*signum+.013*turn if woman else 0.
 parts.coat.position=Vector3(shift,height+breath*.0031,0.)
 parts.coat.rotation=Vector3(-.062 if seated else -.014+sway*.52+.013*mood,yaw*.24+.025*turn,sway*.59+slant+(.013*signum if posing else 0.))
 if parts.has("hem"):
  parts.hem.rotation=Vector3(.012+.018*wind*sin(t*1.9),-parts.coat.rotation.y*.55+.025*wind*sin(t*1.1),-parts.coat.rotation.z*.66+.017*sin(t*1.7)*wind)
 var f=parts.face
 f.rotation=f.rotation.lerp(Vector3(tilt*.77+nod+breath*.012+.019,yaw*.69,.041*smile-.02+slant*.42+.021*sin(t*1.68+phase)),1.-exp(-dt*8.1))
 var intent=Vector3(.07+.17*smile,.049*sin(t*.92+phase),.03)
 if speaking:intent=Vector3(.24+.27*pulse,.59 if question else .16+.18*turn,.12)
 elif speed>.08:intent=Vector3(.02,.05,.19)
 elif posing:
  intent=[Vector3(-.072+.105*smile,.03,.0),Vector3(.85,.18,.13),Vector3(-.435,-.34,.41),Vector3(1.,.23,.46)][expression]
 expression_value=expression_value.lerp(intent,1.-exp(-dt*9.6))
 var face_look=expression_value
 # Asymmetric close, hold, then relax. Each actor has a different blink cycle.
 blink_clock+=dt
 var blink=smoothstep(.0,.068,blink_clock-blink_time)*(1.-smoothstep(.095,.218,blink_clock-blink_time))
 if blink_clock>blink_time+.224:
  blink_clock=.0;blink_count+=1
  blink_time=.14 if (blink_count+peer)%6==0 else 2.86+1.25*sin(phase+blink_count*4.57)
 fixation-=dt
 if fixation<0.:
  fixation=.48+.835*absf(sin(t*2.16+phase))
  dart=Vector2(sin(t*5.147+phase)*.066,cos(t*3.41+phase)*.047)
 var local_eye=f.to_local(at)-Vector3(0.,.006,-.074)
 var eye_aim=Vector2(atan2(local_eye.x,-local_eye.z),atan2(local_eye.y,Vector2(local_eye.x,local_eye.z).length()))
 var follow=eye_aim.clamp(Vector2(-.32,-.18),Vector2(.32,.18))*tracking
 if absf(eye_aim.x)>1.47 or q.length()>10.:follow=Vector2.ZERO
 if posing and expression==2:follow+=Vector2(.175,-.103)
 gaze=gaze.lerp(follow+dart*(.42 if posing else 1.),1.-exp(-dt*24.))
 var mouth=speech.x if speaking else .64 if posing and expression==3 else .0
 lips=lerpf(lips,mouth,1.-exp(-dt*36.))
 lip_curve=lerpf(lip_curve,speech.y if speaking else .0,1.-exp(-dt*22.))
 physiognomy.set_shader_parameter("blink",0. if posing else blink)
 physiognomy.set_shader_parameter("glance",gaze)
 physiognomy.set_shader_parameter("detail",1. if peer in [0,5,6] else .0)
 physiognomy.set_shader_parameter("breath",lips)
 physiognomy.set_shader_parameter("smile",face_look.x)
 physiognomy.set_shader_parameter("brow",face_look.y)
 physiognomy.set_shader_parameter("focus",face_look.z)
 physiognomy.set_shader_parameter("round_lips",lip_curve)
 hair.set_shader_parameter("drape",f.basis.inverse()*Basis.from_scale(f.scale))
 hair.set_shader_parameter("sway",-.012*yaw+.005*sin(t*1.36))
 hair.set_shader_parameter("air",wind)
 for j in [-1,1]:
  var s=str(j)
  var arm=parts["arm"+s]
  var fore=parts["hand"+s]
  var lift=(wave or (posing and not relaxed and peer in [0,2])) and j==(-1 if peer==0 or posing else 1)
  arm.rotation=Vector3(.77 if seated else .87 if lift else -.073+breath*.031,0.,j*(.18 if seated else .96 if lift else .135))
  fore.rotation=Vector3(.92 if seated else 1.74 if lift else .37+.059*sin(t*2.),j*.47 if seated else .0,-j*.137)
  if woman and not lift:
   var lead=j==int(signum)
   arm.rotation=Vector3((-.161 if lead else -.066)+.029*breath+.018*turn,-.084*j,j*(.183 if lead else .169)-slant)
   fore.rotation=Vector3((.417 if lead else .295)+.039*sin(t*1.8+phase),-j*.19,-.077*j)
   var amount=mood*(.4+.36*pulse+.24*sin(t*2.5))
   if lead and gesture==1:amount=.96+breath*.04
   elif lead and gesture==0 and posing and peer!=6:amount=.21+.095*turn
   if lead:
    arm.rotation.x+=.33*amount
    arm.rotation.z+=.091*j*amount
    fore.rotation.x+=.89*amount
    fore.rotation.z-=.35*j*amount
    fore.rotation.y+=.43*j*amount
   if gesture==2:
    arm.rotation.x=-.32+.018*turn
    fore.rotation.x=.47
    fore.rotation.z=.04*j
    fore.rotation.y=.11*j
   if not lead and peer==6 and gesture==0:
    arm.rotation.x+=.3;fore.rotation=Vector3(1.44,1.15*j,-.3*j)
   if not lead and peer==5 and gesture==0:
    arm.rotation.x-=.02;arm.rotation.z+=.012*j;fore.rotation.z-=.046*j

  if lift:
   arm.rotation=Vector3(.902,-.29*j,.222*j)
   fore.rotation=Vector3(3.014,-1.374*j,(-1.126+.14*sin(t*6.7))*j)
  if seated:
   arm.rotation=Vector3(1.2,.528*j,.717*j) if peer==0 else Vector3(1.162,.575*j,.725*j)
   fore.rotation=Vector3(.585,1.739*j,.441*j) if peer==0 else Vector3(.566,1.803*j,.464*j)
  if not seated:
   parts["leg"+s].rotation.x=0.
   parts["shin"+s].rotation.x=0.
   if woman:
    var leg=parts["leg"+s];var calf=parts["shin"+s]
    var loose=j!=int(signum)
    leg.position.x=j*[.084,.093,.09,.094,.089,.086,.082][peer]+shift
    leg.rotation.z=(.047 if loose else -.012)*signum
    leg.rotation.y=-j*(.19 if loose else .062)
    if loose:
     leg.rotation.x+=(.105+.01*turn)*(1.-clampf(speed*.37,.0,1.))
     calf.rotation.x-=(.095+.01*turn)*(1.-clampf(speed*.37,.0,1.))
     leg.position.z=-.018
     leg.position.y=height-.006
    else:
     leg.rotation.x-=.025;calf.rotation.x+=.025
     leg.position.z=.028
 gait.apply(self,dt,speed)
