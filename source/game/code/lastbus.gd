extends RefCounted
const StreamingData=preload("res://code/webmaps.gd")
# A continuous outdoor route. Flow fields are reverse shortest paths on the
# same half-metre terrain that movement uses, biased toward wide clear areas.
const SITES=[4,5,2,6,0,1,3]
const NAMES=["令希图书馆","彩虹桥","凌水湖","银杏路","主楼广场","伯川图书馆","中心体育场"]
const HOURS=[0,1,1,1,2,2]
const DIR=[1,4097,4096,4095,-1,-4097,-4096,-4095]
const RADIUS=10.6
var lines=[]
var saved={}
var leg=0
var splits=[]
var field=PackedByteArray()
var points=PackedVector2Array()
var trace=PackedVector2Array()
var goal=Vector2.ZERO
var next_turn=Vector2.ZERO
var track_distance=.0
var time_left=.0
var duration=.0
var near=false
var charged=false
var inside=false
var steps=0
var scan_timer=.0
var step_audio=.0
var respawn=.0
var segment_clock=.0
var roam_count=0
var turn_count=0
var stage
var bulbs=[]
var mats=[]
var bus
var circle
var beam
var spoken=false
var rim
var home_y=.0
func valid(g,s):
 if not g.valid_progress(s) or s.uploaded or not s.used.is_empty():return false
 if typeof(s.get("leg"))!=TYPE_INT or s.leg<1 or s.leg>=6:return false
 if not s.get("splits") is Array or s.splits.size()!=s.leg:return false
 var previous=.0
 for v in s.splits:
  if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(v) or v<previous or v>s.elapsed+.01:return false
  previous=v
 return true
func best_key(g):return "line"+str(g.difficulty)
func init_data():
 if not lines.is_empty():return
 lines=JSON.parse_string(FileAccess.get_file_as_string("res://art/lastbus.json"))
 points.append(Vector2(lines[0].start[0],lines[0].start[1]))
 for v in lines:points.append(Vector2(v.stop[0],v.stop[1]))
func configure(g,restore):
 init_data()
 leg=saved.leg if restore and not saved.is_empty() else 0
 var w=g.world
 w.spawn=points[leg];w.index=SITES[leg];w.where=w.index;w.site_name=NAMES[leg]
 w.walking=true
 w.spawn_yaw=.0
func hide():
 if is_instance_valid(stage):
  stage.visible=false
  stage.queue_free()
 stage=null;circle=null;bus=null
 mats.clear();bulbs.clear()
 field=PackedByteArray()
 trace=PackedVector2Array()
func start(g,restore):
 var w=g.world
 g.battery=true;g.initial_tips=7.
 g.hardcap=[5,7,9][g.difficulty]
 if restore and not saved.is_empty():
  g.restore_inventory(saved)
  splits=saved.splits.duplicate()
  g.initial_tips=.0
  g.note("回到"+NAMES[leg]+"　下一站　"+NAMES[leg+1],3.5)
 else:
  saved={};splits=[]
  g.write_profile()
  g.sound.speak("coach0")
  g.sound.speak("coach1")
  g.note("末班车　从令希图书馆出发，沿路点亮六盏信号灯",5.4)
 g.position3=w.world_point(w.spawn)
 stage=Node3D.new();w.add_child(stage)
 for i in 6:
  var item=Node3D.new()
  stage.add_child(item)
  var pt=points[i+1]
  item.position=w.world_point(pt,.02)
  var leg_data=lines[i].route
  var from=leg_data[maxi(0,leg_data.size()-3)]
  item.rotation.y=atan2(from[0]-pt.x,from[1]-pt.y)
  var mat=g.models.base_mat.duplicate()
  g.models.instantiate("radio",item,mat)
  g.models.contact(item,Vector3(0,.042,0),Vector2(1.65,1.34))
  var light=OmniLight3D.new()
  light.position.y=1.66;light.omni_range=6.;light.light_energy=2.
  item.add_child(light);bulbs.append(light);mats.append(mat)
 var stand=points[6]+Vector2(3.,-1.)
 bus=Node3D.new();stage.add_child(bus)
 bus.position=w.world_point(stand,.03);bus.rotation.y=PI*.5
 g.models.instantiate("shuttle",bus,g.models.base_mat)
 g.models.contact(bus,Vector3(0,.062,0),Vector2(11.2,4.6))
 var lamp=OmniLight3D.new();lamp.light_color=Color("6bfde1")
 lamp.position=Vector3(-1.48,1.56,-1.83)
 lamp.light_energy=2.41;lamp.omni_range=6.8;bus.add_child(lamp)
 g.coda.floor_map=w
 for j in range(-9,10):g.coda.reserve(w,stand+Vector2(.0,.5*j),3,0,2.72)
 w.build_graph(w.spawn)
 # Emissive dashes hug the variable height of the road at each stop.
 circle=Node3D.new();stage.add_child(circle)
 rim=StandardMaterial3D.new()
 rim.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 rim.emission_enabled=true;rim.emission_energy_multiplier=1.12
 rim.cull_mode=BaseMaterial3D.CULL_DISABLED
 beam=BoxMesh.new();beam.size=Vector3(.123,.068,.64)
 beam.material=rim
 for i in 88:
  var part=MeshInstance3D.new();part.mesh=beam
  circle.add_child(part)
  part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 g.guard=4.
 g.pitch=-.019
 set_leg(g,true)
 var delta=next_turn-points[leg]
 g.yaw=atan2(-delta.x,-delta.y)
