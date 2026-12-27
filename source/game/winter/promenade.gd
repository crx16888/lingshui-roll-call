extends RefCounted
# The walk belongs to this visit only. Story anchors, collision, player routes,
# saved progress and composed portraits are owned by play/exhibit as before.
const CAST=["lin","shen","tang"]
const WALK_IN=Vector2(-9.06,1.04)
const SHEN_RAIL=Vector2(1.092,1.817)
const TANG_CAFE=Vector2(11.975,4.242)
const LIN_WAIT=Vector2(-7.433,4.778)
const SHEN_WAIT=Vector2(-1.364,1.837)
const TURN=Vector2(-173.144,118.74)
var tracks={}
var previous={}
var phase=""
var last=""
var enabled=false

func clear():
 tracks.clear()
 previous.clear()
 phase="";last=""
 enabled=false

func speed(k):
 return tracks[k].speed if enabled and tracks.has(k) else 0.

func pin(w):
 # The icon follows the approaching subject, without making automatic
 # navigation chase a moving destination. The rendezvous never changes.
 if tracks.has(w.goal) and w.actors.has(w.goal):
  return w.actors[w.goal].position
 return w.b.marks[w.goal]

func begin(w):
 tracks.clear()
 enabled=false
 last=phase;phase=w.key
 if w.night:return
 match w.lvl:
  7:_exhibition(w)
  6:_waterfront(w)
  5:_avenue(w)
  3:_west(w)

func arrive(w):
 # Called after the existing proximity test, before any cut. A sprint,
 # checkpoint or "go nearby" can reach the spot before the end of a walk.
 # Restore the exact marks needed by that lens in the same (unseen) frame.
 previous.clear()
 for k in tracks:
  var a=w.actors[k]
  previous[k]=w.b.xz(a.position)
  var mark=""
  if w.lvl==7:mark=k+"_photo" if phase=="lastshot" else k
  elif w.lvl==6 and phase in ["reunion","shutter"]:mark=k
  elif w.lvl==3 and phase=="fruit" and k=="date":mark="walklin"
  elif w.lvl==5 and phase=="autopic":mark=k
  if mark!="":
   a.position=w.b.marks[mark]
   a.rotation.y=w.b.angles[mark] if mark!="walklin" else .44
   if phase=="lastshot":a.posing=true
 tracks.clear()
 enabled=false

func _at(w,k):
 return w.b.xz(w.b.marks[k])

func _from(k,prior,otherwise):
 return previous.get(k,otherwise) if last==prior else otherwise

func _exhibition(w):
 var m=w.b.angles
 var lin=_at(w,"lin")
 var shen=_at(w,"shen")
 var tang=_at(w,"tang")
 match phase:
  "sit_lin":
   # Begin in the gap between the entry board and the first print. She
   # walks towards the viewer, then turns her shoulders to meet their gaze.
   _walk(w,"lin",[WALK_IN,Vector2(-9.43,2.026),lin],1.16,.08,m.lin)
   _walk(w,"shen",[Vector2(-1.254,1.38),SHEN_RAIL],1.09,.34,-.41,0.,6.73)
   _walk(w,"tang",[Vector2(13.054,6.81),Vector2(11.444,6.46),Vector2(11.286,5.217),TANG_CAFE],1.14,.81,1.5,0.,8.37)
  "sit_shen":
   # A restored checkpoint starts the player on the previous subject mark.
   var aside=lin+Vector2(.712,.781 if last=="" else .324)
   _walk(w,"lin",[aside,Vector2(-8.884,4.41),LIN_WAIT],1.21,.17,-1.258,4.25)
   var entry=_from("shen","sit_lin",SHEN_RAIL)
   _walk(w,"shen",[entry,shen],1.18,.04,m.shen)
   _walk(w,"tang",[Vector2(11.05,3.513),TANG_CAFE],1.105,.15,1.53,0.,5.9)
  "sit_tang":
   var from_lin=_from("lin","sit_shen",LIN_WAIT)
   _walk(w,"lin",[from_lin,LIN_WAIT],1.155,.3,-1.19)
   _walk(w,"shen",[shen+Vector2(-.152,-.763),Vector2(-.92,2.286),SHEN_WAIT],1.09,.21,-.15)
   _walk(w,"tang",[_from("tang","sit_shen",TANG_CAFE),tang],1.235,.03,m.tang)
  "proof":
   # One comes from the left, one skirts the rail, the photographer takes
   # the inland aisle behind both freestanding frames and the pot of herbs.
   _walk(w,"lin",[_from("lin","sit_tang",LIN_WAIT),Vector2(-6.264,4.17),_at(w,"lin_photo")],1.125,.41,m.lin_photo)
   _walk(w,"shen",[_from("shen","sit_tang",SHEN_WAIT),Vector2(-3.88,1.642),_at(w,"shen_photo")],1.17,.64,m.shen_photo)
   _walk(w,"tang",[tang+Vector2(.125,.818),Vector2(9.826,6.41),Vector2(7.62,5.811),
     Vector2(5.25,5.374),Vector2(2.344,4.038),Vector2(-2.79,3.91),
     _at(w,"tang_photo")],1.252,.06,m.tang_photo)
  "lastshot":
   # The contact sheet and the date close-up are cuts in time. If the
   # player sprinted, pick up just the final steps after the cut.
   for i in 3:
    var k=CAST[i]
    var dest=_at(w,k+"_photo")
    var entry=_from(k,"proof",dest)
    if entry.distance_to(dest)>.97:
     entry=dest+[Vector2(-.54,.767),Vector2(.183,-.706),Vector2(.872,.354)][i]
    if entry.distance_to(dest)<.04:continue
    w.actors[k].posing=false
    _walk(w,k,[entry,dest],1.146+i*.04,.09*i,m[k+"_photo"])

