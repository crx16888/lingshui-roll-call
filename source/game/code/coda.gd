extends RefCounted
# Two independently checkpointed chapters. Temporary geometry is attached only
# for the episode, then released together when returning to the shared campus.
const EPISODES=["wind","finale"]
const NAMES=["叶落之前","全员到齐"]
const POSTS=[Vector2(-95.8,141.),Vector2(-99.3,110.),Vector2(-102.8,78.)]
const DEPART=Vector2(-92.47,171.5)
const AVENUE=Vector2(-94.03,162.3)
const SPEAKERS=[Vector2(31.,-25.),Vector2(-31.,-25.),Vector2(.0,.0)]
const HISS=[Vector2(11.8,-11.3),Vector2(-11.,-11.2)]
const HOLD=20.
const RADIUS=12.2
const PERIOD=14.
const OPEN=5.9
const CLOSE=12.7
var saves={"wind":{},"finale":{}}
var nodes:Node3D
var points=[]
var panels=[]
var bulbs=[]
var cores=[]
var ties=[]
var running=false
var wind=false
var leaf_mat
var gust_audio
var frozen=false
var clock=0.
var cycle=0.
var power=0.
var foot_timer=0.
var warned=false
var part=0
var time_left=.0
var next_attack=0.
var break_count=0
var broken=[false,false]
var clock_hint=.0
var pulse_timer=.0
var warning_timer=.0
var ring
var score_meter=0.
var current_label=""
var mood=0.
var footfall=0.
var end_target=0.
var weak=0
var film_bus
var old_floor={}
var floor_map
var moving_bus=false
var base_bus=Vector3.ZERO
var receiver_clock=.0
var last_lamp=-1
func valid(g,k,s):
 if not g.valid_progress(s) or s.uploaded or s.people<1:return false
 if typeof(s.get("segment"))!=TYPE_INT or typeof(s.get("phase"))!=TYPE_INT:return false
 if s.get("chapter")!=k or typeof(s.get("misses"))!=TYPE_INT or s.misses<0:return false
 for i in s.used:
  if k=="wind" and i>=4:return false
 if k=="wind":return s.segment==s.people and s.phase==0
 return s.segment==s.people and s.phase in [0,1,2,3] and (s.people==3 if s.phase>0 else s.people<=2)
func is_late(k):
 return k in EPISODES
func save(g):
 var snap=g.snapshot()
 snap.chapter=g.playmode
 snap.segment=g.people
 snap.phase=part
 snap.misses=weak
 g.same_fail=0
 saves[g.playmode]=snap
 g.write_profile()
 g.saved_text=2.4
func hide():
 running=false
 if is_instance_valid(nodes):
  if is_instance_valid(gust_audio):gust_audio.stop()
  nodes.visible=false
  nodes.queue_free()
 if is_instance_valid(floor_map):
  for j in old_floor:floor_map.lanes.encode_u16(j,old_floor[j])
  floor_map.nav_centre=Vector2.INF
 old_floor.clear();floor_map=null
 nodes=null;gust_audio=null;cores.clear();ties.clear()
 film_bus=null;leaf_mat=null;bulbs.clear();panels.clear()
func reserve(w,q,ax,az,m):
 var y=w.height(q)
 var h=32768+clampi(roundi((16.+y+m)*128.),0,32767)
 var a=roundi(q.x*2.)
 var b=roundi(q.y*2.)
 for u in range(a-ax,a+ax+1):
  for v in range(b-az,b+az+1):
   var pos=((v+2048)*4096+2048+u)*2
   if not old_floor.has(pos):old_floor[pos]=w.lanes.decode_u16(pos)
   w.lanes.encode_u16(pos,h)