func set_leg(g,fresh):
 var w=g.world
 goal=points[leg+1]
 w.receiver=goal
 field=FileAccess.get_file_as_bytes(StreamingData.path("res://art/line%d.lsc"%leg)).decompress(4096*4096,FileAccess.COMPRESSION_DEFLATE)
 w.set_hour(g,HOURS[leg],.0 if fresh else (41. if leg==1 else 27.))
 duration=float(9+g.difficulty*2+int(leg*.6))
 near=false;inside=false;charged=false;spoken=false
 time_left=duration;scan_timer=.0;step_audio=.0;segment_clock=.0
 respawn=10.6 if leg==0 else 5.3
 roam_count=0;turn_count=0
 for i in 88:
  var a=i*TAU/88.
  var part=circle.get_child(i)
  var p=goal+Vector2.from_angle(a)*RADIUS
  part.visible=w.available(p)
  part.position=w.world_point(p,.087)
  part.rotation.y=-a
 signal_state(false)
 scan(g,Vector2(g.position3.x,g.position3.z))
func signal_state(open):
 var color=Color("49ffd1") if open else Color("ff873d")
 rim.albedo_color=color;rim.emission=color
 for i in 6:
  var enabled=i<leg or (i==leg and open)
  mats[i].set_shader_parameter("signal_state",3 if enabled else 2 if i==leg else 1)
  bulbs[i].light_color=Color("49ffd1") if enabled else Color("ff8434")
  bulbs[i].visible=i<=leg
func scan(g,p):
 var idx=(roundi(p.y*2.)+2048)*4096+2048+roundi(p.x*2.)
 var out=PackedVector2Array()
 track_distance=.0
 out.append(p)
 steps=0
 for j in 12288:
  var k=field[idx]
  if k>=8:break
  steps+=1
  idx+=DIR[k]
  track_distance+=.5 if k%2==0 else .70710678118
  if j<105 or j%14==0:out.append(Vector2((idx%4096-2048)*.5,(idx/4096-2048)*.5))
 out.append(goal)
 trace=out
 next_turn=goal
 if track_distance>20.:
  next_turn=trace[1]
  for i in range(mini(30,trace.size()-1),0,-1):
   if g.world.traversable(p,trace[i]):
    next_turn=trace[i]
    break
func probe(g,p):
 if not charged or p.distance_to(goal)>3.1:return
 g.current_item="ticket"
 g.interact_label="点亮车灯，登上末班车" if leg==5 else "点亮信号灯"
 g.held_for=1.05
func supply(g,full):
 g.bag[0]=mini(105,g.bag[0]+(38 if full else 18))
 g.bag[1]=mini(35,g.bag[1]+(10 if full else 5))
 g.bag[2]=mini(114,g.bag[2]+(40 if full else 22))
 g.health=minf(100.,g.health+(58. if full else 24.))
 g.heal_fx=.43;g.throwable=mini(3,g.throwable+1)
 g.sound.fx("acquire",-10.)
func collect(g):
 splits.append(g.elapsed)
 signal_state(true)
 g.sound.fx("bell",-8.)
 if leg==5:
  g.finish_round()
  return
 leg+=1
 supply(g,true)
 g.guard=4.;g.same_fail=0
 g.note("已点亮  %02d / 06　　　补给已送达　·　下一站　"%leg+NAMES[leg+1],4.2)
 g.sound.speak(["coach3","hitch1","hiker1","coach4","coach5"][leg-1],true)
 saved=g.snapshot();saved.leg=leg;saved.splits=splits.duplicate()
 g.write_profile();g.saved_text=2.7
 set_leg(g,false)