func _waterfront(w):
 var lin=_at(w,"lin")
 match phase:
  "waves":
   _walk(w,"lin",[Vector2(-8.04,1.425),Vector2(-9.45,2.756),Vector2(-10.586,2.987)],1.105,.32,1.184)
  "span":
   _walk(w,"lin",[_from("lin","waves",Vector2(-10.586,2.987)),Vector2(-7.74,2.52),
     Vector2(-3.014,2.317),Vector2(1.415,2.44),Vector2(6.71,2.24),
     Vector2(12.115,1.453)],1.233,.125,1.599,3.57)
  "reunion":
   _walk(w,"lin",[Vector2(16.43,2.23),Vector2(15.26,1.928),lin],1.152,.05,1.70)
  "shutter":
   # Resuming this task warps the player onto Lin's last mark. Leave room
   # for the player to move off it before she steps into the group.
   if last=="":
    _walk(w,"lin",[lin+Vector2(.933,.417),lin],1.112,.11,w.b.angles.lin)
   if w.actors.zhao.visible:
    _walk(w,"zhao",[Vector2(11.711,3.028),Vector2(13.535,2.722),_at(w,"zhao")],1.218,.14,w.b.angles.zhao)
   if w.actors.zhou.visible:
    _walk(w,"zhou",[Vector2(17.835,2.168),_at(w,"zhou")],1.145,.29,w.b.angles.zhou)

func _west(w):
 match phase:
  "turn":
   _walk(w,"lin",[_at(w,"lin"),Vector2(-170.424,114.44),TURN],1.18,.1,.65,3.95)
  "market":
   var here=_from("lin","turn",TURN)
   _walk(w,"lin",[here,TURN,Vector2(-174.365,126.48),Vector2(-176.157,139.46),Vector2(-177.45,150.42)],1.246,.05,-.24,3.7)
  "stroll":
   _walk(w,"date",[Vector2(-199.455,218.33),Vector2(-201.455,222.052),
     Vector2(-205.32,229.11),Vector2(-208.22,234.66),Vector2(-213.475,235.56)],1.223,.05,.18,3.9)
  "soundwalk":
   _walk(w,"date",[Vector2(-215.846,235.411),Vector2(-219.565,233.557),Vector2(-222.981,231.363)],1.193,.04,2.708,3.75)
  "fruit":
   _walk(w,"date",[Vector2(-275.45,237.85),Vector2(-280.176,237.355),Vector2(-282.55,238.86),_at(w,"walklin")],1.153,.08,.44)

func _avenue(w):
 if phase not in ["autumn","autopic"]:return
 for i in 3:
  var k=["lin","zhou","zhao"][i]
  var entry=[Vector2(-.393,-9.62),Vector2(2.027,-8.94),Vector2(-1.952,-8.264)][i]
  if phase=="autopic":
   entry=_from(k,"autumn",_at(w,k))
   if entry.distance_to(_at(w,k))<.01:continue
  _walk(w,k,[entry,_at(w,k)],1.129+.043*i,.36*i if phase=="autumn" else .0,w.b.angles[k])