func start(g,restore):
 running=true;wind=g.playmode=="wind"
 clock=.0;cycle=.0;power=.0;foot_timer=.0;warned=false;frozen=false;part=0;break_count=0;weak=0
 next_attack=14.;broken=[false,false];time_left=HOLD;clock_hint=.0;pulse_timer=.0;warning_timer=.0;current_label=""
 footfall=.0;end_target=.0;receiver_clock=.0;last_lamp=-1;moving_bus=false
 g.battery=true;g.initial_tips=5.;g.in_zone=false;g.tx=.0;g.incoming=0
 g.position3=g.world.world_point(AVENUE if wind else Vector2(-1.,42.))
 g.yaw=.109 if wind else -.39;g.pitch=.024 if wind else .06
 nodes=Node3D.new()
 g.world.add_child(nodes)
 points=[]
 if wind:build_lane(g)
 else:build_field(g)
 var record=saves[g.playmode]
 if restore and not record.is_empty():
  g.restore_inventory(record)
  part=record.phase;weak=record.misses
  g.initial_tips=.0;g.guard=4.4
  if wind:
   g.position3=g.world.world_point(g.world.safe_pos(points[g.people-1]+Vector2(0.,-2.18)))
   g.world.nav_centre=Vector2.INF
  else:
   var here=SPEAKERS[g.people-1] if part==0 else Vector2(.0,.0)
   g.position3=g.world.world_point(g.world.safe_pos(here+Vector2(.0,2.3)))
   if part==2:
    for n in cores:n.visible=true
    g.sound.speak("finaleb5")
   if part==3:
    broken=[true,true];break_count=2
  var facing=destination(g)-Vector2(g.position3.x,g.position3.z)
  g.yaw=atan2(-facing.x,-facing.y) if part==0 or part==2 else 0.
  g.pitch=.0
  g.seed_wave(2+min(2,g.people),2.9)
  g.note("已减轻追击　生命和基础弹药已恢复" if g.help_active else "已回到存档点　生命和基础弹药已恢复",3.84)
 else:
  saves[g.playmode]={}
  g.write_profile()
  if wind:
   g.note("16:28　　银杏路　　趁风声掩护，取回三盘录音带",4.26)
   g.sound.speak("wind0",true);g.sound.speak("wind1")
   for q in [Vector2(-97.4,150.9),Vector2(-94.1,135.2),Vector2(-98.4,105.)]:g.spawn_enemy(0,q)
  else:
   g.note("19:06　　中心体育场　　接通两台扩音器",4.9)
   g.sound.speak("finaleb0",true)
   for q in [Vector2(6.,17.),Vector2(-11.,7.),Vector2(21.,-17.),Vector2(-22.,-25.)]:g.spawn_enemy(0,q)
   g.seed_wave(3,6.1)
 sync(g)
func prop(g,key,q,yaw=.0,mat=null):
 var pivot=Node3D.new()
 nodes.add_child(pivot)
 pivot.position=g.world.world_point(q,.028)
 pivot.rotation.y=yaw
 g.models.instantiate(key,pivot,mat if mat else g.models.base_mat)
 return pivot
func panel(g,q,turn=.0):
 points.append(q)
 var mat=g.models.base_mat.duplicate()
 var item=prop(g,"radio",q,turn,mat)
 g.models.contact(item,Vector3(.0,.021,.0),Vector2(1.52,1.28))
 panels.append(mat)
 var light=OmniLight3D.new()
 item.add_child(light)
 light.position=Vector3(.0,1.12,.0)
 light.light_color=Color("ff913e");light.omni_range=3.8
 bulbs.append(light)
 return item
func build_lane(g):
 var w=g.world
 floor_map=w
 for p in POSTS:
  var q=w.nearby(p)
  panel(g,q)
 var stand=w.nearby(DEPART)
 film_bus=prop(g,"shuttle",stand,1.6804)
 base_bus=film_bus.position
 g.models.contact(film_bus,Vector3(0,.066,0),Vector2(11.,4.4))
 points.append(stand+Vector2(-2.28,1.76))
 var halo=OmniLight3D.new()
 film_bus.add_child(halo);halo.position=Vector3(-1.48,1.6,-1.56)
 halo.light_color=Color("61ffd7");halo.omni_range=6.;halo.light_energy=2.2
 for i in 3:reserve(w,points[i],1,1,1.13)
 for j in range(-9,10):
  var centre=stand+Vector2(.055*j,.5*j)
  reserve(w,centre,3,0,2.83)
 w.nav_centre=Vector2.INF
 build_foliage(g)
 gust_audio=AudioStreamPlayer.new()
 nodes.add_child(gust_audio)
 gust_audio.stream=load("res://audio/gust.ogg")
 gust_audio.volume_db=-9.
