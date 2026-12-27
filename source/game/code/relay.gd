extends RefCounted
# Independent dawn mission. A signal is emitted once per knock, both audible
# in world space and legible as a pulse on the handheld receiver.
const SIDES=["A","B"]
const CYCLE=5.88
const TIMES=[.24,.69,1.14,1.59]
var saved={}
var pattern=0
var mistakes=0
var side=-1
var cycle=.0
var jam=.0
var counts=[0,0]
var pulse=[.0,.0]
var visible=false
var decoded=false
var reminded=false
var timer=.0
var wave_timer=.0
var last_light=-1
func valid(g,s):
 if not g.valid_progress(s) or s.uploaded or s.people<1:return false
 for id in s.used:
  if id>5:return false
 return typeof(s.get("pattern"))==TYPE_INT and s.pattern>=0 and s.pattern<=7 and typeof(s.get("mistakes"))==TYPE_INT and s.mistakes>=0 and s.mistakes<100000
func reset_receiver():
 cycle=.0
 counts=[0,0];pulse=[.0,.0]
 decoded=false;visible=false;side=-1
 timer=.0;reminded=false;jam=.0
func correct(g):
 return (pattern>>mini(2,g.people))&1
func receiver(g,id):
 return g.world.station_pos[g.people*2+id]
func destination(g):
 return g.world.exit_pos if g.people>=3 else receiver(g,correct(g))
func start(g,restore):
 reset_receiver()
 g.initial_tips=6.
 g.battery=true;g.world.cell.visible=false
 g.position3=g.world.world_point(Vector2(.0,40.17))
 g.pitch=.109
 mistakes=0
 pattern=randi_range(1,6) # always require a change of side
 wave_timer=23.
 if restore and not saved.is_empty():
  g.restore_inventory(saved)
  mistakes=saved.mistakes;pattern=saved.pattern
  var k=mini(g.people-1,2)
  var pt=g.world.station_pos[k*2+((pattern>>k)&1)]+Vector2(0.,-1.95)
  g.position3=g.world.world_point(g.world.safe_pos(pt))
  if g.people==3:g.yaw=PI
  g.guard=4.
  g.note("从第 %d 段录音继续　生命与基础弹药已恢复"%g.people,3.1)
  g.sound.speak("relay"+str(g.people+2),true)
  g.seed_wave(2+g.people,3.)
  g.initial_tips=.0
 else:
  saved={}
  g.write_profile()
  if g.profile.all:
   g.sound.speak("knock",true,.66)
   g.sound.speak("relay0")
  else:g.sound.speak("relay0",true)
  g.sound.speak("line0")
  g.sound.speak("relay1")
  g.note("05:14　　彩虹桥　　听清三下，再接收",4.22)
  for p in [Vector2(-2.95,16.),Vector2(3.43,8.),Vector2(1.,-16.)]:
   g.spawn_enemy(0,p)
 sync(g)
func sync(g):
 for i in 6:
  var target=1
  if i/2<g.people and (i%2)==((pattern>>(i/2))&1):target=3
  elif i/2==g.people:target=2
  g.world.signal_mode(i,target)
  g.world.signal_mats[i].set_shader_parameter("activity",0.)
  if target==2:g.world.signal_lamps[i].light_energy=1.25
 g.world.signal_mode(6,4 if g.people==3 else 1)
func task(g):
 if g.people>=3:
  g.quest="返回桥头　发送录音"
  g.guide="沿绿色标记折返，长按 E 发送"
 elif jam>.0:
  g.quest="收到假信号　%.1f 秒"%jam
  g.guide="抵挡追兵，待干扰消退后重新接收"
 else:
  g.quest="采集第 %d 段录音　/　彩虹桥"%(g.people+1)
  g.guide="靠近灯闪三下的电台，按住 E" if decoded else "比较 A、B 两台的敲击次数，只收三下的"
func probe(g,p):
 side=-1
 if g.people==3:
  if p.distance_to(g.world.exit_pos)<2.95:
   g.current_item="send"
   g.interact_label="发送三段录音"
   g.held_for=3.25
  return
 if jam>.0 or not decoded:return
 for s in 2:
  if p.distance_to(receiver(g,s))<2.76:
   g.current_item="recv"+str(s)
   g.held_for=1.56
   g.interact_label="接收 "+SIDES[s]+" 台录音"
   side=s
   return