# Use the walking grid for collision checks only. Short circular-looking
# bends are sampled into a polyline so distance (and stride) is in metres.
func _rounded(keys):
 var line=PackedVector2Array([keys.front()])
 for i in range(1,keys.size()-1):
  var p=keys[i]
  var r=minf(.738,.42*minf(p.distance_to(keys[i-1]),p.distance_to(keys[i+1])))
  if r<.02:continue
  var u=p.move_toward(keys[i-1],r)
  var v=p.move_toward(keys[i+1],r)
  for j in 7:
   var f=j/6.
   line.append(u.lerp(p,f).lerp(p.lerp(v,f),f))
 line.append(keys.back())
 return line

func _walk(w,k,keys,pace,delay,yaw,lead=.0,repeat=.0):
 if not w.actors.has(k):return
 var a=w.actors[k]
 if not a.visible or a.frozen or a.seated:return
 var path=_rounded(keys)
 if not w.b.available(path[0]):return
 for i in range(1,path.size()):
  if not w.b.traversable(path[i-1],path[i]):return
 var direction=path[1]-path[0]
 var finished=direction.length_squared()<.0001 and path.size()==2
 a.position=w.b.world_point(path[0])
 if direction.length()>.05:a.rotation.y=atan2(-direction.x,-direction.y)
 tracks[k]={"line":path,"step":2 if finished else 1,"speed":.0,"rate":.0,"pace":pace,
   "delay":delay,"yaw":yaw,"lead":lead,"repeat":repeat,"rest":.0,
   "wave":a.wave,"waiting":false,"yielding":false}
 a.wave=false

func tick(w,dt):
 enabled=w.ui=="" and not w.fight and dt>0. and phase==w.key
 if not enabled:return
 for k in tracks:
  var a=w.actors.get(k)
  var t=tracks[k]
  t.speed=.0
  if not is_instance_valid(a) or not a.visible or a.frozen or a.seated:continue
  var before=a.position
  var remaining=minf(dt,.25)
  while remaining>.00001:
   var slice=minf(remaining,1./50.)
   _move(w,k,a,t,slice)
   remaining-=slice
  t.speed=minf(t.pace,before.distance_to(a.position)/dt)

func _face(a,yaw,dt):
 # A bounded turn prevents the feet skating on abrupt changes of direction.
 a.rotation.y=rotate_toward(a.rotation.y,yaw,dt*3.77)

func _move(w,k,a,t,dt):
 var p=w.b.xz(a.position)
 var player=w.b.xz(w.g.position3)
 var toward=player-p
 var path=t.line
 if t.step>=path.size():
  t.rest+=dt
  var angle=t.yaw
  if k==w.goal and toward.length_squared()>.25 and toward.length_squared()<39.:
   angle=atan2(-toward.x,-toward.y)
  _face(a,angle,dt)
  if t.rest>.23:
   a.wave=t.wave
   if phase=="lastshot":a.posing=true
  if t.repeat>0. and t.rest>=t.repeat and toward.length()>3.:
   path.reverse()
   t.line=path;t.step=1;t.rate=.0;t.rest=.0;t.delay=.17
  return
 t.delay-=dt
 var diff=path[t.step]-p
 var dir=diff.normalized()
 var target=atan2(-dir.x,-dir.y)
 # Companions wait on their side of the path if the player lingers. Use
 # hysteresis so that a player standing on the boundary cannot cause a twitch.
 if t.lead>0.:
  var ahead=-dir.dot(toward)
  t.waiting=ahead>t.lead-(1.35 if t.waiting else .0)
  if t.waiting and t.rate<.27 and toward.length_squared()>1.:target=atan2(-toward.x,-toward.y)
 # Give a visitor standing across the path room without changing the
 # player's collision or introducing a new obstacle into navigation.
 var clearance=toward.length()
 t.yielding=clearance<(1.12 if t.yielding else .942) and dir.dot(toward)>.02
 if t.yielding and t.rate<.22:target=atan2(-toward.x,-toward.y)
 _face(a,target,dt)
 var turn=absf(angle_difference(a.rotation.y,target))
 var gap=p.distance_to(path[-1])
 var cap=minf(t.pace,sqrt(4.18*gap))*(1.-smoothstep(.19,1.28,turn))
 if t.waiting or t.yielding or t.delay>0.:cap=.0
 t.rate=move_toward(t.rate,cap,dt*(3.37 if cap>t.rate else 3.18))
 var left=t.rate*dt
 while left>0. and t.step<path.size():
  var distance=p.distance_to(path[t.step])
  if left<distance:
   p=p.move_toward(path[t.step],left)
   break
  p=path[t.step];left-=distance;t.step+=1
 a.position=w.b.world_point(p)