func build_foliage(g):
 # A fan blade folds along its midrib. Instance phase and wind are evaluated on the GPU.
 var mesh=ArrayMesh.new()
 var a=[]
 a.resize(Mesh.ARRAY_MAX)
 var vertices=PackedVector3Array()
 var uv=PackedVector2Array()
 for j in 8:
  vertices.append(Vector3(.0,.0,-.042));uv.append(Vector2(.5,.0))
  for i in [j,j+1]:
   var x=(i-4)*.239
   var l=.103 if i!=4 else .077
   vertices.append(Vector3(sin(x)*l,.021*absf(x)+.007*sin(i*2.9),cos(x)*l-.042))
   uv.append(Vector2(float(i)/8.,1.))
 a[Mesh.ARRAY_VERTEX]=vertices;a[Mesh.ARRAY_TEX_UV]=uv
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 var count=2900
 var scatter=MultiMesh.new()
 scatter.transform_format=MultiMesh.TRANSFORM_3D
 scatter.use_custom_data=true;scatter.mesh=mesh;scatter.instance_count=count
 var rs=RandomNumberGenerator.new()
 rs.seed=829319
 for j in count:
  var z=rs.randf_range(65.1,180.5)
  var x=-111.77+.11006*z
  var spread=rs.randf_range(-6.7,6.7)
  if j>=1350 and rs.randf()>.42:spread=signf(spread)*rs.randf_range(2.85,6.8)
  var p=Vector2(x+spread,z)
  var v=g.world.world_point(p,.016)
  if v.y>16.5 or v.y<15.5:v.y=15.926
  scatter.set_instance_transform(j,Transform3D(Basis.IDENTITY,v))
  scatter.set_instance_custom_data(j,Color(rs.randf(),rs.randf(),rs.randf(),1. if j<1350 else 0.))
 var item=MultiMeshInstance3D.new()
 item.multimesh=scatter;item.extra_cull_margin=12.
 item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 leaf_mat=ShaderMaterial.new()
 leaf_mat.shader=preload("res://shaders/autumn.gdshader")
 item.material_override=leaf_mat;nodes.add_child(item)
func build_field(g):
 for i in 3:panel(g,SPEAKERS[i],-.86 if i==0 else .86 if i==1 else .0)
 for side in [-1.,1.]:
  var t=prop(g,"timing",Vector2(side*31.,-27.5))
  t.scale=Vector3.ONE*1.77
  var light=OmniLight3D.new()
  t.add_child(light);light.position=Vector3(0.,2.8,.0)
  light.omni_range=12.;light.light_color=Color("63ffdc");light.light_energy=3.4
  ties.append(light)
 ring=MeshInstance3D.new()
 var geo=TorusMesh.new()
 geo.inner_radius=RADIUS-.155;geo.outer_radius=RADIUS+.046
 geo.rings=112;geo.ring_segments=7
 var rim=StandardMaterial3D.new()
 rim.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;rim.albedo_color=Color("6cffd4")
 rim.emission_enabled=true;rim.emission=Color("4bffcc");rim.emission_energy_multiplier=2.1
 geo.material=rim
 ring.mesh=geo;ring.position=g.world.world_point(SPEAKERS[2],.132)
 ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 nodes.add_child(ring)
 for q in HISS:
  var machine=prop(g,"interference",q)
  machine.scale=Vector3.ONE*1.28
  machine.position.y+=1.62
  var glow=OmniLight3D.new()
  glow.light_color=Color("ff6931");glow.omni_range=8.2;glow.light_energy=3.4
  machine.add_child(glow)
  machine.visible=false;cores.append(machine)
func sync(g):
 for i in 3:
  var now=3 if i<g.people else 2 if i==g.people else 1
  if not wind and i==2 and g.people>=2:now=4
  panels[i].set_shader_parameter("signal_state",now)
  bulbs[i].light_color=Color("64ffcf") if now>=3 else Color("ff8234")
  bulbs[i].visible=now!=1
 if not wind:
  ring.visible=g.people>=2
  for i in 2:ties[i].visible=(g.people>1-i)
  score(g)
