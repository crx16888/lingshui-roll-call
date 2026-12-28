extends Node3D
var parts={}
var acting=preload("res://winter/performance.gd").new()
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
var candid=false
var inflection=.0
var brow_follow=.0
var head_motion=Vector2.ZERO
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
 physiognomy.set_shader_parameter("complexion",Color(["efc0a8","cca08d","c19179","cca18d","d39e8a","efbea3","efb69d"][id]))
 parts.face.material_override=physiognomy
 if parts.has("neck"):
  joint("neck","coat",Vector3.ZERO)
  parts.neck.material_override=physiognomy
 physiognomy.set_shader_parameter("iris_uv",{0:Vector4(452.,546.,820.,545.),5:Vector4(450.,507.,797.,503.),6:Vector4(486.,553.,832.,550.)}.get(id,Vector4.ZERO)/1254.)
 if id in [1,2,3,4]:
  var eyes=[Vector4(712.35,224.56,826.67,224.33),Vector4(201.79,722.84,322.58,723.16),Vector4(721.85,730.57,839.23,730.81),Vector4(204.17,1242.1,320.15,1242.16)]
  physiognomy.set_shader_parameter("iris_uv",eyes[id-1]/Vector4(1024.,1536.,1024.,1536.))
  physiognomy.set_shader_parameter("sheet",1.)
 physiognomy.set_shader_parameter("lin",1. if id==0 else 0.)
 physiognomy.set_shader_parameter("hero",1. if id==5 else 0.)
 hair=ShaderMaterial.new()
 hair.shader=preload("res://winter/strand.gdshader")
 joint("trim","face",Vector3.ZERO)
 parts.face.scale=Vector3([1.011,1.034,1.034,1.034,1.034,.998,1.021][id],[.985,.976,.976,.976,.976,.982,.984][id],1.)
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
var fitted:MeshInstance3D
var in_dress=false
var wardrobe_layers={}
func costume(models,show:bool):
 if peer!=5 or in_dress==show:return
 if show and not fitted:
  var cloth=ShaderMaterial.new()
  cloth.shader=preload("res://winter/silk.gdshader")
  fitted=models.instantiate("winter_dress",self,cloth).robe
  for key in parts:
   if key not in ["face","trim","hair","locks","neck"]:
    wardrobe_layers[key]=parts[key].layers
 in_dress=show
 fitted.visible=show
 for key in wardrobe_layers:parts[key].layers=0 if show else wardrobe_layers[key]
 physiognomy.set_shader_parameter("fitted",1. if show else 0.)