func describe(g):
 if charged:
  g.quest="登上末班车" if leg==5 else "点亮"+NAMES[leg+1]+"的灯"
  g.guide="接近绿灯，长按 E 登车" if leg==5 else "靠近绿色信号，长按 E 接通"
 elif near:
  g.quest="守住信号灯　%02d 秒"%ceili(time_left)
  g.guide="留在橙色光圈内，等待充能" if inside else "计时已暂停　请返回光圈"
 else:
  g.quest="前往"+NAMES[leg+1]+"　%03d m"%ceili(track_distance)
  g.guide="沿路面箭头前进　　M 查看全程" if leg<4 else "F 打开手电　　M 查看全程"
func attacker(g,q,kind):
 if not g.world.available(q):return false
 var a=g.spawn_enemy(kind,q,true)
 a.anger=31.;a.speed*=1.02+leg*.023
 return true
func group_ahead(g,p):
 if trace.size()<37:return
 var j=mini(trace.size()-2,56+int(randf()*11))
 var anchor=trace[j]
 for i in mini([2,3,4][g.difficulty]+int(leg/3.),g.hardcap-g.enemies_active):
  var v=Vector2.from_angle(g.yaw+2.32*i)
  var q=anchor+v*(1.73 if i%2 else 2.66)
  if not g.world.close_clear(q) or not g.world.traversable(anchor,q):q=trace[maxi(12,j-i*3)]
  if p.distance_to(q)<16.:continue
  var kind=2 if leg>=2 and i==1 and roam_count%2==1 else 1 if i==0 and (leg>0 or roam_count>0) else 0
  if attacker(g,q,kind):g.foes[-1].waking=true
 roam_count+=1
func tick(g,dt,p):
 scan_timer-=dt;respawn-=dt;segment_clock+=dt;step_audio-=dt
 var dist=p.distance_to(goal)
 inside=dist<RADIUS
 if scan_timer<=.0:
  scan_timer=.283
  scan(g,p)
  circle.visible=dist<66.
  for a in g.foes:
   if not a.down and a.position.distance_to(g.position3)>49.:
    a.down=true;a.falling=2.2
  if not spoken and track_distance<lines[leg].length*.55:
   spoken=true
   var clip=["hiker0","hitch0","","","","hitch2"][leg]
   if clip!="":g.sound.speak(clip)
 if not near and inside:
  near=true;respawn=.08;step_audio=1.
  supply(g,false)
  g.note("补给已领取　·　坚守光圈，等待灯变绿",3.6)
  if leg==0:g.sound.speak("coach2",true)
 if near and not charged and inside:
  time_left-=dt
  if time_left<=.0:
   charged=true;signal_state(true);g.sound.fx("beacon",-9.)
   g.note("车门已开　靠近接驳车，长按 E 上车" if leg==5 else "可以接通了　靠近信号灯，长按 E",3.7)
  elif step_audio<=.0:
   step_audio=1.
   g.sound.at("scan",g.world.world_point(goal,1.8),-12.,.91+.33*(1.-time_left/duration))
 if respawn<=.0 and not charged and g.enemies_active<g.hardcap:
  if near:
   var q=g.world.patrol_spawn(g)
   var kind=1 if turn_count%3==1 else 2 if leg>=2 and turn_count%5==2 else 0
   if p.distance_to(q)>9.:attacker(g,q,kind);turn_count+=1
   respawn=1.44 if g.difficulty==0 else 1.2 if g.difficulty==1 else .938
  elif track_distance>23.:
   group_ahead(g,p)
   respawn=randf_range(15.8,20.4)-g.difficulty*1.4
  else:respawn=.93
func finish(g):
 saved={}
 var k=best_key(g)
 if not g.help_active and g.retries==0 and (g.profile[k]<=.0 or g.elapsed<g.profile[k]):
  g.profile[k]=g.elapsed;g.debrief_best=true
 g.profile.total+=g.kills;g.write_profile()
 g.sound.speak("hiker2");g.sound.speak("coach6")
 var motor=AudioStreamPlayer.new()
 stage.add_child(motor);motor.stream=load("res://audio/departure.ogg")
 motor.volume_db=-12.;motor.play()
 home_y=bus.position.y
 g.mouse_for_state()
