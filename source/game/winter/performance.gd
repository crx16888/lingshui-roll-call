extends RefCounted
# Separate time bases keep actual speech timing independent of the actor's
# gaze and the time it takes to settle into a photographed expression.
const Capture=preload("res://winter/face_samples.gd")
var state=-1
var phase=.0
var eye_time=.0
var speech_time=.0
var diction=preload("res://winter/shen_diction.gd").new()
var was_speaking=false
var reaction=-1.
var cheeks=.0
var side=.0
var brows=.0
var focus=.0
var smile=.0
var mouth=.0
var gaze=Vector2.ZERO
var blink=.0
var split=.0
var lip_shape=Vector3.ZERO
var convergence=.0
var clip=""
var cycle=0

var quiet_take=false

func replay(quiet=false):
 quiet_take=quiet
 reaction=.0
 state=-1

func reset():
 reaction=-1.
 state=-1
 phase=.0

func advance(a,dt:float,speaking:bool,speed:float):
 var hero=a.peer==5
 var portrait=a.posing and speed<.03
 var moving=smoothstep(.05,1.2,speed)
 var requested=a.expression if portrait else 0
 if speaking or not a.candid or not portrait:reaction=-1.
 if reaction>=.0:
  reaction+=dt
  if reaction>=6.3:reset()
 if state!=requested:
  state=requested
  phase=.0
 var rate=1. if hero else .937 if a.peer==6 else 1.09
 phase+=dt*rate
 if speaking!=was_speaking:speech_time=.0
 was_speaking=speaking
 if speaking:speech_time+=dt
 eye_time+=dt*rate
 var seconds=phase
 var weight=1.
 clip=["rest","soft","look","laugh"][requested]
 var still=portrait and not a.candid
 if reaction>=.0:
  # A glance, smile, short laugh and return, with no loop at the peak.
  var boundary=1.46
  var look=Capture.sample("look",minf(2.57,reaction*1.16))
  gaze=look.gaze*.685*(1.-smoothstep(1.22,2.26,reaction))
  if reaction<boundary:
   clip="rest";seconds=reaction
  elif quiet_take:
   # The entry shot stays with the closed-lip take. Let the smile
   # settle instead of cutting straight from rest into an open laugh.
   clip="smile";seconds=minf(2.36,(reaction-boundary)*1.36)
   weight=.95*(1.-smoothstep(3.95,6.04,reaction))
  elif reaction<4.14:
   clip="smile";seconds=(reaction-boundary)*.94
  else:
   clip="laugh";seconds=.53+(reaction-4.14)*1.61
  if not quiet_take:weight=1.-smoothstep(5.87,6.26,reaction)
 elif speaking:
  clip="speech";seconds=fmod(speech_time,Capture.duration("speech"))
 elif requested==1:
  # Settle near the recorded peak without sampling an exaggerated blink.
  seconds=minf(phase,1.03)+.108*sin(maxf(0.,phase-1.03)*2.)
 elif requested==2:
  seconds=minf(phase,1.03)
 elif requested==3:
  seconds=minf(phase,1.65)+.212*sin(maxf(0.,phase-1.65)*1.77)
 else:
  seconds=fmod(phase+fmod(a.phase,2.15),Capture.duration("rest"))
 if still and not speaking:seconds=[.1,1.03,1.,1.53][requested]
 var sample=Capture.sample(clip,seconds)
 var eyes=Capture.sample("rest",fmod(eye_time+a.peer*.71,4.4))
 var voice=.0
 var target=.0
 var cheek=.0
 var asym=.0
 var lift=.0
 var tight=.0
 var bias=.076 if hero else -.027 if a.peer==0 else .006
 var shape=Vector3.ZERO
 var close=.0
 var delta=.0
 if speaking:
  # ROM is not the voice actor. Only borrow muscle coordination, never
  # insert motion on a stop consonant or during a subtitle pause.
  voice=a.speech.x*(.827+.133*sample.jaw)
  target=bias+.076+.074*sample.dimple+.044*a.brow_follow
  lift=(.295 if a.question else .024)+.225*a.brow_follow+.168*sample.brow
  cheek=.066+.077*sample.upper
  shape=Vector3(sample.upper,sample.lower,sample.press)*a.speech.x
  tight=.047
  if hero and diction.active:
   # Let the brow lead a stressed syllable. Keep warmth through a pause
   # while the captured upper/lower lip movement yields to the closure.
   var beat=diction.accent
   var warmth=diction.warmth
   target+=warmth*(.76+.24*beat)+.026*diction.pause-.094*diction.seal
   lift=lift*(1.-.59*diction.pause)+.173*beat
   cheek+=maxf(.0,warmth)*(.68+.19*diction.pause)
   tight+=.04*beat+.15*maxf(.0,warmth)
   asym=.104*warmth+.051*beat
   shape.z=maxf(shape.z,.737*diction.seal)
 elif clip=="laugh" or clip=="smile" or clip=="soft":
  target=bias*.52+sample.smile*(1.11 if hero and clip=="soft" else .992 if hero else .87)
  cheek=clampf(.74*sample.cheek+.41*sample.smile+.102*sample.squint,.0,.95)
  lift=.052+.325*sample.brow
  voice=maxf(.0,(sample.jaw-.052)*.86)
  if clip=="laugh":
   voice=maxf(voice,.56*sample.smile+.13*sample.lower)
   if hero:voice*=.84
  else:voice*=.12 if hero else .18
  tight=.167*sample.squint
  asym=sample.asymmetry*.68
  shape=Vector3(sample.upper,sample.lower,sample.press)*.79
 elif clip=="look":
  target=-.112+bias
  lift=-.124
  tight=.194
 else:
  var listening=.5+.5*sin(a.elapsed*1.16+a.phase)
  target=bias+.045+.047*listening+.205*sample.smile
  cheek=.044+.029*listening+.4*sample.cheek
  lift=.025+.185*sample.brow
  voice=.5*sample.jaw
  tight=.11*sample.squint
  asym=.29*sample.asymmetry
 if hero and not speaking:
  # Roll the cheek ahead of the mouth. A small unilateral dimple
  # persists as the corners soften, especially in the closing shot.
  if clip in ["smile","soft","laugh"]:
   target*=.9
   cheek=clampf(cheek+.115*target,.0,.94)
   asym+=.13*cheek
  elif clip=="rest":target+=.033
 if reaction<.0:
  gaze=eyes.gaze*.48
  if clip=="look":gaze+=sample.gaze*.48
  elif speaking:gaze+=sample.gaze*.41
  elif clip=="soft" or clip=="laugh":gaze+=sample.gaze*.29
  # A short excursion away from the lens every few seconds.
  if a.candid and requested==0 and not speaking:
   var p=fmod(eye_time+float(a.peer%3)*.38,7.23)
   if p>4.74:gaze+=Capture.sample("look",p-4.74).gaze*.327*(1.-smoothstep(6.82,7.23,p))
 if not still:
  if reaction>=.0:
   var lid=Capture.sample("look",reaction*1.14) if reaction<2.25 else sample
   close=lid.blink;delta=(lid.blink_r-lid.blink_l)*.5
  else:
   var p=fmod(eye_time+a.peer*.71,4.4)
   var lid=Capture.sample("blink",maxf(.0,p-2.53))
   close=lid.blink;delta=(lid.blink_r-lid.blink_l)*.5
   if not portrait and moving>.1:close=maxf(close,eyes.blink)
 var smooth=1.-exp(-dt*12.6)
 var fast=1.-exp(-dt*23.)
 var amount=(1.-moving*.79)*weight
 # Preserve the captured timing. Soften the release under the eyes and
 # give each sitter a favoured corner only during the onset of a smile.
 var goal=clampf(target*amount,-.31,.945)
 var onset=clampf(goal-smile,0.,.42)
 var lead=-.55 if a.peer==0 else .78 if hero else -.34
 smile=lerpf(smile,goal,smooth)
 var cheek_rate=10.4 if cheek*amount>cheeks else 6.8
 cheeks=lerpf(cheeks,cheek*amount,1.-exp(-dt*cheek_rate))
 side=lerpf(side,(asym+lead*onset)*amount,smooth)
 brows=lerpf(brows,lift*amount,smooth)
 focus=lerpf(focus,tight+.11*moving,smooth)
 lip_shape=lip_shape.lerp(shape,fast)
 mouth=voice if speaking else lerpf(mouth,voice,smooth)
 # ROM labels gentle squint as partial eye closure. Transfer the strong
 # closure with its original timing. Let the lower lid handle cheek lift.
 blink=smoothstep(.21,.91,close) if close<.91 else 1.
 split=delta*smoothstep(.08,.32,close)