func score(g):
 var s="ON AIR" if part>0 else "LINK %02d"%g.people
 if part==1 or part==3:s=("I " if part==1 else "II ")+"%02d"%ceili(time_left)
 if part==2:s="OFF AIR"
 if s!=current_label:g.world.show_score(s);current_label=s
func destination(g):
 if wind:return points[mini(g.people,3)]
 if part==2:return HISS[1 if broken[0] else 0]
 return SPEAKERS[mini(g.people,2)]
func going():
 return cycle>=OPEN and cycle<CLOSE
func wait_time():
 return OPEN-cycle if cycle<OPEN else PERIOD-cycle+OPEN
func guide(g):
 if wind:
  if g.people==3:
   g.quest="把录音带交给接驳车"
   g.guide="按 G 转身，返回起点长按 E 交接" if (g.position3.z<95. and cos(g.yaw)>.0) else "返回绿色信号处，长按 E 交接"
  else:
   g.quest="取回第 %d 盘录音带"%(g.people+1)
   g.guide="风起了，靠近录音机长按 E" if going() else "靠近橙色录音机，等风起时长按 E"
 elif part==0:
  g.quest=["接通右侧扩音器","接通左侧扩音器","返回中场　启动广播"][mini(2,g.people)]
  g.guide="跟随橙色信号，长按 E 接通" if g.people<2 else "靠近绿色信号，长按 E 开始"
 elif part==2:
  g.quest="打掉干扰核心　%d / 2"%break_count
  g.guide="射击发光核心，或靠近按 V 击碎"
 else:
  g.quest=("第一遍广播" if part==1 else "第二遍广播")+"　%02d 秒"%ceili(time_left)
  g.guide="留在绿色信号圈内" if g.in_zone else "广播暂停　回到中场信号圈"
func probe(g,p):
 if part!=0:return
 var d=p.distance_to(destination(g))
 if d>(3.24 if wind and g.people==3 else 2.92):return
 if wind and g.people<3 and not going() and not (g.current_item=="tape" and g.freq>.0):
  g.current_item="";g.hint=""
  return
 g.held_for=1.8 if wind else 1.63
 if wind:
  g.current_item="handoff" if g.people==3 else "tape"
  g.interact_label="交出三盘录音带" if g.people==3 else "取出录音带"
 else:
  g.current_item="wire"
  g.interact_label="接通扩音器" if g.people<2 else "开始广播"
func refill(g):
 g.health=minf(100.,g.health+25.)
 g.heal_fx=.44;g.guard=1.57
 g.bag[0]=mini(106,g.bag[0]+17)
 g.bag[1]=mini(35,g.bag[1]+5)
 g.bag[2]=mini(96,g.bag[2]+18)
 g.throwable=mini(3,g.throwable+1)
func collect(g):
 g.people+=1
 refill(g)
 g.sound.fx("cassette" if wind else "ping",-8.)
 g.incoming=0
 if wind:
  g.sound.speak(["friend0","noteb0","noteb1"][g.people-1],true)
  g.sound.speak("wind"+str(2+g.people))
  g.note("已收录　"+["秋天一到","等我一下","一片叶子"][g.people-1],3.)
  g.seed_wave([0,4,5,6][g.people],1.68)
  next_attack=18.
  if g.people==3:
   g.world.set_hour(g,2,17.)
   g.note("三盘已齐　按 G 回头，把留言送回接驳车",4.45)
   # On the return leg, the once empty lane now has a few active listeners.
   var spots=[Vector2(-99.97,96.75),Vector2(-98.04,102.),Vector2(-101.41,96.)]
   for i in (g.difficulty+1):
    if g.enemies_active+i>=g.hardcap:break
    var place=spots[i]
    if (-g.camera.global_basis.z).dot((g.world.world_point(place,1.)-g.camera.position).normalized())>.56:continue
    var a=g.spawn_enemy(0 if i<1 else 2 if i==1 else 1,place)
    a.anger=20.
   next_attack=9.1
  else:next_attack=9.6
 else:
  g.sound.speak("finaleb"+str(g.people+1),true)
  if g.people==3:
   part=1;time_left=HOLD
   g.in_zone=true;next_attack=6.7
   g.note("守住中场，直到第一遍广播结束",3.7)
  else:
   g.note("扩音器已接通　%d / 2"%g.people)
   next_attack=15.
  g.seed_wave([0,5,5,5][g.people],1.8)
 save(g);sync(g)