func tick(dt:float,at:Vector3,speaking=false,speed=0.):
 if frozen:return
 elapsed+=dt
 var t=elapsed
 var breath=sin(t*2.78)
 var turn=sin(t*.47+phase)*.63+.37*sin(t*.86+phase)
 var pulse=.5+.5*sin(4.33*t+phase)
 mood=lerpf(mood,1. if speaking else .0,1.-exp(-dt*6.))
 # Eyes acquire a new target first. Brow, neck and upper body follow
 # with separate time constants, including small listening pauses.
 inflection=lerpf(inflection,speech.x if speaking else .0,1.-exp(-dt*10.5))
 brow_follow=lerpf(brow_follow,inflection,1.-exp(-dt*5.4))
 var accent=inflection-brow_follow
 var nod=.014*sin(2.06*t+phase)+.092*accent+.021*mood*sin(5.27*t+phase)
 var listening=sin(.83*t+phase)*.53+sin(1.34*t+.73*phase)*.29+sin(.44*t)*.18
 var woman=peer in [0,5,6] and not seated
 var signum=-1. if peer in [0,2,6] else 1.
 var shift=(.03 if woman else .006)*signum*(1.+.23*turn)
 if seated:shift=.0
 var q=to_local(at)-Vector3.UP*(height+.64)
 var glance=-atan2(q.x,-q.z)
 if absf(glance)>2.1 or q.length()>10.:glance=sin(t*.6)*.26
 var tracking=attention*(1.-.75*smoothstep(.1,1.2,speed))
 var yaw=clampf(glance*tracking+.081*turn+sin(t*.86)*.019,-.93,.93)
 var tilt=clampf(atan2(q.y,Vector2(q.x,q.z).length()),-.165,.17)*tracking
 var smile=clampf(sin(t*.86+phase)*.31+.49+mood*.24,0.,1.)
 var sway=sin(t*1.26)*.025
 var slant=.02*signum+.016*turn if woman else 0.
 parts.coat.position=Vector3(shift,height+breath*.0031,0.)
 parts.coat.rotation=Vector3(-.062 if seated else -.014+sway*.52+.013*mood,yaw*.24+.025*turn,sway*.59+slant+(.013*signum if posing else 0.))
 if parts.has("hem"):
  parts.hem.rotation=Vector3(.012+.018*wind*sin(t*1.9),-parts.coat.rotation.y*.55+.025*wind*sin(t*1.1),-parts.coat.rotation.z*.66+.017*sin(t*1.7)*wind)
 if in_dress:
  parts.coat.position=Vector3(0.,.927+breath*.0023,.018)
  parts.coat.rotation=Vector3.ZERO
  fitted.material_override.set_shader_parameter("pulse",breath)
 var f=parts.face
 var quiet=1.-smoothstep(.06,.86,speed)
 var tilt_goal=Vector2(tilt*.77+nod+breath*.012+.019,yaw*.69)
 if candid:
  tilt_goal+=quiet*Vector2(listening*.036-.012,.057*turn+dart.x*.266)
 var captured=peer in [0,5,6]
 if captured:
  acting.advance(self,dt,speaking,speed)
  if posing and acting.reaction>=.0:
   tilt_goal+=Vector2(acting.gaze.y*.29,-acting.gaze.x*.58)
   if peer==5:tilt_goal.x-=.047*acting.cheeks
 var settling=1.-exp(-dt*7.84)
 head_motion=head_motion.lerp(tilt_goal,settling)
 var lean=.041*smile-.02+slant*.42+.017*sin(t*1.68+phase)+.022*listening*quiet
 if posing and acting.reaction>=.0:lean+=acting.cheeks*.044
 if peer==5 and posing:
  # A small incline towards the listener with a lag behind the eyes.
  lean+=.027+.054*acting.cheeks+.027*brow_follow
 f.rotation=f.rotation.lerp(Vector3(head_motion.x,head_motion.y,lean),1.-exp(-dt*14.2))
 var intent=Vector3(.07+.17*smile,.049*sin(t*.92+phase),.03)
 if speaking:intent=Vector3(.104+.19*smile+.07*inflection,(.47 if question else .07)+.31*brow_follow+.19*accent,.067)
 elif speed>.08:intent=Vector3(.02,.05,.19)
 elif posing:
  intent=[Vector3(-.072+.105*smile,.03,.0),Vector3(.773,.134,.153),Vector3(-.334,-.212,.331),Vector3(.96,.186,.355)][expression]
 if candid and not speaking and posing:
  intent+=Vector3(.117*listening,.133*turn,.036*(1.+listening))
 expression_value=expression_value.lerp(intent,1.-exp(-dt*(7.2 if speaking else 5.8)))
 var face_look=expression_value
 if captured:face_look=Vector3(acting.smile,acting.brows,acting.focus)
 # Asymmetric close, hold, then relax. Each actor has a different blink cycle.
 blink_clock+=dt
 var blink=smoothstep(.0,.068,blink_clock-blink_time)*(1.-smoothstep(.095,.218,blink_clock-blink_time))
 if blink_clock>blink_time+.224:
  blink_clock=.0;blink_count+=1
  blink_time=.14 if (blink_count+peer)%6==0 else 2.86+1.25*sin(phase+blink_count*4.57)
 fixation-=dt
 if fixation<0.:
  fixation=.48+.835*absf(sin(t*2.16+phase))
  dart=Vector2(sin(t*5.147+phase)*.038,cos(t*3.41+phase)*.029)
  # A short glance away breaks prolonged eye contact, then refocus.
  if candid and not speaking and sin(t*2.68+phase)>.701:
   fixation=.21+.23*absf(sin(t+phase))
   dart+=Vector2(.158*sin(t*1.06+phase),-.092)
 var local_eye=f.to_local(at)-Vector3(0.,.006,-.074)
 var eye_aim=Vector2(atan2(local_eye.x,-local_eye.z),atan2(local_eye.y,Vector2(local_eye.x,local_eye.z).length()))
 # Eye contact precedes a turn of the head. Let a portrait sitter look
 # back into the lens while the shoulders are still in three-quarter view.
 var eye_contact=tracking
 if posing and candid and gesture!=1:
  eye_contact=lerpf(tracking,.94,1.-smoothstep(.24,1.04,absf(eye_aim.x)))
 var follow=eye_aim.clamp(Vector2(-.32,-.18),Vector2(.32,.18))*eye_contact
 if absf(eye_aim.x)>1.47 or q.length()>10.:follow=Vector2.ZERO
 if posing and expression==2 and not captured:follow+=Vector2(.175,-.103)
 var fixation_offset=dart*(.42 if posing and not candid else 1.)
 if captured:
  fixation_offset=acting.gaze+dart*.147
  if acting.reaction>=.0:fixation_offset+=acting.gaze*(.15 if peer==5 else .34)
 var convergence=clampf(.0308/maxf(.42,-local_eye.z),.0,.052)*eye_contact*(1.-smoothstep(.6,1.22,absf(eye_aim.x)))
 acting.convergence=lerpf(acting.convergence,convergence,1.-exp(-dt*18.))
 var aim=(follow+fixation_offset).clamp(Vector2(-.347,-.211),Vector2(.347,.192))
 gaze=gaze.lerp(aim,1.-exp(-dt*27.))
 var mouth=speech.x*.81 if speaking else .535+.056*smile if posing and expression==3 else .0
 if captured:
  blink=acting.blink
  mouth=acting.mouth
 physiognomy.set_shader_parameter("cheeks",acting.cheeks if captured else clampf((face_look.x-.08)*.88,.0,.87))
 physiognomy.set_shader_parameter("convergence",acting.convergence)
 physiognomy.set_shader_parameter("lid_split",acting.split)
 physiognomy.set_shader_parameter("lip_shape",acting.lip_shape)
 lips=lerpf(lips,mouth,1.-exp(-dt*31.))
 lip_curve=lerpf(lip_curve,speech.y if speaking else .0,1.-exp(-dt*22.))
 if speaking and peer==5 and acting.diction.active:
  # Hold the seal even when the preceding vowel is still decaying.
  lips*=1.-acting.diction.seal
  lip_curve*=1.-acting.diction.seal
 physiognomy.set_shader_parameter("blink",0. if posing and not candid else blink)
 physiognomy.set_shader_parameter("glance",gaze)
 physiognomy.set_shader_parameter("detail",1. if peer in [0,5,6] else .91)
 physiognomy.set_shader_parameter("breath",lips)
 physiognomy.set_shader_parameter("asymmetry",acting.side*quiet if captured else (.61*sin(phase)+.39*listening)*quiet)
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
 hair.set_shader_parameter("arm_lift",Vector2(smoothstep(.11,.91,parts["arm-1"].rotation.x),smoothstep(.11,.91,parts["arm1"].rotation.x)))
 if parts.has("neck"):
  physiognomy.set_shader_parameter("throat",f.basis.orthonormalized())
  physiognomy.set_shader_parameter("pulse",breath*.39+lips*.61)
