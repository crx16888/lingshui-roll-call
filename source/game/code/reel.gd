extends Node
# Offline, deterministic in-engine camera and input rehearsal. Invoked only by
# --tour. The edits jump between setups, and combat still uses the game renderer,
# enemies, damage, movement, bullet tests and original scene audio.
var g
var v
var tick=1./30.
var hz=30
var veil
var oldprofile
var sections=[]
var last_target
var aim_duration=0.
var elapsed=0.
var first=0
var aux=false
func start(owner_game,verify,args):
 g=owner_game;v=verify;oldprofile=g.profile.duplicate()
 for a in args:
  if a.begins_with("--rate="):hz=int(a.trim_prefix("--rate="))
 tick=1./hz
 g.options.quality=2;g.options.shake=.54
 g.apply_options()
 var top=CanvasLayer.new();top.layer=8;g.add_child(top)
 veil=ColorRect.new();veil.size=Vector2(1600.,900.)
 veil.color=Color("040c10");top.add_child(veil)
 g.begin("sky")
 while g.state=="loading":await get_tree().process_frame
 g.home()
 g.hud.mouse=false
 for j in 3:await get_tree().process_frame
 first=Engine.get_process_frames()
 print("BEGIN ",first," hz=",hz)
 if args.has("--pickup"):
  await shot("commute",6.3,.25)
  await shot("signal",7.65,.216)
  print("REEL END ",Engine.get_process_frames()-first," / ",elapsed)
  v.done("REEL")
  return
 await shot("menu",3.6,.69)
 await shot("intro",7.,.27)
 await shot("crossfire",5.4,.18)
 await shot("cell",7.2,.22)
 await shot("call",11.3,.24)
 await shot("relay",12.1,.32)
 await shot("wind",13.45,.28)
 await shot("finale",7.6,.22)
 await shot("lap",5.6,.22)
 await shot("commute",6.3,.25)
 await shot("signal",7.65,.216)
 await shot("survival",5.2,.26)
 await shot("basin",4.1,.29)
 await shot("stacks",7.1,.23)
 await shot("lake",5.7,.37)
 await shot("sky",5.7,.24)
 await shot("chapters",3.1,.26)
 await shot("title",3.6,.9)
 print("REEL END ",Engine.get_process_frames()-first," / ",elapsed)
 v.done("REEL")
func shot(label,duration,fade):
 var length=roundi(duration*hz)
 aux=false
 last_target=null;aim_duration=0.
 g.clear_buttons();g.mappressed=false;g.free_hide=false
 seed(98321+roundi({"intro":3.6,"crossfire":10.6,"call":16.,"relay":27.1,"wind":34.2,"finale":42.4,"lap":50.,"survival":55.6}.get(label,0.)*60.))
 setup(label)
 g.hud.mouse=false
 g.intro_flash=.0
 for i in length:
  var t=float(i)/hz
  var a=minf(smoothstep(0.,fade,t),smoothstep(0.,fade*.79,duration-t-tick))
  veil.color=Color(.006,.015,.022,1.-a)
  g.wish=Vector2.ZERO;g.shoot_input=false;g.use_input=false
  g.sprint_input=false;g.aim_input=false
  frame(label,t)
  g.run(tick)
  elapsed+=tick
  await get_tree().process_frame
 print("REEL ",label," t=",snapped(elapsed,.1)," player=",g.position3," kills=",g.kills," shots=",g.shots," hp=",g.health," people=",g.people," part=",g.coda.part," gate=",g.lap.gate)
func empty_stage():
 for a in g.foes:
  a.visible=false;a.queue_free()
 g.foes.clear()
 g.incoming=0;g.initial_tips=.0;g.note_time=.0;g.sound.cut()
func move_to(point):
 var p=Vector2(g.position3.x,g.position3.z)
 var d=point-p
 if d.length()>.16:g.wish=(d*2.93).limit_length(1.).rotated(g.yaw)
func face(v3,rate=5.1):
 var diff=(v3-g.camera.position).normalized()
 var yaw=atan2(-diff.x,-diff.z)
 var pitch=asin(clampf(diff.y,-1.,1.))
 var prior=g.yaw
 g.yaw=lerp_angle(g.yaw,yaw,1.-exp(-rate*tick))
 g.pitch=lerpf(g.pitch,pitch,1.-exp(-rate*tick))
 g.gun.sway.x=clampf(g.gun.sway.x+(g.yaw-prior)*93.,-23.,23.)
 return (-g.camera.global_basis.z).dot(diff)