func ending(g,dt):
 var t=g.end_clock
 g.final_transition=clampf(t*2.,.0,1.) if t<.57 else clampf(1.-(t-.57)*.94,.0,1.)
 if t>.57:
  var q=bus.position
  var z=goal.y-1.-pow(maxf(.0,t-2.55),1.7)*.499
  bus.position.z=z
  bus.position.y=lerpf(bus.position.y,g.world.height(Vector2(q.x,z))+.035,minf(1.,dt*9.))
  g.camera.position=Vector3(goal.x-8.-t*.23,home_y+1.67+t*.81,goal.y+6.+t*.62)
  g.camera.look_at(bus.position+Vector3(0.,1.68,0.))
  g.camera.fov=49.
 if t>10.1:
  g.state="victory";g.mouse_for_state()


func hud(h,g,tw):
 var color=h.SEA if charged else h.RUST
 var p=Vector2(g.position3.x,g.position3.z)
 if near and not charged:
  h.box(49,129,tw,5,Color(h.INK,.89))
  h.box(49,129,tw*(1.-time_left/duration),5,h.RUST if inside else h.RED)
 h.word("信号灯   %02d / 06"%leg,1545,75,21,h.IV,h.bold,2,4)
 h.word(h.clocktime(g.elapsed),1545,109 if not g.options.fps else 152,20,h.SEA,h.mono,2,4)
 if near or track_distance<21.:
  h.pin(goal,"上车" if charged and leg==5 else "接通" if charged else "信号灯",color,2.96)
  return
 # Projected ground chevrons. Index backwards so the pattern stays planted
 # when stepping forward, and suppress the marks while looking down sights.
 if not g.ads and g.nearest>3.6:
  var limit=mini(56,trace.size()-3)
  var at=3+posmod(steps-3,7)
  for j in range(at,limit,7):
   var q=trace[j]
   if p.distance_to(q)<2.14:continue
   var dir=trace[j-2].direction_to(trace[j+2])
   var anchor=g.world.world_point(q,.135)
   if g.camera.is_position_behind(anchor):continue
   var u=g.camera.unproject_position(anchor)
   if u.x<57 or u.x>1541 or u.y<202 or u.y>788:continue
   if not g.world.clear_view(g.camera.position,anchor+Vector3.UP*.28):break
   var a=g.camera.unproject_position(anchor+Vector3(-dir.x-dir.y,0.,-dir.y+dir.x)*.54)
   var b=g.camera.unproject_position(anchor+Vector3(-dir.x+dir.y,0.,-dir.y-dir.x)*.54)
   if a.distance_to(b)>344.:continue
   var width=clampf(.083*a.distance_to(b),1.5,7.)
   var path=PackedVector2Array([a,u,b])
   var tom=.53+.4*sin(g.elapsed*3.1+track_distance*.32-float(j)*.17)
   h.draw_polyline(path,Color(h.INK,.64),width+2.8,true)
   h.draw_polyline(path,Color(h.SEA.lerp(h.IV,tom),.97),width,true)
 var d=p.direction_to(next_turn)
 var angle=wrapf(atan2(-d.x,-d.y)-g.yaw,-PI,PI)
 if absf(angle)>.67:
  h.pin(next_turn,"路线",h.SEA,1.87)
 elif g.nearest>9. and not g.ads:
  var x=800.-angle*203.
  h.stroke(x-7,53,x,60,h.INK,5.)
  h.stroke(x+7,53,x,60,h.INK,5.)
  h.stroke(x-7,53,x,60,h.SEA,3.)
  h.stroke(x+7,53,x,60,h.SEA,3.)