func try_shot(g,origin,dir,limit):
 if part!=2 or wind:return false
 for i in 2:
  if broken[i]:continue
  if g.intersect(origin,dir,cores[i].global_position,.79)<=limit:
   shatter(g,i);return true
 return false
func slam(g):
 if part!=2 or wind:return
 for i in 2:
  if not broken[i] and cores[i].global_position.distance_to(g.camera.position)<2.85:
   shatter(g,i);return
func shatter(g,i):
 broken[i]=true;break_count+=1
 cores[i].visible=false
 var point=cores[i].global_position
 g.last_hit=.156
 g.vfx.burst(point,true,true,Vector3.UP,1)
 g.sound.at("staticburst",point,-2.)
 g.sound.fx("ping",-9.)
 for a in g.foes:
  if not a.down and a.position.distance_to(point)<12.:
   a.stumble=2.41;a.attack_cd=2.37;a.charging=0.;a.dash=.0;a.cry=.0;a.strike_ready=false;a.windup=.0
 if break_count==2:
  part=3;time_left=HOLD;next_attack=7.7
  g.sound.speak("finaleb6")
  g.note("干扰已清除　回到中场完成第二遍广播",3.7)
  refill(g)
  g.incoming=0;g.seed_wave(5,2.77)
  save(g);sync(g)
func leaves(g,dt):
 cycle=fmod(clock,PERIOD)
 if running and cycle>=1.5 and cycle<1.5+dt:
  gust_audio.play()
 power=smoothstep(3.1,OPEN,cycle)-smoothstep(CLOSE-1.21,CLOSE+.89,cycle)
 leaf_mat.set_shader_parameter("gust",power)
 leaf_mat.set_shader_parameter("clock",clock)
 leaf_mat.set_shader_parameter("evening",maxf(.0,g.world.mix_time-1.))
 gust_audio.volume_db=-9. if g.sound.speech.playing else -6.
 foot_timer-=dt
 if foot_timer<=0.:
  foot_timer=.165
  for a in g.foes:
   if a.down or a.anger<=.0 or a.position.distance_to(g.position3)>18.:continue
   for j in 3:
    g.vfx.fleck(a.position+Vector3(0.,.13,.0),Vector3(randf_range(-.7,.7)+power*1.52,randf_range(.37,1.44),randf_range(-.76,.76)),Color("e79c43"),.055,.49,3.,1.86)
 if running and not warned and clock>=13.1:
  warned=true
  if g.people==0 and g.sound.queue.is_empty() and not g.sound.speech.playing:g.sound.speak("wind2")
func tick(g,dt,p):
 clock+=dt
 if wind:
  g.world.move_front(g)
  leaves(g,dt)
  for i in 3:
   panels[i].set_shader_parameter("activity",(.23+power*.72) if i==g.people else .0)
   if i==g.people:bulbs[i].light_energy=.52+2.*power
 else:
  score(g)
  if part in [1,3]:
   g.in_zone=p.length()<=RADIUS
   if g.in_zone:time_left=maxf(.0,time_left-dt)
   if time_left<=.0:
    if part==3:
     g.people=3;g.finish_round();return
    part=2;break_count=0;g.incoming=0
    for m in cores:m.visible=true
    g.sound.speak("finaleb5",true)
    g.sound.fx("feedback",-11.)
    g.note("广播中断　摧毁两个橙色核心",3.)
    refill(g);save(g);sync(g);next_attack=8.
  if part==2:
   for i in 2:
    if broken[i]:continue
    cores[i].rotation.y=clock*1.4
    cores[i].position.y=1.74+sin(clock*2.87+i*2.2)*.21+g.world.height(HISS[i].x,HISS[i].y)
   if g.bag[0]+g.mag[0]+g.bag[1]+g.mag[1]+g.bag[2]+g.mag[2]<=0:
    g.bag[0]=12;g.note("中场已补给一组弹药，也可近身按 V 击碎",3.3)
  for i in 3:
   panels[i].set_shader_parameter("activity",.55+.4*sin(clock*5.) if i<=g.people else .0)
 next_attack-=dt
 var cap=[4,6,8][g.difficulty]
 if g.help_active:cap=3
 if g.incoming and g.next_spawn<=.0 and g.enemies_active<cap:
  if g.direct_spawn():g.incoming-=1
  g.next_spawn=randf_range(.94,1.46)
 if next_attack<=.0 and g.incoming==0:
  var need=cap-g.enemies_active
  if need>0:g.seed_wave(mini(need,3 if part!=3 else 4),.25)
  next_attack=randf_range(14.,20.) if part==0 else randf_range(6.13,8.11)
