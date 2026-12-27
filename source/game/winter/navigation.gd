extends RefCounted
var path=PackedVector2Array()
var follow=false
var off=false
var target=Vector2.ZERO
var step=0
var timer=.0
var hint=Vector2.ZERO
var r=1.84
var stuck=.0
var past=Vector2.ZERO
var track=[]
var stationary=false
func set_goal(w):
 var b=w.b
 var p=b.xz(w.g.position3)
 follow=false
 r=2.25 if w.lvl==3 else 1.74
 if w.key=="portrait":r=1.
 if w.key=="door":r=1.18
 if w.key in ["shop","walkout","soundwalk","detour"]:r=.76
 if w.key in ["desk","study","cards","replay","seat","deliver","sync","chalk"]:r=2.11
 target=b.xz(b.marks[w.goal]);hint=target
 if w.lvl==3:
  var k="night_camera" if w.key=="align" else w.goal
  track=w.kit.path().get(k,[target]).duplicate()
  if w.key=="stroll" or w.key=="walkout":track=[target]
 timer=.0;step=0;past=p;stuck=.0
 plan(w)
func distance(w):
 return target.distance_to(w.b.xz(w.g.position3))
func close(w):
 if distance(w)>r:return false
 if w.key in ["study","cards","replay","ask","frost","chalk"] and w.g.position3.z< -9.9:return false
 if w.lvl==0 and w.key in ["enter","notice","door"] and w.g.position3.z>2.:return false
 return true
func plan(w):
 var b=w.b
 var p=b.xz(w.g.position3)
 timer=.55;step=0
 if w.lvl==3:
  path=PackedVector2Array(track)
  if w.goal!="fruit":
   while path.size()>1 and b.traversable(p,path[1]):path.remove_at(0)
  else:
   if p.y<230.8:
    path.insert(0,Vector2(-222.,229.22))
   else:
    while path.size()>1 and (path[0].x>p.x+3. and p.y>233. or p.distance_to(path[0])<1.02):path.remove_at(0)
 else:
  path=b.route(p,target)
  if path.is_empty() or path[-1].distance_to(target)>r-.2:
   for u in 12:
    var a=target+Vector2.from_angle(u*TAU/12)*minf(1.28,r*.78)
    if b.available(a):
     path=b.route(p,a)
     if not path.is_empty():break
 if path.is_empty():path.append(target)
 advance(w,p)
func advance(w,p):
 var b=w.b
 if w.lvl!=3:
  for i in range(mini(path.size()-1,step+76),step,-1):
   if b.traversable(p,path[i]):step=i;break
 while step+1<path.size() and p.distance_to(path[step])<(.63 if w.lvl==3 else .135):step+=1
 hint=path[step]
func toggle(w):
 if close(w):
  w.interact()
  return
 follow=not follow;stuck=.0;past=w.b.xz(w.g.position3)
 if follow:plan(w)
func tick(w,dt):
 var g=w.g
 var p=w.b.xz(g.position3)
 if close(w):
  if follow:
   g.velocity3=Vector3.ZERO
   w.look(w.b.marks[w.goal])
  follow=false;hint=target;return
 timer-=dt
 if timer<=.0 and (not follow or w.lvl!=3):plan(w)
 else:advance(w,p)
 if not follow:return
 if not g.auto_test and g.wish.length()>.1:follow=false;return
 if p.distance_to(past)<.09:stuck+=dt
 else:stuck=.0;past=p
 if stuck>1.25:
  follow=false;w.toast("前面有障碍，稍微绕开，或按 Esc 选择就近到达");return
 var vel=hint-p
 var heading=atan2(-vel.x,-vel.y)
 g.yaw=lerp_angle(g.yaw,heading,1.-exp(-dt*6.5))
 g.pitch=lerpf(g.pitch,-.045,1.-exp(-dt*5.))
 var v=Vector3(vel.x,0.,vel.y).normalized().rotated(Vector3.UP,-g.yaw)
 g.wish=Vector2(v.x,v.z)*clampf(vel.length()*2.,.25,1.)
 g.sprint_input=vel.length()>5. and (w.lvl!=3 or w.goal not in ["entry","write","exit","prints"])
func nearby(w):
 var b=w.b
 plan(w)
 var p=path[-1]
 for i in range(path.size()-1,-1,-1):
  if path[i].distance_to(target)>r*.84:break
  if b.available(path[i]):p=path[i]
 if not b.available(p):p=b.safe_pos(p)
 w.warp(b.world_point(p));w.look(b.marks[w.goal])
 follow=false