func fight(_t,smart=false):
 var best=9999.
 var target=null
 for a in g.foes:
  if a.down:continue
  var d=a.position.distance_to(g.position3)
  var aim=(a.chest_point()-g.camera.position).normalized().dot(-g.camera.global_basis.z)
  if aim<.18:continue
  var merit=d+3.*(1.-aim)
  if merit<best and g.world.clear_view(g.camera.position,a.aim_point()):
   target=a;best=merit
 if not target:return false
 if target!=last_target:
  aim_duration=0.;last_target=target
 aim_duration+=tick
 var look=target.aim_point() if smart else target.chest_point()
 var score=face(look,7.4)
 if aim_duration>.446 and score>(.99868 if g.gun_id==0 else .9955):g.shoot_input=true
 return true
func setup(label):
 match label:
  "menu":
   g.home()
  "intro":
   g.begin("story")
   g.sound.queue.resize(1)
   g.spawn_enemy(0,Vector2(-1.64,-40.))
  "crossfire":
   empty_stage()
   g.echo_warning=true
   g.sound.speak("control1")
   g.yaw=.02;g.pitch=.017
   v.transport(Vector2(-3.1,-37.5))
   g.select_weapon(1)
   for t in [[0,-4.36,-45.8],[2,.61,-47.86],[1,-.18,-53.],[0,-5.73,-49.]]:
    g.spawn_enemy(t[0],Vector2(t[1],t[2]),true)
  "cell":
   empty_stage()
   g.yaw=.019;g.pitch=.031
   v.transport(Vector2(.19,-56.69))
   g.select_weapon(0)
  "call":
   if not g.battery:push_error("REEL no battery")
   empty_stage()
   g.yaw=.27;g.pitch=.014
   v.transport(Vector2(-8.09,-32.88))
   g.spawn_enemy(0,Vector2(-4.9,-56.))
   g.spawn_enemy(0,Vector2(-15.2,-50.))
   g.spawn_enemy(0,Vector2(1.18,-54.2))
   g.world.tune(0,true,false,false,true)
   g.select_weapon(0)
  "relay":
   g.begin("relay")
   g.sound.speak("line0",true)
   g.relay.pattern=2
   g.pitch=.144;g.yaw=.03
   v.transport(Vector2(.1,33.))
  "wind":
   g.begin("wind")
   g.sound.speak("wind1",true)
   g.coda.clock=.42
   g.select_weapon(1)
  "finale":
   g.begin("finale")
   empty_stage()
   g.people=3;g.coda.part=1;g.coda.next_attack=11.
   g.coda.time_left=1.33;g.coda.sync(g)
   g.yaw=-.04;g.pitch=.065
   v.transport(Vector2(-2.,8.1))
   g.spawn_enemy(0,Vector2(4.6,-12.2),true)
   g.spawn_enemy(1,Vector2(4.,-19.2))
  "lap":
   g.begin("lap")
   g.yaw=.0;g.pitch=.073
   v.transport(Vector2(-41.,1.))
  "commute":
   g.begin("line")
   g.intro_flash=0.;g.note_time=0.;g.initial_tips=0.
   g.lastbus.splits=[103.9];g.lastbus.leg=1;g.elapsed=106.9
   v.transport(Vector2(-183.,-193.))
   g.lastbus.set_leg(g,true);g.lastbus.respawn=26.
   g.sound.speak("coach3",true)
   g.yaw=-1.35;g.pitch=-.139
   g.mappressed=true
  "signal":
   g.lastbus.spoken=true
   v.transport(Vector2(-66.48,-64.13))
   g.elapsed=178.1
   g.sound.cut()
   g.lastbus.near=true;g.lastbus.time_left=2.7
   g.lastbus.respawn=14.
   g.yaw=.023;g.pitch=.002
   g.spawn_enemy(0,g.world.nearby(Vector2(-66.77,-78.23)),true)
   g.spawn_enemy(0,g.world.nearby(Vector2(-65.41,-80.77)),true)
  "survival":
   g.open_spawn=4;g.free_start=Vector2.INF
   g.begin("survival",false,3)
   g.wave_delay=.22
   g.select_weapon(1)
   var p=g.position3
   for obj in [[0,1.96,10.], [2,-2.83,11.3], [0,.02,15.5],[1,.32,18.54]]:
    var spot=p+Vector3(obj[1],0.,-obj[2]).rotated(Vector3.UP,g.yaw)
    g.spawn_enemy(obj[0],Vector2(spot.x,spot.z),true)
  "basin":
   g.begin("photo",false,4)
   g.world.set_day(false)
   g.free_hide=true;g.yaw=.272;g.pitch=.174
   v.transport(Vector2(5.39,41.15))
  "stacks":
   g.begin("survival",false,4)
   g.wave_delay=22.
   g.note_time=0.;g.initial_tips=.0
   g.yaw=.0;g.pitch=.15
   v.transport(Vector2(0.,-6.97))
   g.select_weapon(2)
   for config in [[0,-1.84,-20.43],[1,1.45,-25.1],[0,-.51,-24.58],[2,-2.22,-28.4],[0,2.29,-27.02]]:
    g.spawn_enemy(config[0],Vector2(config[1],config[2]),true)
  "lake":
   g.begin("sky")
   g.free_hide=true
   g.overview.walk_home(g,2);g.overview.set_hour(g,1);g.overview.detail.clock=.0
  "sky":
   g.sound.speak("friend4",true)
   g.free_hide=true
   g.overview.show_view(g,2)
   g.overview.set_hour(g,2,4.08)
  "chapters":
   g.home();g.checkpoint={};g.relay.saved={};g.profile=oldprofile.duplicate()
   g.coda.saves={"wind":{},"finale":{}}
   g.execute("chapters")
  "title":
   g.home()