func finish(g):
 running=false
 saves[g.playmode]={}
 g.profile[g.playmode+"_cleared"]=true
 var key=g.playmode+"_best"
 if not g.help_active and g.retries==0:
  g.perfect=g.damage_in<=.0
  if g.profile[key]<=0. or g.elapsed<g.profile[key]:
   g.profile[key]=g.elapsed;g.debrief_best=true
 g.profile.total+=g.kills;g.write_profile()
 if wind:
  gust_audio.stop()
  var motor=AudioStreamPlayer.new()
  nodes.add_child(motor);motor.stream=load("res://audio/departure.ogg")
  motor.volume_db=-10.
  motor.play()
  g.sound.speak("wind6")
  g.sound.speak("friend1")
  g.sound.speak("friend4")
  g.world.set_hour(g,2,.9)
 else:
  g.world.show_score("ON AIR")
  g.sound.speak("finaleb7")
  for clip in ["friend2","noteb2","knock","noteb3","friend3","noteb4"]:g.sound.speak(clip)
 g.mouse_for_state()
func can_answer(g):
 return not wind and not g.player_ack and g.end_timer>4.2 and (g.end_timer>30.1 or (g.sound.queue.is_empty() and not g.sound.speech.playing))
func answer(g):
 if not can_answer(g):return
 g.player_ack=true;g.end_timer=.0
 g.world.show_score(" 04 / 04 ")
 g.sound.speak("finaleb8",true)
 g.sound.fx("ping",-13.)
func ending(g,dt):
 var t=g.end_clock
 if t<.57:g.final_transition=clampf(t*2.,.0,1.);return
 g.final_transition=maxf(.0,1.-(t-.57)*.943)
 if wind:
  clock+=dt;leaves(g,dt)
  g.world.tick_sky(g,dt)
  var x=maxf(.0,t-2.5)
  var distance=minf(27.,x*x*1.03)
  film_bus.position=base_bus+Vector3(distance*.11,-maxf(.0,distance-5.6)*.091,distance)
  film_bus.rotation.z=.089*smoothstep(3.7,9.,distance)
  if t<6.84:
   var z=158.6+.81*t
   g.camera.position=Vector3(-111.77+.11006*z-1.73,17.08+.077*t,z)
   g.camera.look_at(Vector3(-92.64+distance*.086,17.13,173.+distance*.85),Vector3.UP)
   g.camera.fov=48.+t*.55
  else:
   if g.world.hour!=1:g.world.set_hour(g,1)
   var z=136.1-(t-6.84)*2.28
   g.camera.position=Vector3(-111.77+.11006*z+.66*sin(t*.46),17.37+.19*sin(t*.77),z)
   g.camera.look_at(Vector3(-104.16,18.19,72.4),Vector3.UP)
   g.camera.fov=54.+.81*(t-6.84)
  if t>6.03:g.final_transition=1.-smoothstep(.01,.79,absf(t-6.84))
  if t>15.26:g.state="victory";g.mouse_for_state()
 else:
  var stop=minf(t,29.)
  var angle=-.74+stop*.047
  var dist=15.+minf(45.,stop*1.78)
  g.camera.position=Vector3(sin(angle)*dist,3.+minf(22.,stop*.86),cos(angle)*dist)
  g.camera.look_at(Vector3(0.,4.51,-5.4),Vector3.UP)
  g.camera.fov=54.+minf(t,14.)
  if not g.player_ack and t>10.:g.world.show_score(" 03 / 04 ")
  if g.player_ack and g.end_timer>4.72:g.state="victory";g.mouse_for_state()