func receive(g):
 if side<0 or g.people>=3:return
 if side!=correct(g):
  mistakes+=1;jam=4.7
  g.sound.fx("feedback",-6.)
  g.sound.speak("relay2",true)
  g.note("这是回声　试试另一台，留意三次敲击",3.8)
  g.seed_wave(3,.1)
  g.noise(g.position3,50.,1.)
  return
 g.people+=1
 g.sound.speak("relay"+str(g.people+2),true)
 g.sound.fx("ping",-7.)
 g.health=minf(g.health+20.,100.)
 g.heal_fx=.43
 g.guard=1.37
 g.bag[0]=mini(110,g.bag[0]+12);g.bag[1]=mini(37,g.bag[1]+4);g.bag[2]=mini(96,g.bag[2]+12)
 g.throwable=mini(3,g.throwable+1)
 g.note("第 %d 段已保存　已补充弹药和信标"%g.people if g.people<3 else "录音已拼好　按 G 转身，回桥头发送",3.6)
 reset_receiver()
 sync(g)
 g.same_fail=0
 saved=g.snapshot()
 saved.pattern=pattern
 saved.mistakes=mistakes
 g.write_profile()
 g.saved_text=2.61
 wave_timer=15.
 g.incoming=0
 g.seed_wave([0,4,5,6][g.people],1.45)
 for a in g.foes:a.anger=45.
func tick(g,dt,p):
 wave_timer-=dt
 jam=maxf(.0,jam-dt)
 var ceiling=3 if g.help_active else [4,6,8][g.difficulty]
 if g.incoming and g.next_spawn<=.0 and g.enemies_active<ceiling:
  if g.direct_spawn():g.incoming-=1
  g.next_spawn=randf_range(.93,1.72)
 if wave_timer<=.0 and g.incoming==0 and g.enemies_active<2:
  g.seed_wave(2 if g.people<3 else 3,1.)
  wave_timer=19.
 if g.people==3:
  g.world.live_wave(6,.54+.44*sin(g.elapsed*4.3))
  return
 visible=absf(p.y-receiver(g,0).y)<21.
 if not visible or jam>.0:
  if not decoded:cycle=0.;counts=[0,0]
  for i in 2:
   g.world.signal_lamps[g.people*2+i].light_energy=1.15
   g.world.signal_mats[g.people*2+i].set_shader_parameter("activity",0.)
  return
 timer+=dt;cycle+=dt
 if cycle>=CYCLE:
  cycle-=CYCLE;counts=[0,0]
 if not reminded and timer>15. and not g.sound.speech.playing and g.sound.queue.is_empty():
  reminded=true
  g.sound.speak("line1")
 for i in 2:
  var count=3 if correct(g)==i else (2 if g.people==0 or (g.people==2 and pattern%2==1) else 4)
  var index=g.people*2+i
  var lamp=g.world.signal_lamps[index]
  pulse[i]=maxf(.0,pulse[i]-dt*3.4)
  if counts[i]<count and cycle>=TIMES[counts[i]]+i*2.16:
   counts[i]+=1;pulse[i]=1.
   g.sound.at("tap",g.world.world_point(receiver(g,i),1.42),-.7,1.03 if i==0 else .88)
  lamp.light_energy=1.14+pulse[i]*(4.1 if g.options.flash else 1.14)
  g.world.signal_mats[index].set_shader_parameter("activity",pulse[i])
 if cycle>3.84:decoded=true
func finish(g):
 saved={}
 g.profile.total+=g.kills
 g.profile.relay_cleared=true
 if g.retries==0 and not g.help_active:
  if g.profile.relay_best<=0. or g.elapsed<g.profile.relay_best:
   g.profile.relay_best=g.elapsed
   g.debrief_best=true
  g.perfect=g.damage_in<=.01 and mistakes==0
 g.write_profile()
 g.sound.speak("relay6",true,.18)
 g.sound.speak("knock",false,.24)
 g.sound.speak("line2")
 g.mouse_for_state()
func ending(g,dt):
 g.final_transition=clampf(g.end_clock*2.,0.,1.) if g.end_clock<.6 else maxf(0.,1.-(g.end_clock-.66)*.82)
 if g.end_clock>.59:
  var t=g.end_clock
  g.camera.position=Vector3(-3.6+sin(t*.11)*3.,1.56+.26*t,30.-1.42*t)
  g.camera.look_at(Vector3(1.,4.75,-23.))
  g.camera.fov=60.
  var phase=t-4.61
  var glow=0.
  for tm in [.0,.49,1.21]:
   glow=maxf(glow,maxf(.0,1.-absf(phase-tm)*5.))
  g.world.beacon_end.visible=true
  var col=g.world.beacon_end.material_override
  col.emission_energy_multiplier=.23+glow*(9.5 if g.options.flash else 1.56)
  g.world.beacon_end.scale=Vector3.ONE*(.47+glow*.92)
 if g.end_clock>=10.74:
  g.state="victory"
  g.mouse_for_state()