func frame(label,t):
 match label:
  "intro":
   if t<1.58:
    g.pitch=.093-.058*smoothstep(.26,1.76,t)
    g.yaw=.008*sin(t*2.);g.wish=Vector2(0.,-1.)
   else:
    g.aim_input=t>2.11 and t<4.36
    var tracking=fight(t,t>3.22)
    if t<3.6:g.wish=Vector2(0.,-.66)
    if t>4.46 and t<6.35:g.wish=Vector2(.38,-.87)
    if not tracking:face(g.world.world_point(g.world.cell_pos,1.13),3.8)
  "crossfire":
   if t<.52:g.pitch=.04-t*.097
   if t>.42:fight(t)
   if t>1.72 and t<3.7:g.wish=Vector2(-.5,.42)
   if t>4.09 and not aux:g.begin_reload();aux=true
  "cell":
   if t<1.54:
    move_to(g.world.cell_pos+Vector2(.19,1.83))
    face(g.world.world_point(g.world.cell_pos,.76),4.31)
   if t>.91 and not g.battery:g.use_input=true
   if g.battery:
    if not aux:
     g.sound.queue.resize(1);aux=true
     g.begin_reload()
    var angle=smoothstep(1.91,4.29,t)
    var target=Vector3(-7.79,1.77,-37.)
    if t<4.29:
     g.yaw=lerpf(.104,2.82,angle)
     g.pitch=lerpf(g.pitch,.036,angle*.065)
    else:
     face(target,3.82)
     g.wish=Vector2(-.11,-.9)
  "call":
   if g.people>0 and not g.sound.queue.is_empty() and g.sound.queue[0][0]!="he0":g.sound.queue.clear()
   if t<1.14:face(g.world.world_point(g.world.station_pos[0],1.26),3.)
   if t>.23 and t<6.32:g.use_input=true
   if t>1.67 and not aux:g.begin_reload();aux=true
   if t>1.8 and t<6.27:face(Vector3(-7.88,2.68,-43.),1.9)
   if t>=6.34:
    if t<7.83:g.wish=Vector2(.55,.26)
    fight(t,true)
  "relay":
   if t<2.12:
    g.wish=Vector2(.0,-.92)
    g.pitch=.146-.168*smoothstep(.03,2.21,t)
   elif t<4.37:
    if not fight(t,true):face(g.world.world_point(g.world.station_pos[1],1.72),2.2)
   elif g.people==0:
    var spot=g.world.station_pos[0]
    move_to(spot+Vector2(.42,1.98))
    face(g.world.world_point(spot,1.53),3.63)
    if t>5.88:g.use_input=true
   else:
    if t<8.38:face(g.world.world_point(g.world.station_pos[0],1.53),4.3)
    else:
     if not fight(t,true):face(Vector3(.1,3.,-14.),2.13)
     if t>9.16:g.wish=Vector2(.37,-.62)
  "wind":
   var point=g.coda.points[0]
   if t<5.16:move_to(point+Vector2(0.,2.13))
   if t<1.62:g.pitch=.092-.047*smoothstep(0.,1.55,t)
   elif t<5.12:fight(t)
   if t>=5.12 and g.people==0:
    face(g.world.world_point(point,1.37),3.3)
    if t>6.44:g.use_input=true
   elif g.people>0:
    if t<10.15 or not fight(t):
     face(g.world.world_point(point+Vector2(-.92,-17.),7.92),1.76)
    g.wish=Vector2(.51,-.27) if t<9.73 else Vector2(-.095,-.87)
  "finale":
   if t>2.12 and g.coda.part==2:
    var id=1 if g.coda.broken[0] else 0
    var aim=face(g.coda.cores[id].global_position,4.72)
    if aim>.99978 and t>(3.18 if id==0 else 4.26):g.shoot_input=true
   elif t>4.26:
    fight(t)
    if t>5.6:g.wish=Vector2(-.61,.3)
   elif t>.2:face(Vector3(0.,2.2,-20.),3.8)
  "lap":
   var pt=g.lap.centre()
   move_to(pt)
   g.sprint_input=true
   if g.lap.locked and t>3.13:
    if face(g.lap.core.global_position,8.)>.99993 and not aux:
     g.shoot_input=true;aux=true
   elif g.lap.gate==0 and t<1.5:g.pitch=.074-.09*smoothstep(.12,1.56,t)
   elif not fight(t,true):face(g.world.world_point(pt,1.6),4.4)
  "commute":
   if t>=1.96:
    g.mappressed=false;g.wish=Vector2(-.045,-1.)
    g.sprint_input=t<4.63
    g.yaw=-1.37+.093*smoothstep(1.98,5.39,t)
    g.pitch=-.15+.226*smoothstep(2.1,6.02,t)
  "signal":
   if t<2.66:
    if t>.17:fight(t,true)
    if t>.29:move_to(g.lastbus.goal+Vector2(.31,1.96))
   elif g.lastbus.leg==1:
    move_to(g.lastbus.goal+Vector2(.31,1.96))
    face(g.world.world_point(g.lastbus.goal,1.48),4.16)
    if t>2.84:g.use_input=true
   else:
    face(g.world.world_point(Vector2(-129,-132),8.4),2.31)
    g.wish=Vector2(.32,.18)
   if t>7.55 and g.lastbus.leg!=2:push_error("REEL signal still dark")
  "survival":
   if t<.8:g.pitch=.142-.16*smoothstep(.0,.92,t)
   if t>.68:fight(t)
   if t>1.47 and t<3.9:g.wish=Vector2(.31,.52)
   if t>4.1 and not aux:g.begin_reload();aux=true
  "basin":
   g.wish=Vector2(-.66,.119)
   g.pitch=.091+.133*smoothstep(.14,3.87,t)
   g.yaw=.312-.049*t
  "stacks":
   if t<.98:g.pitch=.15-.158*smoothstep(.0,1.14,t)
   if t<1.84:g.wish=Vector2(.011,-.59)
   if t>.72 and t<5.69:
    g.aim_input=t>1.15 and t<3.36
    fight(t)
    if t>2.7:g.wish=Vector2(.37,.6) if t<3.85 else Vector2(-.41,.21)
   if t>5.38 and not aux:g.begin_reload();aux=true
   if t>5.38:face(Vector3(-4.82,8.21,-22.87),1.54)
  "lake":
   g.yaw=.736+t*.026
   g.pitch=-.156+.187*smoothstep(.53,5.32,t)
  "sky":
   g.overview.loop_time+=tick*2.4
  "chapters":
   g.hud.kb=clampi(int(t/.79),0,3)