func atlas(h,g,t):
 h.panel();h.title_header("LAST BUS    /    06")
 h.word("末班车",96,194,45,h.IV,h.heavy)
 h.word("下一站　"+NAMES[leg+1]+"　　　%03d m"%ceili(track_distance),96,242,21,h.SEA,h.bold)
 var pos=Vector2(1087,491)
 var scale=.337
 h.draw_texture_rect(t.atlas,Rect2(pos-Vector2(345,345),Vector2(690,690)),false)
 for j in 6:
  var line=PackedVector2Array()
  var col=h.SEA if j<leg else h.RUST if j==leg else Color(h.IV,.67)
  for a in lines[j].route:line.append(pos+Vector2(a[0],a[1])*scale)
  h.draw_polyline(line,h.INK,6.,true)
  h.draw_polyline(line,col,3.5,true)
  if j==leg:
   var real=PackedVector2Array()
   for u in trace:real.append(pos+u*scale)
   h.draw_polyline(real,h.GOLD,2.,true)
 for i in 7:
  var y=318+58*i
  var c=h.SEA if i<=leg else h.RUST if i==leg+1 else h.DIM
  var a=pos+points[i]*scale
  h.draw_circle(a,14.,h.INK)
  h.draw_circle(a,12.3,c)
  h.word(str(i),a.x,a.y+5,16,h.INK,h.mono,1)
  h.word("起点" if i==0 else "%02d"%i,98,y,19,c,h.bold if i==0 else h.mono)
  h.word(NAMES[i],189,y,22,c,h.bold)
  h.word("已出发" if i==0 else h.clocktime(splits[i-1]) if i<=leg else "当前" if i==leg+1 else "待接通",570,y,19,c,h.bold,2)
 var loc=pos+Vector2(g.position3.x,g.position3.z)*scale
 var d=Vector2(-sin(g.yaw),-cos(g.yaw))
 h.ring(loc.x,loc.y,19.,h.GOLD)
 h.draw_circle(loc,12.,h.INK)
 h.draw_colored_polygon(PackedVector2Array([loc+d*15.,loc+d.rotated(2.4)*12.,loc-d*5.,loc+d.rotated(-2.4)*12.]),h.IV)
 h.word(g.bindings.dynamic("M  收起地图　·　游戏仍在运行"),98,784,21,h.IV,h.bold)
 h.word("亮黄色为当前引导路线，每次接通信号灯自动保存。",98,829,18,h.DIM)
func results(h,g):
 if g.state=="ending":
  if g.final_transition>0.:h.box(0,0,1600,900,Color(h.INK,g.final_transition))
  h.box(0,0,1600,93,Color(h.INK,.91));h.box(0,793,1600,107,Color(h.INK,.92))
  h.radio_icon(85,47,h.RUST)
  h.word("末班车　　/　　中心体育场",128,54,19,h.IV,h.bold)
  h.word("Esc  跳过",1519,54,18,h.DIM,h.regular,2)
  h.word("六盏灯全亮了。",800,858,23,h.SEA,h.bold,1)
  return
 h.panel();h.title_header("LAST BUS   /   ARRIVAL")
 var won=g.state=="victory"
 h.word("赶上末班车" if won else "信号中断",96,228,68,h.IV,h.heavy)
 var status="令希图书馆　至　中心体育场" if won else "已经点亮 %d 盏信号灯"%leg
 h.word(status,101,294,25,h.SEA if won else h.RUST,h.bold)
 var best=g.profile[best_key(g)]
 h.word("用时",105,389,20,h.DIM,h.bold)
 h.word(h.clocktime(g.elapsed),101,459,55,h.IV,h.mono)
 h.word("击倒",397,389,20,h.DIM,h.bold)
 h.word("%03d"%g.kills,393,459,55,h.IV,h.mono)
 var detail="新纪录" if won and g.debrief_best else "本次有重试，保留原纪录" if g.retries>0 else "未记录时间" if best==0. else "最快到站"
 h.word(["轻松","标准","险境"][g.difficulty]+"　·　"+detail+("   "+h.clocktime(best) if best>0. else ""),104,521,20,h.GOLD if g.debrief_best else h.DIM,h.bold)
 var resume=not won and not saved.is_empty()
 h.button("retry" if resume else "restart","上个存档点" if resume else "再跑一趟",102,605,314,62,true)
 h.button("home","返回标题",102,683,314,50)
 if resume and g.same_fail>=2 and not g.help_active:h.button("assist_retry","减少追击后重试",425,605,244,60)
 h.word("灯下总有人，在等最后一位同学。" if won else g.bindings.dynamic("跟着地面箭头走，停在橙色光圈里充能。按住 E 接通信号灯。"),104,815,20,h.DIM)
 h.word("各站用时",943,235,25,h.IV,h.bold)
 h.word("累计",1444,235,18,h.DIM,h.bold,2)
 for j in 6:
  var y=325+70*j
  var ok=j<splits.size()
  var tone=h.SEA if ok else h.FAINT
  h.word("%02d"%(j+1),942,y,20,tone,h.mono)
  h.word(NAMES[j+1],1018,y,20,h.IV if ok else tone,h.bold)
  h.word("+%.1f s"%(splits[j]-(.0 if j==0 else splits[j-1])) if ok else "—",1310,y,18,h.DIM,h.mono,2)
  h.word(h.clocktime(splits[j]) if ok else "—",1445,y,22,tone,h.mono,2)
  h.stroke(942,y+23,1445,y+23,Color(h.DIM,.29))
